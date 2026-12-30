public import ASCII
public import Byte

extension IETF.RFC.`2045` {

    public enum ContentTransferEncoding: String, Hashable, Sendable {

        case sevenBit = "7bit"

        case eightBit = "8bit"

        case binary = "binary"

        case quotedPrintable = "quoted-printable"

        case base64 = "base64"
    }
}

extension IETF.RFC.`2045`.ContentTransferEncoding {

    public var isBinarySafe: Bool {
        switch self {
        case .base64, .quotedPrintable:
            return true

        case .sevenBit, .eightBit, .binary:
            return false
        }
    }

    public var isEncoded: Bool {
        switch self {
        case .base64, .quotedPrintable:
            return true

        case .sevenBit, .eightBit, .binary:
            return false
        }
    }
}

extension IETF.RFC.`2045`.ContentTransferEncoding: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`2045`.ContentTransferEncoding {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(units: string.utf8) { String(string) }
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(units: bytes.lazy.map { $0.bitPattern }) { IETF.RFC.`2045`.Grammar.text(bytes) }
    }

    @inlinable
    init<Units: Swift::Collection>(
        units: Units,
        text: () -> String
    ) throws(Error) where Units.Element == UInt8 {

        guard IETF.RFC.`2045`.Grammar.isASCII(units) else {
            throw Error.nonASCII(text())
        }

        let name = units.drop { Self.isBlank($0) }
        guard !name.isEmpty else {
            throw Error.empty
        }

        for contentTransferEncoding in Self.all where contentTransferEncoding.isNamed(by: name) {
            self = contentTransferEncoding
            return
        }

        throw Error.unrecognizedEncoding(text())
    }

    @inlinable
    static func isBlank(_ unit: UInt8) -> Bool {
        unit == ASCII.Code.space.underlying || unit == ASCII.Code.htab.underlying
    }

    @inlinable
    func isNamed<Units: Swift::Collection>(by units: Units) -> Bool where Units.Element == UInt8 {
        var units = units.makeIterator()
        for expected in rawValue.utf8 {
            guard let unit = units.next(),
                unit == expected || ASCII.Classification.isUppercase(unit) && unit | 0x20 == expected
            else { return false }
        }
        while let unit = units.next() {
            guard Self.isBlank(unit) else { return false }
        }
        return true
    }

    @usableFromInline
    static let all: [Self] = [.sevenBit, .eightBit, .binary, .quotedPrintable, .base64]
}
