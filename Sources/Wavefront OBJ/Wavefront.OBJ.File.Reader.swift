extension Wavefront.OBJ.File {
    struct Reader {
        var statements: [Wavefront.OBJ.Statement] = []
        var vertices = 0
        var textures = 0
        var normals = 0
        var ahead: [(number: Int, list: List, line: Int, statement: Int)] = []
    }
}

extension Wavefront.OBJ.File.Reader {
    mutating func read(_ text: Substring, line: Int) throws(Wavefront.OBJ.File.Error) {
        let text = text.trimmed
        guard !text.isEmpty else { return }
        let keyword = text.prefix { !$0.isBlank }
        let rest = text.dropFirst(keyword.count).trimmed
        let words = rest.split(whereSeparator: \.isBlank)
        do throws(Wavefront.OBJ.File.Error.Reason) {
            statements.append(try statement(keyword, rest, words, of: text, line: line))
        } catch {
            while ahead.last?.statement == statements.count { _ = ahead.popLast() }
            throw Wavefront.OBJ.File.Error(line: line, reason: error)
        }
    }

    private mutating func statement(
        _ keyword: Substring,
        _ rest: Substring,
        _ words: [Substring],
        of text: Substring,
        line: Int
    ) throws(Wavefront.OBJ.File.Error.Reason) -> Wavefront.OBJ.Statement {
        switch keyword {
        case "v":
            let vertex = try Self.vertex(words)
            vertices += 1
            return .vertex(vertex)

        case "vt":
            guard words.count >= 1, words.count <= 3 else { throw .argumentCount(words.count) }
            let texture = Wavefront.OBJ.Texture(
                u: try Self.number(words[0]),
                v: words.count > 1 ? try Self.number(words[1]) : 0,
                w: words.count > 2 ? try Self.number(words[2]) : 0
            )
            textures += 1
            return .texture(texture)

        case "vn":
            guard words.count == 3 else { throw .argumentCount(words.count) }
            let normal = Wavefront.OBJ.Normal(
                i: try Self.number(words[0]),
                j: try Self.number(words[1]),
                k: try Self.number(words[2])
            )
            normals += 1
            return .normal(normal)

        case "f": return .face(try face(words, line: line))
        case "g": return .groups(words.map(String.init))
        case "o": return .object(try Self.name(rest))
        case "usemtl": return .material(try Self.name(rest))

        case "mtllib":
            guard !words.isEmpty else { throw .name }
            return .libraries(words.map(String.init))

        case "s":
            guard words.count == 1 else { throw .smoothing(String(rest)) }
            if words[0] == "off" { return .smoothing(.off) }
            guard let group = UInt(words[0]) else { throw .smoothing(String(words[0])) }
            return .smoothing(Wavefront.OBJ.Smoothing(group: group))

        default: return .other(String(text))
        }
    }

    mutating func finish(
        skipping isSkipped: (Wavefront.OBJ.File.Error) -> Bool
    ) throws(Wavefront.OBJ.File.Error) {
        var skipped: Set<Int> = []
        for (number, list, line, statement) in ahead where number > count(of: list) && !skipped.contains(statement) {
            let error = Wavefront.OBJ.File.Error(line: line, reason: .index(number))
            guard isSkipped(error) else { throw error }
            skipped.insert(statement)
        }
        guard !skipped.isEmpty else { return }
        statements = statements.enumerated().filter { !skipped.contains($0.offset) }.map(\.element)
    }

    private func count(of list: List) -> Int {
        switch list {
        case .vertices: vertices
        case .textures: textures
        case .normals: normals
        }
    }
}

extension Wavefront.OBJ.File.Reader {

    private static func number(_ word: Substring) throws(Wavefront.OBJ.File.Error.Reason) -> Double {
        guard let number = Double(word), number.isFinite else { throw .number(String(word)) }
        return number
    }

    private static func name(_ rest: Substring) throws(Wavefront.OBJ.File.Error.Reason) -> String {
        guard !rest.isEmpty else { throw .name }
        return String(rest)
    }

    private static func vertex(_ words: [Substring]) throws(Wavefront.OBJ.File.Error.Reason) -> Wavefront.OBJ.Vertex {
        let count = words.count
        guard count >= 3, count <= 7, count != 5 else { throw .argumentCount(count) }
        return Wavefront.OBJ.Vertex(
            x: try number(words[0]),
            y: try number(words[1]),
            z: try number(words[2]),
            weight: count > 3 && count != 6 ? try number(words[3]) : nil,
            color: count < 6
                ? nil
                : Wavefront.OBJ.Vertex.Color(
                    red: try number(words[count - 3]),
                    green: try number(words[count - 2]),
                    blue: try number(words[count - 1])
                )
        )
    }

    private mutating func face(_ words: [Substring], line: Int) throws(Wavefront.OBJ.File.Error.Reason) -> Wavefront.OBJ.Face {
        var corners: [Wavefront.OBJ.Corner] = []
        corners.reserveCapacity(words.count)
        for word in words {
            let parts = word.split(separator: "/", omittingEmptySubsequences: false)
            guard let first = parts.first, parts.count <= 3, parts.count == 1 || parts.last?.isEmpty == false else {
                throw .corner(String(word))
            }
            var corner = Wavefront.OBJ.Corner(vertex: try index(first, of: .vertices, in: word, line: line))
            if parts.count > 1, !parts[1].isEmpty {
                corner.texture = try index(parts[1], of: .textures, in: word, line: line)
            }
            if parts.count > 2 {
                corner.normal = try index(parts[2], of: .normals, in: word, line: line)
            }
            corners.append(corner)
        }
        return try Self.face(corners)
    }

    private static func face(
        _ corners: [Wavefront.OBJ.Corner]
    ) throws(Wavefront.OBJ.File.Error.Reason) -> Wavefront.OBJ.Face {
        let polygon: Polygon<Wavefront.OBJ.Corner>
        do throws(Polygon<Wavefront.OBJ.Corner>.Error) {
            polygon = try Polygon(vertices: corners)
        } catch {
            throw .cornerCount(corners.count)
        }
        do throws(Wavefront.OBJ.Face.Error) {
            return try Wavefront.OBJ.Face(polygon)
        } catch {
            throw .mixedCorners
        }
    }

    private mutating func index<Element>(
        _ part: Substring,
        of list: List,
        in word: Substring,
        line: Int
    ) throws(Wavefront.OBJ.File.Error.Reason) -> Index<Element> {
        guard let number = Int(part) else { throw .corner(String(word)) }
        let count = count(of: list)
        let size = number.magnitude
        guard number < 0 else {
            guard size > 0 else { throw .index(number) }
            if number > count { ahead.append((number, list, line, statements.count)) }
            return Index(_unchecked: Ordinal(size - 1))
        }
        let (position, isBefore) = count.magnitude.subtractingReportingOverflow(size)
        guard !isBefore else { throw .index(number) }
        return Index(_unchecked: Ordinal(position))
    }
}
