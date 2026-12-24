#if Coder
    public import ASCII
    public import Byte
    import Cursor
    import IETF_RFC_5322

    @usableFromInline
    enum Scan {
    }

    extension Scan {
        static func skipWhitespace<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) {
            _ = IETF.RFC.`5322`.Scan.run(&input, while: isWhitespace)
        }

        static func take<Input: Cursor.`Protocol`<Byte, Never>>(
            _ input: inout Input,
            _ code: ASCII.Code
        ) -> Bool {
            let mark = input.checkpoint
            guard let next = input.next(), next == code.byte else {
                input.seek(to: mark)
                return false
            }
            return true
        }

        static func isWhitespace(_ byte: Byte) -> Bool {
            byte == ASCII.Code.space.byte || byte == ASCII.Code.htab.byte
        }

        @inlinable
        static func append<Buffer: RangeReplaceableCollection<Byte>>(
            _ string: String,
            into buffer: inout Buffer
        ) {
            buffer.append(contentsOf: string.utf8.lazy.map(Byte.init(bitPattern:)))
        }

        @inlinable
        static func append<Buffer: RangeReplaceableCollection<ASCII.Code>>(
            _ string: String,
            into buffer: inout Buffer
        ) {
            buffer.append(contentsOf: string.utf8.lazy.map { ASCII.Code($0) })
        }
    }
#endif
