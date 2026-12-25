extension Wavefront.OBJ.File {

    public init(
        parsing text: some StringProtocol,
        isCancelled: () -> Bool = { false },
        skipping isSkipped: (Self.Error) -> Bool = { _ in false }
    ) throws(Error) {
        var reader = Reader()
        func read(_ text: Substring, line: Int) throws(Error) {
            do throws(Error) {
                try reader.read(text, line: line)
            } catch {
                guard isSkipped(error) else { throw error }
            }
        }
        var joined: (text: String, line: Int)?
        var number = 0
        for line in String(text).split(omittingEmptySubsequences: false, whereSeparator: \.isLineEnd) {
            if number.isMultiple(of: 512), isCancelled() { throw Error(line: number + 1, reason: .cancelled) }
            number += 1
            let mark = line.commentStart
            let body = line[..<(mark ?? line.endIndex)]
            let start = joined?.line ?? number
            if mark == nil, body.last == "\\" {
                joined = ((joined?.text ?? "") + body.dropLast() + " ", start)
                continue
            }
            try read(joined.map { Substring($0.text + body) } ?? body, line: start)
            joined = nil
            if let mark { reader.statements.append(.comment(String(line[mark...].dropFirst()))) }
        }
        if let joined { try read(Substring(joined.text), line: joined.line) }
        try reader.finish(skipping: isSkipped)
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
