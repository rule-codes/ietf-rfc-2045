public import ASCII
public import Byte

extension IETF.RFC.`2045`.Parameter {

    public struct Name: Sendable {

        public let rawValue: String

        public init(
            __unchecked: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`2045`.Parameter.Name: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.folded == rhs.lowercased()
    }
}

extension IETF.RFC.`2045`.Parameter.Name: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.folded < rhs.folded
    }
}

extension IETF.RFC.`2045`.Parameter.Name {

    var folded: String {
        rawValue.lowercased()
    }
}

extension IETF.RFC.`2045`.Parameter.Name: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2045`.Parameter.Name: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`2045`.Parameter.Name {

    public init(_ string: some StringProtocol) throws(Error) {
        try Self.validate(string.utf8) { String(string) }
        self.init(__unchecked: (), rawValue: String(string))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try Self.validate(bytes.lazy.map(\.bitPattern)) { IETF.RFC.`2045`.Grammar.text(bytes) }
        self.init(__unchecked: (), rawValue: IETF.RFC.`2045`.Grammar.text(bytes))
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

            guard code.isVisible else {
                throw Error.invalidCharacter(
                    text(),
                    byte: code,
                    reason: "Parameter names must not contain control characters or space"
                )
            }

            guard !IETF.RFC.`2045`.Grammar.tspecials.contains(code) else {
                throw Error.invalidCharacter(
                    text(),
                    byte: code,
                    reason: "Parameter names must not contain tspecials: ()<>@,;:\\\"/[]?="
                )
            }
        }
    }
}

extension IETF.RFC.`2045`.Parameter.Name {

    public static let charset = Self(__unchecked: (), rawValue: "charset")

    public static let boundary = Self(__unchecked: (), rawValue: "boundary")

    public static let name = Self(__unchecked: (), rawValue: "name")

    public static let type = Self(__unchecked: (), rawValue: "type")

    public static let start = Self(__unchecked: (), rawValue: "start")

    public static let startInfo = Self(__unchecked: (), rawValue: "start-info")
}
