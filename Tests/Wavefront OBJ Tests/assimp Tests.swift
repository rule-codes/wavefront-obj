import Byte
import File_System
import Standard_Library_Extensions_Test_Support
import Testing
import Wavefront_OBJ

@Suite(.hang)
struct `assimp Tests` {
    @Test(.hang, arguments: `assimp Tests`.files)
    func `a sample is read, or refused for its listed reason`(_ file: String) throws {
        let bytes = try Self.bytes(of: file)
        var refusal: Refusal?
        if let text = String(validating: bytes.lazy.map(\.bitPattern), as: UTF8.self) {
            do throws(Wavefront.OBJ.File.Error) {
                _ = try Wavefront.OBJ.File(parsing: text)
            } catch {
                refusal = .refused(line: error.line, error.reason)
            }
        } else {
            refusal = .notUTF8
        }
        #expect(refusal == Self.refused[file]?.refusal)
    }
}

extension `assimp Tests` {
    enum Refusal: Sendable, Equatable {
        case notUTF8

        case refused(line: Int, Wavefront.OBJ.File.Error.Reason)
    }

    struct Listed: Sendable {
        let refusal: Refusal

        let reason: String
    }

    static let files = [
        "WusonOBJ.obj",
        "box.obj",
        "box_UTF16BE.obj",
        "box_longline.obj",
        "box_mat_with_spaces.obj",
        "box_without_lineending.obj",
        "concave_polygon.obj",
        "cube_mtllib_after_g.obj",
        "cube_usemtl.obj",
        "cube_with_vertexcolors.obj",
        "cube_with_vertexcolors_uni.obj",
        "empty_mat.obj",
        "mtl_different_folder.obj",
        "multiple_spaces.obj",
        "number_formats.obj",
        "only_a_part_of_vertexcolors.obj",
        "point_cloud.obj",
        "regr01.obj",
        "regr_3429812.obj",
        "space_in_material_name.obj",
        "spider.obj",
        "testline.obj",
        "testmixed.obj",
        "testpoints.obj",
    ]

    static let refused: [String: Listed] = [
        "box_UTF16BE.obj": Listed(refusal: .notUTF8, reason: "the file is UTF-16 with a byte order mark, and the reader takes text"),
        "empty_mat.obj": Listed(refusal: .refused(line: 233, .name), reason: "`usemtl` names no material"),
        "number_formats.obj": Listed(refusal: .refused(line: 11, .number("3.1+e2")), reason: "`3.1+e2` is not a number"),
        "regr01.obj": Listed(refusal: .notUTF8, reason: "a material name holds the Latin-1 byte 0xE6, so the file is not UTF-8"),
    ]

    static func bytes(of file: String) throws -> [Byte] {
        let folder = #filePath.prefix(upTo: #filePath.lastIndex { $0 == "/" || $0 == "\\" } ?? #filePath.endIndex)
        return try File.System.Read.Full.bytes(at: try File.Path(validating: folder + "/Fixtures/assimp/" + file))
    }
}
