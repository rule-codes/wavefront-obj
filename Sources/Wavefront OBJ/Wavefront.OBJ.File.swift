extension Wavefront.OBJ {
    public struct File: Hashable, Sendable {
        public let statements: [Statement]

        init(validated statements: [Statement]) { self.statements = statements }
    }
}

extension Wavefront.OBJ.File {
    public init(_ statements: [Wavefront.OBJ.Statement]) throws(Error) {
        let read = try Self(parsing: Self(validated: statements).description)
        guard read.statements == statements else {
            let same = zip(read.statements, statements).prefix { $0 == $1 }.count
            throw Error(line: same + 1, reason: .unwritable)
        }
        self = read
    }

    public var vertices: [Wavefront.OBJ.Vertex] {
        statements.compactMap { if case .vertex(let vertex) = $0 { vertex } else { nil } }
    }

    public var textures: [Wavefront.OBJ.Texture] {
        statements.compactMap { if case .texture(let texture) = $0 { texture } else { nil } }
    }

    public var normals: [Wavefront.OBJ.Normal] {
        statements.compactMap { if case .normal(let normal) = $0 { normal } else { nil } }
    }

    public var libraries: [String] {
        statements.flatMap { statement -> [String] in
            if case .libraries(let names) = statement { names } else { [] }
        }
    }
}
