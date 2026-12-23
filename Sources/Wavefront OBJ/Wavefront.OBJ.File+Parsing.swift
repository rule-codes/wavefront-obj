extension Wavefront.OBJ.File {

    public init(parsing text: some StringProtocol) throws(Error) {
        var reader = Reader()
        var joined: (text: String, line: Int)?
        var number = 0
        for line in String(text).split(omittingEmptySubsequences: false, whereSeparator: \.isLineEnd) {
            number += 1
            let mark = line.commentStart
            let body = line[..<(mark ?? line.endIndex)]
            let start = joined?.line ?? number
            if mark == nil, body.last == "\\" {
                joined = ((joined?.text ?? "") + body.dropLast() + " ", start)
                continue
            }
            try reader.read(joined.map { Substring($0.text + body) } ?? body, line: start)
            joined = nil
            if let mark { reader.statements.append(.comment(String(line[mark...].dropFirst()))) }
        }
        if let joined { try reader.read(Substring(joined.text), line: joined.line) }
        try reader.finish()
        self.init(validated: reader.statements)
    }
}

extension Character {
    fileprivate var isLineEnd: Bool { self == "\n" || self == "\r\n" || self == "\r" }
    var isBlank: Bool { self == " " || self == "\t" }
}

extension Substring {
    fileprivate var commentStart: Index? {
        var isWordStart = true
        for index in indices {
            if isWordStart, self[index] == "#" { return index }
            isWordStart = self[index].isBlank
        }
        return nil
    }

    var trimmed: Substring {
        var rest = drop(while: \.isBlank)
        while rest.last?.isBlank == true { rest.removeLast() }
        return rest
    }
}
