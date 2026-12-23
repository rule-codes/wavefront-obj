extension Wavefront.OBJ {
    @frozen public struct Vertex: Hashable, Sendable {
        public var x: Double
        public var y: Double
        public var z: Double
        public var weight: Double
        public var color: Color?

        public init(x: Double, y: Double, z: Double, weight: Double = 1, color: Color? = nil) {
            self.x = x
            self.y = y
            self.z = z
            self.weight = weight
            self.color = color
        }
    }
}
