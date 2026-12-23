import Testing
import Wavefront_OBJ

@Suite struct `Wavefront.OBJ.File Tests` {
    typealias File = Wavefront.OBJ.File

    static let points = "v 0 0 0\nv 1 0 0\nv 1 1 0\nv 0 1 0\n"

    static func positions(_ corner: Wavefront.OBJ.Corner) -> [Int?] {
        [
            Int(bitPattern: corner.vertex), corner.texture.map { Int(bitPattern: $0) },
            corner.normal.map { Int(bitPattern: $0) },
        ]
    }

    struct Failure: Equatable {
        var line: Int
        var reason: File.Error.Reason
    }

    static func failure(_ body: () throws(File.Error) -> File) -> Failure? {
        do throws(File.Error) {
            _ = try body()
            return nil
        } catch { return Failure(line: error.line, reason: error.reason) }
    }

    static func error(_ text: String) -> Failure? {
        failure { () throws(File.Error) in try File(parsing: text) }
    }
}

extension `Wavefront.OBJ.File Tests` {
    @Test
    func `vertices, texture places and normals are read with their defaults`() throws {
        let file = try File(parsing: "v 1 -2.5 3e2\nv 1 2 3 0.5\nvt 0.25\nvt 0.25 0.5 0.75\nvn 0 0 1\n")
        #expect(file.vertices == [.init(x: 1, y: -2.5, z: 300), .init(x: 1, y: 2, z: 3, weight: 0.5)])
        #expect(file.textures == [.init(u: 0.25), .init(u: 0.25, v: 0.5, w: 0.75)])
        #expect(file.normals == [.init(i: 0, j: 0, k: 1)])
    }

    @Test
    func `a vertex may carry a colour, with and without a weight`() throws {
        let color = Wavefront.OBJ.Vertex.Color(red: 0.1, green: 0.2, blue: 0.3)
        let file = try File(parsing: "v 1 2 3 0.1 0.2 0.3\nv 1 2 3 4 0.1 0.2 0.3")
        #expect(file.vertices == [.init(x: 1, y: 2, z: 3, color: color), .init(x: 1, y: 2, z: 3, weight: 4, color: color)])
        #expect(try File(parsing: file.description) == file)
    }

    @Test(
        arguments: [
            ("f 1 2 3", [2, nil, nil]),
            ("f 1/1 2/1 3/1", [2, 0, nil]),
            ("f 1//1 2//1 3//1", [2, nil, 0]),
            ("f 1/1/1 2/1/1 3/1/1", [2, 0, 0]),
        ] as [(String, [Int?])]
    )
    func `each of the four forms of a corner is read and written`(line: String, last: [Int?]) throws {
        let file = try File(parsing: Self.points + "vt 0 0\nvn 0 0 1\n" + line)
        let corner = try #require(file.elements.first?.face.corners.vertices.last)
        #expect(Self.positions(corner) == last)
        #expect(file.description.hasSuffix(line + "\n"))
    }

    @Test
    func `a negative index counts back from the statements read so far`() throws {
        let file = try File(parsing: Self.points + "vn 0 0 1\nf -4//-1 -3//-1 -2//-1 -1//-1\nv 9 9 9\nf -1 -2 -3 1 2\n")
        let faces = file.elements.map { $0.face.corners.vertices.map(Self.positions) }
        #expect(faces[0] == [[0, nil, 0], [1, nil, 0], [2, nil, 0], [3, nil, 0]])
        #expect(faces[1].map { $0[0] } == [4, 3, 2, 0, 1])
    }

    @Test
    func `a face may name a vertex that comes later`() throws {
        #expect(try File(parsing: "f 1 2 3\n" + Self.points).elements.count == 1)
    }

    @Test(arguments: [
        ("f 1 2 5", 5), ("f 1 2 0", 0), ("f 1 2 -5", -5), ("f 1/1 2/1 3/1", 1), ("f 1//1 2//1 3//1", 1),
    ])
    func `an index out of range is named with its line`(line: String, index: Int) {
        #expect(Self.error(Self.points + "# next\n" + line + "\nv 0 0 0 x")?.line == (index == 5 || index == 1 ? 7 : 6))
        #expect(Self.error(Self.points + "# next\n" + line) == Failure(line: 6, reason: .index(index)))
    }

