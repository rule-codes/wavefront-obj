extension Wavefront.OBJ {
    @frozen public struct Smoothing: Hashable, Sendable {
        public var group: UInt

        public init(group: UInt) { self.group = group }
    }
}

extension Wavefront.OBJ.Smoothing {
    public static let off = Self(group: 0)
}
