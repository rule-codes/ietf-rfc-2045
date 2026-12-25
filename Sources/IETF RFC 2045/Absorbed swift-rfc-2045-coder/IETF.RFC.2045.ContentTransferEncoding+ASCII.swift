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
            self = [Byte](contentTransferEncoding.rawValue.utf8.lazy.map(Byte.init(bitPattern:)))
        }

        public init(_ contentTransferEncoding: IETF.RFC.`2045`.ContentTransferEncoding.Type) {
            self = [Byte]("Content-Transfer-Encoding".utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif
