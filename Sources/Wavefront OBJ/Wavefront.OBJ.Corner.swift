extension Wavefront.OBJ {
    @frozen public struct Corner: Hashable, Sendable {
        public var vertex: Index<Vertex>
        public var texture: Index<Texture>?
        public var normal: Index<Normal>?

        public init(vertex: Index<Vertex>, texture: Index<Texture>? = nil, normal: Index<Normal>? = nil) {
            self.vertex = vertex
            self.texture = texture
            self.normal = normal
        }
    }
}
