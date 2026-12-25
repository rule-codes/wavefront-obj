#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Mesh
    import Point
    import Polygon
    import Testing
    import Wavefront_OBJ

    extension Allocations {
        static let triangle = "v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n"

        static var file: Wavefront.OBJ.File {
            get throws(Wavefront.OBJ.File.Error) {
                try Wavefront.OBJ.File(parsing: triangle)
            }
        }

        static var corner: Wavefront.OBJ.Corner {
            Wavefront.OBJ.Corner(vertex: Index(_unchecked: 0))
        }

        @Test func `Wavefront.OBJ.Corner.init(vertex:texture:normal:)`() {
            let vertex = Self.corner.vertex
            Self.record("Wavefront.OBJ.Corner.init(vertex:texture:normal:)", expected: 0) {
                Benchmark.consume(Wavefront.OBJ.Corner(vertex: vertex))
            }
        }

        @Test func `Wavefront.OBJ.Face.init(_:)`() {
            let corners = Polygon(Self.corner, Self.corner, Self.corner)
            Self.record("Wavefront.OBJ.Face.init(_:)", expected: 0) {
                do {
                    Benchmark.consume(try Wavefront.OBJ.Face(corners))
                } catch {}
            }
        }

        @Test func `Wavefront.OBJ.File.init(parsing:isCancelled:skipping:)`() {
            let text = Self.triangle
            // CEILING: for one triangle, the words and numbers of each line, the corners, and the statements as they grow.
            Self.record("Wavefront.OBJ.File.init(parsing:isCancelled:skipping:)", expected: 26) {
                do {
                    Benchmark.consume(try Wavefront.OBJ.File(parsing: text))
                } catch {}
            }
        }

        @Test func `Wavefront.OBJ.File.init(_: [Wavefront.OBJ.Statement])`() throws {
            let statements = try Self.file.statements
            // CEILING: the text the statements are written as, and what reading it back to check them takes.
            Self.record("Wavefront.OBJ.File.init(_: [Wavefront.OBJ.Statement])", expected: 28) {
                do {
                    Benchmark.consume(try Wavefront.OBJ.File(statements))
                } catch {}
            }
        }

        @Test func `Wavefront.OBJ.File.init(_: Mesh<Point<3, Scalar>>)`() throws {
            let mesh = try Mesh<Point<3, Double>>(Self.file)
            // CEILING: the statements made from the mesh, the corners of its face, and checking them as a file.
            Self.record("Wavefront.OBJ.File.init(_: Mesh<Point<3, Scalar>>)", expected: 30) {
                do {
                    Benchmark.consume(try Wavefront.OBJ.File(mesh))
                } catch {}
            }
        }

        @Test func `Mesh.init(_:)`() throws {
            let file = try Self.file
            // CEILING: the file's elements and their groups, and the mesh's vertices, faces and face corners.
            Self.record("Mesh.init(_:)", expected: 15) {
                do {
                    Benchmark.consume(try Mesh<Point<3, Double>>(file))
                } catch {}
            }
        }
    }
#endif
