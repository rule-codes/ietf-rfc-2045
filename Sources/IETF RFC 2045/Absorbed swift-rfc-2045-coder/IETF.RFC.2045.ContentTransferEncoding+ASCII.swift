#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2045`.ContentTransferEncoding: ASCII.Parseable {}

    extension IETF.RFC.`2045`.ContentTransferEncoding: ASCII.Serializable,
        Binary.Serializable
    {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.ContentTransferEncoding,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Scan.append(value.rawValue, into: &buffer)
        }

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.ContentTransferEncoding,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Scan.append(value.rawValue, into: &buffer)
        }
    }

    extension [Byte] {

        public init(_ contentTransferEncoding: IETF.RFC.`2045`.ContentTransferEncoding) {
            self = [Byte](bitPatterns: contentTransferEncoding.rawValue.utf8)
        }

        public init(_ contentTransferEncoding: IETF.RFC.`2045`.ContentTransferEncoding.Type) {
            self = [Byte](utf8: "Content-Transfer-Encoding")
        }
    }
#endif
