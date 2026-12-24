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
        let units = text.utf8
        guard units.allSatisfy({ $0 < 0x80 }) else {
            throw Error.nonASCII(text)
        }

        var index = Self.skippingWhitespace(units, from: units.startIndex)
        guard index != units.endIndex else {
            throw Error.empty
        }

        guard let major = Self.number(units, from: &index),
            index != units.endIndex, units[index] == UInt8(ascii: ".")
        else {
            throw Error.invalidFormat(text)
        }
        units.formIndex(after: &index)
        guard let minor = Self.number(units, from: &index) else {
            throw Error.invalidFormat(text)
        }
        index = Self.skippingWhitespace(units, from: index)

        var comment: String?
        if index != units.endIndex {
            guard units[index] == UInt8(ascii: "(") else {
                throw Error.invalidFormat(text)
            }
            var last = units.index(before: units.endIndex)
            while last > index, Self.isWhitespace(units[last]) { units.formIndex(before: &last) }
            guard units[last] == UInt8(ascii: ")"), last > index else {
                throw Error.invalidComment(text, reason: "a comment must close with a parenthesis")
            }
            let inner = String(decoding: units[units.index(after: index)..<last], as: UTF8.self)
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

    private static func skippingWhitespace(_ units: String.UTF8View, from start: String.Index) -> String.Index {
        var index = start
        while index != units.endIndex, isWhitespace(units[index]) { units.formIndex(after: &index) }
        return index
    }

    private static func number(_ units: String.UTF8View, from index: inout String.Index) -> UInt? {
        let start = index
        var value: UInt = 0
        while index != units.endIndex, (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(units[index]) {
            let (product, overflowA) = value.multipliedReportingOverflow(by: 10)
            let (sum, overflowB) = product.addingReportingOverflow(UInt(units[index] - UInt8(ascii: "0")))
            guard !overflowA, !overflowB else { return nil }
            value = sum
            units.formIndex(after: &index)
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
