#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2045`.Parameter.Name: ASCII.Parseable {}

    extension IETF.RFC.`2045`.Parameter.Name: ASCII.Serializable,
        Binary.Serializable
    {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.Parameter.Name,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Scan.append(value.rawValue, into: &buffer)
        }

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.Parameter.Name,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Scan.append(value.rawValue, into: &buffer)
        }
    }

    extension [Byte] {

        public init(_ name: IETF.RFC.`2045`.Parameter.Name) {
            self = [Byte](name.description.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif
