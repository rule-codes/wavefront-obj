extension Wavefront.OBJ {
    @frozen public struct Face: Hashable {
        public let corners: Polygon<Corner>

        public init(_ corners: Polygon<Corner>) throws(Error) {
            let first = corners.first
            let uniform = corners.vertices.allSatisfy { corner in
                (corner.texture == nil) == (first.texture == nil) && (corner.normal == nil) == (first.normal == nil)
            }
            guard uniform else { throw .mixedCorners }
            self.corners = corners
        }

        init(vertices: Polygon<Index<Vertex>>) { corners = vertices.map { Corner(vertex: $0) } }
    }
}
