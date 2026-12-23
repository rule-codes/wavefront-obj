extension Wavefront.OBJ.File {
    @frozen public struct Element: Hashable, Sendable {
        public var face: Wavefront.OBJ.Face
        public var object: String?
        public var groups: [String]
        public var smoothing: Wavefront.OBJ.Smoothing
        public var material: String?
    }
}

extension Wavefront.OBJ.File {
    public var elements: [Element] {
        var elements: [Element] = []
        var object: String?
        var groups = ["default"]
        var smoothing = Wavefront.OBJ.Smoothing.off
        var material: String?
        for statement in statements {
            switch statement {
            case .object(let name): object = name
            case .groups(let names): groups = names.isEmpty ? ["default"] : names
            case .smoothing(let value): smoothing = value
            case .material(let name): material = name

            case .face(let face):
                elements.append(
                    Element(face: face, object: object, groups: groups, smoothing: smoothing, material: material)
                )

            case .vertex, .texture, .normal, .libraries, .comment, .other: break
            }
        }
        return elements
    }
}
