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
    public var description: String {
        switch self {
        case .vertex(let vertex): vertex.line
        case .texture(let texture): texture.line
        case .normal(let normal): "vn \(normal.i) \(normal.j) \(normal.k)"
        case .face(let face): face.corners.vertices.reduce(into: "f") { $0 += " \($1.word)" }
        case .object(let name): "o \(name)"
        case .groups(let names): names.reduce(into: "g") { $0 += " \($1)" }
        case .smoothing(let smoothing): smoothing == .off ? "s off" : "s \(smoothing.group)"
        case .libraries(let names): names.reduce(into: "mtllib") { $0 += " \($1)" }
        case .material(let name): "usemtl \(name)"
        case .comment(let text): "#\(text)"
        case .other(let text): text
        }
    }
}

extension Wavefront.OBJ.Vertex {
    fileprivate var line: String {
        var line = "v \(x) \(y) \(z)"
        if weight != 1 { line += " \(weight)" }
        if let color { line += " \(color.red) \(color.green) \(color.blue)" }
        return line
    }
}

extension Wavefront.OBJ.Texture {
    fileprivate var line: String { w == 0 ? "vt \(u) \(v)" : "vt \(u) \(v) \(w)" }
}

extension Wavefront.OBJ.Corner {
    fileprivate var word: String {
        let first = Self.number(vertex)
        return switch (texture, normal) {
        case (nil, nil): "\(first)"
        case (let texture?, nil): "\(first)/\(Self.number(texture))"
        case (nil, let normal?): "\(first)//\(Self.number(normal))"
        case (let texture?, let normal?): "\(first)/\(Self.number(texture))/\(Self.number(normal))"
        }
    }

    private static func number<Element>(_ index: Index<Element>) -> Int {
        let position = Int(bitPattern: index)
        return position + 1
    }
}
