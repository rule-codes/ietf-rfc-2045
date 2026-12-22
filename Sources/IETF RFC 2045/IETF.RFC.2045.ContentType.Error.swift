public import IETF_RFC_6838

extension IETF.RFC.`2045`.ContentType {

    public enum Error: Swift::Error, Equatable {

        case empty

        case missingSeparator(String)

        case emptyType(String)

        case emptySubtype(String)

        case invalidName(String, IETF.RFC.`6838`.MediaType.Name.Error)

        case invalidParameter(String, reason: String)

        case nonASCII(String)
    }
}

extension IETF.RFC.`2045`.ContentType.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Content-Type cannot be empty"

        case .missingSeparator(let value):
            return "Missing '/' separator in '\(value)'"

        case .emptyType(let value):
            return "Type component is empty in '\(value)'"

        case .emptySubtype(let value):
            return "Subtype component is empty in '\(value)'"

        case .invalidName(let value, let error):
            return "Invalid type or subtype '\(value)': \(error)"

        case .invalidParameter(let value, let reason):
            return "Invalid parameter in '\(value)': \(reason)"

        case .nonASCII(let value):
            return "Non-ASCII byte in '\(value)'"
        }
    }
}

extension IETF.RFC.`2045`.ContentType.Error: Swift.Hashable {}
