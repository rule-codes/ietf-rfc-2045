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
        try self.init(units: bytes.lazy.map(\.bitPattern)) { IETF.RFC.`2045`.Grammar.text(bytes) }
    }

    @inlinable
    init<Units: Swift::Collection>(
        units: Units,
        text: () -> String
    ) throws(Error) where Units.Element == UInt8 {

        guard IETF.RFC.`2045`.Grammar.isASCII(units) else {
            throw Error.nonASCII(text())
        }

        var trimmedStart: Units.Index?
        var trimmedEnd = units.startIndex
        var index = units.startIndex
        while index != units.endIndex {
            let next = units.index(after: index)
            let code = ASCII.Code(units[index])
            if code != ASCII.Code.space && code != ASCII.Code.htab {
                if trimmedStart == nil { trimmedStart = index }
                trimmedEnd = next
            }
            index = next
        }

        guard let trimmedStart else {
            throw Error.empty
        }

        let trimmed = units[trimmedStart..<trimmedEnd]
        for contentTransferEncoding in Self.all
        where trimmed.elementsEqual(
            contentTransferEncoding.rawValue.utf8,
            by: { ASCII.Code($0).lowercased().underlying == $1 }
        ) {
            self = contentTransferEncoding
            return
        }

        throw Error.unrecognizedEncoding(text())
    }

    @usableFromInline
    static let all: [Self] = [.sevenBit, .eightBit, .binary, .quotedPrintable, .base64]
}
