public import ASCII

extension IETF.RFC.`2045`.Charset {

    public enum Error: Swift::Error, Equatable {

        case empty

        case invalidCharacter(String, byte: ASCII.Code, reason: String)

        case nonASCII(String)
    }
}

extension IETF.RFC.`2045`.Charset.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .empty:
            return "Charset identifier cannot be empty"

        case .invalidCharacter(let value, let byte, let reason):
            return
                "Invalid byte 0x\(String(byte.underlying, radix: 16).uppercased()) in '\(value)': \(reason)"

        case .nonASCII(let value):
            return "Non-ASCII byte in '\(value)'"
        }
    }
}

extension IETF.RFC.`2045`.Charset.Error: Swift.Hashable {}
