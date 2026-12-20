extension IETF.RFC.`2045` {

    @frozen public struct MIMEVersion: Sendable {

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
        let units = Array(text.utf8)
        guard units.allSatisfy({ $0 < 0x80 }) else {
            throw Error.nonASCII(text)
        }

        var index = Self.skippingWhitespace(units, from: 0)
        guard index < units.count else {
            throw Error.empty
        }

        guard let major = Self.number(units, from: &index),
            index < units.count, units[index] == UInt8(ascii: ".")
        else {
            throw Error.invalidFormat(text)
        }
        index += 1
        guard let minor = Self.number(units, from: &index) else {
            throw Error.invalidFormat(text)
        }
        index = Self.skippingWhitespace(units, from: index)

        var comment: String?
        if index < units.count {
            guard units[index] == UInt8(ascii: "(") else {
                throw Error.invalidFormat(text)
            }
            var end = units.count
            while end > index, Self.isWhitespace(units[end - 1]) { end -= 1 }
            guard units[end - 1] == UInt8(ascii: ")"), end - index >= 2 else {
                throw Error.invalidComment(text, reason: "a comment must close with a parenthesis")
            }
            let inner = String(decoding: units[(index + 1)..<(end - 1)], as: UTF8.self)
            if let reason = Self.commentFault(inner) {
                throw Error.invalidComment(inner, reason: reason)
            }
            comment = inner
        }

        self.init(major: major, minor: minor, uncheckedComment: comment)
    }

    private static func isWhitespace(_ unit: UInt8) -> Bool {
        unit == UInt8(ascii: " ") || unit == UInt8(ascii: "\t")
    }

    private static func skippingWhitespace(_ units: [UInt8], from start: Int) -> Int {
        var index = start
        while index < units.count, isWhitespace(units[index]) { index += 1 }
        return index
    }

    private static func number(_ units: [UInt8], from index: inout Int) -> UInt? {
        let start = index
        var value: UInt = 0
        while index < units.count, (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(units[index]) {
            let (product, overflowA) = value.multipliedReportingOverflow(by: 10)
            let (sum, overflowB) = product.addingReportingOverflow(UInt(units[index] - UInt8(ascii: "0")))
            guard !overflowA, !overflowB else { return nil }
            value = sum
            index += 1
        }
        return index > start ? value : nil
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
                depth += 1
            } else if unit == UInt8(ascii: ")") {
                depth -= 1
                if depth < 0 { return "must not close a parenthesis it did not open" }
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
