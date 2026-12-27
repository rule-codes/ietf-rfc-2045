extension IETF.RFC.`2045` {

    @frozen public struct MIMEVersion {

        public let major: UInt

        public let minor: UInt

        public let comment: String?

        public init(major: UInt, minor: UInt, comment: String? = nil) throws(Error) {
            if let comment, let reason = Self.commentFault(comment) {
                throw Error.invalidComment(comment, reason: reason)
            }
            self.major = major
            self.minor = minor
            self.comment = comment
        }
    }
}

extension IETF.RFC.`2045`.MIMEVersion {

    public static let current = Self(major: 1, minor: 0, uncheckedComment: nil)

    init(major: UInt, minor: UInt, uncheckedComment: String?) {
        self.major = major
        self.minor = minor
        self.comment = uncheckedComment
    }
}

extension IETF.RFC.`2045`.MIMEVersion: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.major == rhs.major && lhs.minor == rhs.minor
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(major)
        hasher.combine(minor)
    }
}

extension IETF.RFC.`2045`.MIMEVersion {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        guard text.utf8.allSatisfy({ $0 < 0x80 }) else {
            throw Error.nonASCII(text)
        }

        var units = text.utf8.makeIterator()
        var unit = units.next()
        Self.skipWhitespace(from: &unit, in: &units)
        guard unit != nil else {
            throw Error.empty
        }

        guard let major = Self.number(from: &unit, in: &units), unit == UInt8(ascii: ".") else {
            throw Error.invalidFormat(text)
        }
        unit = units.next()
        guard let minor = Self.number(from: &unit, in: &units) else {
            throw Error.invalidFormat(text)
        }

        Self.skipWhitespace(from: &unit, in: &units)

        guard let open = unit else {
            self.init(major: major, minor: minor, uncheckedComment: nil)
            return
        }
        guard open == UInt8(ascii: "(") else {
            throw Error.invalidFormat(text)
        }
        var rest = text.utf8.drop { $0 != open }.dropFirst()
        while let last = rest.last, Self.isWhitespace(last) { rest = rest.dropLast() }
        guard rest.last == UInt8(ascii: ")") else {
            throw Error.invalidComment(text, reason: "a comment must close with a parenthesis")
        }
        let comment = String(decoding: rest.dropLast(), as: UTF8.self)
        if let reason = Self.commentFault(comment) {
            throw Error.invalidComment(comment, reason: reason)
        }
        self.init(major: major, minor: minor, uncheckedComment: comment)
    }

    private static func isWhitespace(_ unit: UInt8) -> Bool {
        unit == UInt8(ascii: " ") || unit == UInt8(ascii: "\t")
    }

    private static func skipWhitespace(from unit: inout UInt8?, in units: inout String.UTF8View.Iterator) {
        while let blank = unit, isWhitespace(blank) { unit = units.next() }
    }

    private static func number(from unit: inout UInt8?, in units: inout String.UTF8View.Iterator) -> UInt? {
        var value: UInt?
        while let digit = unit, digit >= UInt8(ascii: "0"), digit <= UInt8(ascii: "9") {
            let (tens, isTooLarge) = (value ?? 0).multipliedReportingOverflow(by: 10)
            let (sum, isOver) = tens.addingReportingOverflow(UInt(digit &- UInt8(ascii: "0")))
            guard !isTooLarge, !isOver else { return nil }
            value = sum
            unit = units.next()
        }
        return value
    }

    static func commentFault(_ comment: String) -> String? {
        var depth = 0
        var escaped = false
        for unit in comment.utf8 {
            guard unit >= 0x20 && unit < 0x7F || unit == UInt8(ascii: "\t") else {
                return "must be printable 7-bit ASCII, with no CR or LF"
            }
            if escaped {
                escaped = false
            } else if unit == UInt8(ascii: "\\") {
                escaped = true
            } else if unit == UInt8(ascii: "(") {
                depth &+= 1
            } else if unit == UInt8(ascii: ")") {
                guard depth > 0 else { return "must not close a parenthesis it did not open" }
                depth &-= 1
            }
        }
        if escaped { return "must not end in a lone backslash" }
        if depth != 0 { return "must close every parenthesis it opens" }
        return nil
    }
}

extension IETF.RFC.`2045`.MIMEVersion: CustomStringConvertible {

    public var description: String {
        guard let comment else { return "\(major).\(minor)" }
        return "\(major).\(minor) (\(comment))"
    }
}