    @Test(
        arguments: [
            ("v 1 2", .argumentCount(2)), ("v 1 2 3 4 5", .argumentCount(5)), ("v 1 2 x", .number("x")),
            ("v 1 2 nan", .number("nan")), ("vt", .argumentCount(0)), ("vn 1 2", .argumentCount(2)),
            ("f 1 2", .cornerCount(2)), ("f 1 2 a", .corner("a")), ("f 1 2 3/", .corner("3/")),
            ("f 1 2 3//", .corner("3//")), ("f 1 2 3/1/1/1", .corner("3/1/1/1")), ("s x", .smoothing("x")),
            ("s", .argumentCount(0)), ("o", .argumentCount(0)), ("usemtl", .argumentCount(0)), ("mtllib", .argumentCount(0)),
        ] as [(String, File.Error.Reason)]
    )
    func `a malformed statement is refused with its line`(line: String, reason: File.Error.Reason) {
        #expect(Self.error("\n" + Self.points + line) == Failure(line: 6, reason: reason))
    }

    @Test
    func `a face whose corners differ in form is refused`() {
        #expect(Self.error(Self.points + "vt 0 0\nf 1/1 2/1 3") == Failure(line: 6, reason: .mixedCorners))
    }

    @Test
    func `faces carry the object, groups, smoothing and material in force`() throws {
        let file = try File(
            parsing: Self.points + """
                f 1 2 3
                mtllib a.mtl b.mtl
                o Box
                g top left
                s 2
                usemtl Red paint
                f 1 2 4
                g
                s off
                f 2 3 4
                s 0
                """
        )
        let elements = file.elements
        #expect(elements.map(\.object) == [nil, "Box", "Box"])
        #expect(elements.map(\.groups) == [["default"], ["top", "left"], ["default"]])
        #expect(elements.map(\.smoothing) == [.off, .init(group: 2), .off])
        #expect(elements.map(\.material) == [nil, "Red paint", "Red paint"])
        #expect(file.libraries == ["a.mtl", "b.mtl"])
        #expect(file.statements.last == .smoothing(.off))
    }

    @Test
    func `a continued line is one statement, and an error names its first line`() throws {
        let file = try File(parsing: Self.points + "f 1 2 \\\n  3 \\\r\n4")
        #expect(file.elements.first?.face.corners.vertices.count == 4)
        #expect(Self.error(Self.points + "f 1 2 \\\n 3 \\\n 9") == Failure(line: 5, reason: .index(9)))
        #expect(try File(parsing: "vn 0 0 1 \\").normals.count == 1)
    }

    @Test
    func `comments are kept, also after a statement, and never continue a line`() throws {
        let file = try File(parsing: "# a \\\nv 1 2 3 # b\ng a#b\n#\n")
        #expect(
            file.statements == [
                .comment(" a \\"), .vertex(.init(x: 1, y: 2, z: 3)), .comment(" b"), .groups(["a#b"]), .comment(""),
            ]
        )
    }

    @Test(arguments: ["\n", "\r\n", "\r"])
    func `each kind of line end is read`(end: String) throws {
        #expect(Self.error(["v 1 2 3", "", "", "v"].joined(separator: end))?.line == 4)
    }

    @Test
    func `a statement that is not read is kept as its text`() throws {
        let file = try File(parsing: "  cstype rat\tbspline  \ncurv 0 1 \\\n1 2\nl 1 2\n")
        #expect(file.statements == [.other("cstype rat\tbspline"), .other("curv 0 1  1 2"), .other("l 1 2")])
        #expect(try File(parsing: file.description) == file)
    }
}

extension `Wavefront.OBJ.File Tests` {
    @Test
    func `a file that is written reads back the same`() throws {
        let text = """
            # A square
            mtllib square.mtl
            o Square
            v 0 0 0
            v 0.1 0 1e-7
            v 1 1 0 0.5
            v 0 1e30 0
            vt 0
            vt 0.5 1 0.25
            vn 0 0 -1
            g front
            s 1
            usemtl Red
            f 1/1/1 2/2/1 3/2/1
            f -4 -3 -2 -1
            s off
            p 1 2
            """
        let file = try File(parsing: text)
        #expect(try File(parsing: file.description) == file)
        #expect(try File(file.statements) == file)
    }

    @Test(
        arguments: [
            .vertex(.init(x: .nan, y: 0, z: 0)), .object(""), .object("a\nb"), .material(" a"), .groups(["a b"]),
            .libraries([]), .comment("a\nb"), .other("v 1 2 3"), .other(""), .other("a \\"), .object("a #b"),
        ] as [Wavefront.OBJ.Statement]
    )
    func `a statement that would not read back is refused`(statement: Wavefront.OBJ.Statement) {
        #expect(throws: File.Error.self) { try File([.vertex(.init(x: 0, y: 0, z: 0)), statement]) }
    }

    @Test
    func `the refused statement is named by its line`() {
        #expect(Self.failure { () throws(File.Error) in try File([.object("a"), .groups(["a b"]), .object("c")]) } == Failure(line: 2, reason: .unwritable))
    }
}
