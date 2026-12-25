extension Wavefront.OBJ.File {
    struct Reader {
        var statements: [Wavefront.OBJ.Statement] = []
        var vertices = 0
        var textures = 0
        var normals = 0
        var ahead: [(face: Wavefront.OBJ.Face, line: Int, position: Int)] = []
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
            let numbers = try Self.numbers(words, count: 1...3)
            textures += 1
            return .texture(
                Wavefront.OBJ.Texture(
                    u: numbers[0],
                    v: numbers.count > 1 ? numbers[1] : 0,
                    w: numbers.count > 2 ? numbers[2] : 0
                )
            )

        case "vn":
            let numbers = try Self.numbers(words, count: 3...3)
            normals += 1
            return .normal(Wavefront.OBJ.Normal(i: numbers[0], j: numbers[1], k: numbers[2]))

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
        for (face, line, position) in ahead {
            guard let index = missing(in: face) else { continue }
            let error = Wavefront.OBJ.File.Error(line: line, reason: .index(index))
            guard isSkipped(error) else { throw error }
            skipped.insert(position)
        }
        guard !skipped.isEmpty else { return }
        statements = statements.enumerated().filter { !skipped.contains($0.offset) }.map(\.element)
    }

    private func missing(in face: Wavefront.OBJ.Face) -> Int? {
        for corner in face.corners.vertices {
            let limits = [
                (Int(bitPattern: corner.vertex), vertices),
                (corner.texture.map { Int(bitPattern: $0) } ?? -1, textures),
                (corner.normal.map { Int(bitPattern: $0) } ?? -1, normals),
            ]
            for (position, count) in limits where position >= count { return position + 1 }
        }
        return nil
    }
}

extension Wavefront.OBJ.File.Reader {

    private static func numbers(_ words: [Substring], count: ClosedRange<Int>) throws(Wavefront.OBJ.File.Error.Reason) -> [Double] {
        guard count.contains(words.count) else { throw .argumentCount(words.count) }
        var numbers: [Double] = []
        numbers.reserveCapacity(words.count)
        for word in words {
            guard let number = Double(word), number.isFinite else { throw .number(String(word)) }
            numbers.append(number)
        }
        return numbers
    }

    private static func name(_ rest: Substring) throws(Wavefront.OBJ.File.Error.Reason) -> String {
        guard !rest.isEmpty else { throw .name }
        return String(rest)
    }

    private static func vertex(_ words: [Substring]) throws(Wavefront.OBJ.File.Error.Reason) -> Wavefront.OBJ.Vertex {
        let numbers = try numbers(words, count: 3...7)
        guard numbers.count != 5 else { throw .argumentCount(5) }
        let color = numbers.dropFirst(numbers.count < 6 ? numbers.count : numbers.count - 3)
        return Wavefront.OBJ.Vertex(
            x: numbers[0],
            y: numbers[1],
            z: numbers[2],
            weight: numbers.count == 4 || numbers.count == 7 ? numbers[3] : nil,
            color: color.isEmpty
                ? nil
                : Wavefront.OBJ.Vertex.Color(
                    red: color[color.startIndex],
                    green: color[color.startIndex + 1],
                    blue: color[color.startIndex + 2]
                )
        )
    }

    private mutating func face(_ words: [Substring], line: Int) throws(Wavefront.OBJ.File.Error.Reason) -> Wavefront.OBJ.Face {
        var corners: [Wavefront.OBJ.Corner] = []
        corners.reserveCapacity(words.count)
        var isAhead = false
        for word in words {
            let parts = word.split(separator: "/", omittingEmptySubsequences: false)
            guard parts.count <= 3, parts.count == 1 || parts.last?.isEmpty == false else { throw .corner(String(word)) }
            let vertex: Index<Wavefront.OBJ.Vertex> = try Self.index(parts[0], of: vertices, in: word, &isAhead)
            var corner = Wavefront.OBJ.Corner(vertex: vertex)
            if parts.count > 1, !parts[1].isEmpty {
                corner.texture = try Self.index(parts[1], of: textures, in: word, &isAhead)
            }
            if parts.count > 2 {
                corner.normal = try Self.index(parts[2], of: normals, in: word, &isAhead)
            }
            corners.append(corner)
        }
        let face = try Self.face(corners)
        if isAhead { ahead.append((face, line, statements.count)) }
        return face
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

    private static func index<Element>(
        _ part: Substring,
        of count: Int,
        in word: Substring,
        _ isAhead: inout Bool
    ) throws(Wavefront.OBJ.File.Error.Reason) -> Index<Element> {
        guard let number = Int(part) else { throw .corner(String(word)) }
        guard number != 0, number >= -count else { throw .index(number) }
        let position = number > 0 ? number - 1 : count + number
        if position >= count { isAhead = true }
        return Index(_unchecked: Ordinal(UInt(position)))
    }
}
