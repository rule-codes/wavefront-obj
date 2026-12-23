#if Mesh
    import Mesh
    import Point
    import Testing
    import Wavefront_OBJ

    @Suite struct `Mesh+Wavefront.OBJ.File Tests` {
        typealias File = Wavefront.OBJ.File

        static let box = Mesh<Point<3, Double>>.box(lower: Point(x: 0, y: 0, z: 0), upper: Point(x: 1, y: 2, z: 0.1))
    }

    extension `Mesh+Wavefront.OBJ.File Tests` {
        @Test
        func `a box becomes a file and the same box again`() throws {
            let file = try File(Self.box)
            #expect(file.vertices.count == 8)
            #expect(file.elements.count == 6)
            #expect(try Mesh<Point<3, Double>>(File(parsing: file.description)) == Self.box)
        }

        @Test
        func `a mesh with a coordinate that is no number is refused`() throws {
            let mesh = Self.box.map { Point(x: $0.x, y: $0.y, z: Double.nan) }
            let error = #expect(throws: File.Error.self) { try File(mesh) }
            #expect(error?.line == 1)
            #expect(error?.reason == .number("nan"))
        }

        @Test
        func `corners with the same texture place and normal share a vertex`() throws {
            let file = try File(
                parsing: "v 0 0 0\nv 1 0 0\nv 1 1 0\nv 0 1 0\nvt 0 0\nvt 1 1\nf 1/1 2/1 3/2\nf 1/1 3/2 4/1\nf 1/2 2/1 3/2"
            )
            let mesh = try Mesh(file) { corner in
                corner.texture.map { file.textures[Int(bitPattern: $0)].u } ?? -1
            }
            #expect(mesh.vertices == [0, 0, 1, 0, 1])
            #expect(mesh.faces.map { $0.vertices.map { Int(bitPattern: $0) } } == [[0, 1, 2], [0, 2, 3], [4, 1, 2]])
        }
    }
#endif
