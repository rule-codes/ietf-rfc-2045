extension IETF.RFC.`2045`.MIMEVersion {

    public enum Error: Swift::Error, Equatable {

        case empty

        case invalidFormat(String)

        case nonASCII(String)

        case invalidComment(String, reason: String)
    }
}

extension IETF.RFC.`2045`.MIMEVersion.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "MIME-Version cannot be empty"

        case .invalidFormat(let value):
            return "Invalid MIME-Version '\(value)' (must be: 1*DIGIT \".\" 1*DIGIT, as in 1.0)"

        case .nonASCII(let value):
            return "Non-ASCII byte in '\(value)'"

        case .invalidComment(let value, let reason):
            return "Invalid MIME-Version comment '\(value)': \(reason)"
        }
    }
}

extension IETF.RFC.`2045`.MIMEVersion.Error: Swift.Hashable {}
