extension Wavefront.OBJ {
    @frozen public struct Normal: Hashable, Sendable {
        public var i: Double
        public var j: Double
        public var k: Double

        public init(i: Double, j: Double, k: Double) {
            self.i = i
            self.j = j
            self.k = k
        }
    }
}
