extension Wavefront.OBJ {
    @frozen public enum Statement: Hashable, Sendable {
        case vertex(Vertex)
        case texture(Texture)
        case normal(Normal)
        case face(Face)
        case object(String)
        case groups([String])
        case smoothing(Smoothing)
        case libraries([String])
        case material(String)
        case comment(String)
        case other(String)
    }
}
