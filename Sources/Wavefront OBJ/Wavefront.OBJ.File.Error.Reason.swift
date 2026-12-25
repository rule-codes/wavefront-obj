extension Wavefront.OBJ.File.Error {
    @frozen public enum Reason: Swift::Error, Hashable {
        case number(String)
        case argumentCount(Int)
        case corner(String)
        case index(Int)
        case cornerCount(Int)
        case mixedCorners
        case smoothing(String)
        case name
        case unwritable
        case cancelled
    }
}
