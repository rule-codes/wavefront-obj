internal import Product_Macro

extension Wavefront.OBJ {
    @Memberwise
    @frozen public struct Vertex: Hashable, Sendable {
        public var x: Double
        public var y: Double
        public var z: Double
        public var weight: Double = 1
        public var color: Color?
    }
}
