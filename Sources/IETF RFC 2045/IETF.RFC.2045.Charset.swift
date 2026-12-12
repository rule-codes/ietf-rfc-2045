public import ASCII
public import Byte

extension IETF.RFC.`2045` {

    public struct Charset: Sendable {

        public let rawValue: String

        public init(
            __unchecked: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`2045`.Charset: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.folded == rhs.uppercased()
    }
}

public func == (lhs: IETF.RFC.`2045`.Charset?, rhs: String) -> Bool {
    guard let lhs else { return false }
    return lhs.folded == rhs.uppercased()
}

extension IETF.RFC.`2045`.Charset {

    var folded: String {
        rawValue.uppercased()
    }
}

extension IETF.RFC.`2045`.Charset: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2045`.Charset: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`2045`.Charset {

    public init(_ string: some StringProtocol) throws(Error) {
        try Self.validate(string.utf8) { String(string) }
        self.init(__unchecked: (), rawValue: String(string).uppercased())
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try Self.validate(bytes.lazy.map(\.bitPattern)) { IETF.RFC.`2045`.Grammar.text(bytes) }
        self.init(
            __unchecked: (),
            rawValue: IETF.RFC.`2045`.Grammar.text(bytes).uppercased()
        )
    }

    @inlinable
    static func validate<Units: Swift::Collection>(
        _ units: Units,
        text: () -> String
    ) throws(Error) where Units.Element == UInt8 {

        guard !units.isEmpty else {
            throw Error.empty
        }

        guard IETF.RFC.`2045`.Grammar.isASCII(units) else {
            throw Error.nonASCII(text())
        }

        for unit in units {
            let code = ASCII.Code(unit)
            guard IETF.RFC.`2045`.Grammar.isTokenCharacter(code) else {
                throw Error.invalidCharacter(
                    text(),
                    byte: code,
                    reason: "Charset identifiers must be tokens: no space, controls or tspecials ()<>@,;:\\\"/[]?="
                )
            }
        }
    }
}

extension IETF.RFC.`2045`.Charset {

    public static let utf8 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "UTF-8")

    public static let usASCII = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "US-ASCII")

    public static let iso88591 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "ISO-8859-1")

    public static let utf16 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "UTF-16")

    public static let utf16BE = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "UTF-16BE")

    public static let utf16LE = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "UTF-16LE")

    public static let utf32 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "UTF-32")

    public static let iso88592 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "ISO-8859-2")

    public static let iso885915 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "ISO-8859-15")

    public static let windows1252 = IETF.RFC.`2045`.Charset(__unchecked: (), rawValue: "WINDOWS-1252")
}
