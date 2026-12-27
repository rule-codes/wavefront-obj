#if Mesh
    public import Mesh
    public import Point

    extension Wavefront.OBJ.File {
        public init<Scalar: BinaryFloatingPoint>(_ mesh: Mesh<Point<3, Scalar>>) throws(Error) {
            var statements: [Wavefront.OBJ.Statement] = []
            statements.reserveCapacity(mesh.vertices.count + mesh.faces.count)
            for vertex in mesh.vertices {
                statements.append(
                    .vertex(Wavefront.OBJ.Vertex(x: Double(vertex.x), y: Double(vertex.y), z: Double(vertex.z)))
                )
            }
            for face in mesh.faces {
                statements.append(.face(Wavefront.OBJ.Face(vertices: face.map { Index(_unchecked: $0.underlying) })))
            }
            try self.init(statements)
        }
    }
#endif
