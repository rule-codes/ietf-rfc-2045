#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2045`.Charset: ASCII.Parseable {}

    extension IETF.RFC.`2045`.Charset: ASCII.Serializable, Binary.Serializable {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.Charset,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Scan.append(value.rawValue, into: &buffer)
        }

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.Charset,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Scan.append(value.rawValue, into: &buffer)
        }
    }

    extension [Byte] {

        public init(_ charset: IETF.RFC.`2045`.Charset) {
            self = [Byte](bitPatterns: charset.description.utf8)
        }
    }
#endif
