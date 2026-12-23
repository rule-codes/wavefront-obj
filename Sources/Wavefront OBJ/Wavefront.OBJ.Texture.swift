extension Wavefront.OBJ {
    @frozen public struct Texture: Hashable, Sendable {
        public var u: Double
        public var v: Double
        public var w: Double

        public init(u: Double, v: Double = 0, w: Double = 0) {
            self.u = u
            self.v = v
            self.w = w
        }
    }
}
