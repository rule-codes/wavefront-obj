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
                let corners = face.map { Wavefront.OBJ.Corner(vertex: Index(_unchecked: $0.underlying)) }
                do throws(Wavefront.OBJ.Face.Error) {
                    statements.append(.face(try Wavefront.OBJ.Face(corners)))
                } catch {
                    throw Error(line: statements.count + 1, reason: .mixedCorners)
                }
            }
            try self.init(statements)
        }
    }
#endif
