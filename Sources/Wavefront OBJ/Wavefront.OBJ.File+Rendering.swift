extension Wavefront.OBJ.File: CustomStringConvertible {
    public var description: String {
        var text = ""
        for statement in statements {
            text += statement.description
            text += "\n"
        }
        return text
    }
}

extension Wavefront.OBJ.Statement: CustomStringConvertible {
    public var description: String { line { "\($0)" } }

    public func line(number: (Double) -> String) -> String {
        switch self {
        case .vertex(let vertex):
            var line = Self.line("v", [vertex.x, vertex.y, vertex.z], number)
            if let weight = vertex.weight { line += " " + number(weight) }
            if let color = vertex.color { line += Self.line("", [color.red, color.green, color.blue], number) }
            return line

        case .texture(let texture):
            return Self.line("vt", texture.w == 0 ? [texture.u, texture.v] : [texture.u, texture.v, texture.w], number)

        case .normal(let normal): return Self.line("vn", [normal.i, normal.j, normal.k], number)

        case .face(let face):
            var line = "f"
            for corner in face.corners.vertices {
                line += " "
                corner.append(to: &line)
            }
            return line

        case .object(let name): return "o \(name)"
        case .groups(let names): return names.reduce(into: "g") { $0 += " \($1)" }
        case .smoothing(let smoothing): return smoothing == .off ? "s off" : "s \(smoothing.group)"
        case .libraries(let names): return names.reduce(into: "mtllib") { $0 += " \($1)" }
        case .material(let name): return "usemtl \(name)"
        case .comment(let text): return "#\(text)"
        case .other(let text): return text
        }
    }

    private static func line(_ keyword: String, _ numbers: [Double], _ number: (Double) -> String) -> String {
        numbers.reduce(into: keyword) { line, value in
            line += " "
            line += number(value)
        }
    }
}

extension Wavefront.OBJ.Corner {
    fileprivate func append(to line: inout String) {
        line += Self.number(vertex)
        guard texture != nil || normal != nil else { return }
        line += "/"
        if let texture { line += Self.number(texture) }
        guard let normal else { return }
        line += "/"
        line += Self.number(normal)
    }

    private static func number<Element>(_ index: Index<Element>) -> String {
        let position = UInt64(index)
        return position < .max ? String(position + 1) : String(UInt128(position) + 1)
    }
}
