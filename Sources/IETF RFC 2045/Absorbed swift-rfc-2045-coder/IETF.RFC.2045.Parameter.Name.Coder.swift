#if Coder
    import ASCII
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`2045`.Parameter.Name {
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`2045`.Parameter.Name.Coder {
        public typealias Output = IETF.RFC.`2045`.Parameter.Name

        public typealias Failure = IETF.RFC.`2045`.Parameter.Name.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            try IETF.RFC.`2045`.Parameter.Name(ascii: input.take(while: IETF.RFC.`2045`.Grammar.isTokenCharacter))
        }

        public borrowing func serialize(
            _ output: Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            Scan.append(output.description, into: &buffer)
        }
    }

    extension IETF.RFC.`2045`.Parameter.Name.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
    extension IETF.RFC.`2045`.Parameter.Name.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`2045`.Parameter.Name.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
