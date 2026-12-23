#if Mesh
    public import Mesh
    public import Point

    extension Mesh {
        public init<Scalar: BinaryFloatingPoint>(_ file: Wavefront.OBJ.File) throws(Error)
        where Vertex == Point<3, Scalar> {
            try self.init(
                vertices: file.vertices.map { Point(x: Scalar($0.x), y: Scalar($0.y), z: Scalar($0.z)) },
                faces: file.elements.map { $0.face.corners.map { Index(_unchecked: $0.vertex.underlying) } }
            )
        }

        public init(
            _ file: Wavefront.OBJ.File,
            vertex: (Wavefront.OBJ.Corner) -> Vertex
        ) throws(Error) {
            var positions: [Wavefront.OBJ.Corner: Index<Vertex>] = [:]
            var vertices: [Vertex] = []
            let faces = file.elements.map { element in
                element.face.corners.map { corner in
                    if let index = positions[corner] { return index }
                    let index = Index<Vertex>(_unchecked: Ordinal(UInt(vertices.count)))
                    positions[corner] = index
                    vertices.append(vertex(corner))
                    return index
                }
            }
            try self.init(vertices: vertices, faces: faces)
        }
    }
#endif
