#if Coder
    import ASCII
    public import Byte
    public import Coder
    public import Cursor
    import IETF_RFC_5322
    import Parser
    import Serializer

    extension IETF.RFC.`2045`.ContentTransferEncoding {
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`2045`.ContentTransferEncoding.Coder {
        public typealias Output = IETF.RFC.`2045`.ContentTransferEncoding

        public typealias Failure = IETF.RFC.`2045`.ContentTransferEncoding.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            Scan.skipWhitespace(&input)
            let bytes = IETF.RFC.`5322`.Scan.run(&input, while: IETF.RFC.`2045`.Grammar.isTokenCharacter)
            do throws(Failure) {
                return try IETF.RFC.`2045`.ContentTransferEncoding(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(
            _ output: Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            Scan.append(output.description, into: &buffer)
        }
    }
#endif
