extension Wavefront.OBJ {
    @frozen public struct Face: Hashable, Sendable {
        public let corners: Polygon<Corner>

        public init(_ corners: Polygon<Corner>) throws(Error) {
            let first = corners.vertices[0]
            let uniform = corners.vertices.allSatisfy { corner in
                (corner.texture == nil) == (first.texture == nil) && (corner.normal == nil) == (first.normal == nil)
            }
            guard uniform else { throw .mixedCorners }
            self.corners = corners
        }
    }
}
