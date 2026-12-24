#if Coder
    public import ASCII
    public import Byte
    import IETF_RFC_4648

    extension IETF.RFC.`2045` {
        public enum Base64 {}
    }

    extension IETF.RFC.`2045`.Base64 {

        public static let lineLimit = 76

        public static func encode(_ bytes: [Byte]) -> [ASCII.Code] {
            let step = lineLimit / 4 * 3
            let length = (bytes.count + 2) / 3 * 4
            var output: [ASCII.Code] = []
            output.reserveCapacity(length + length / lineLimit * 2)
            for start in stride(from: 0, to: bytes.count, by: step) {
                if start > 0 {
                    output.append(.cr)
                    output.append(.lf)
                }
                IETF.RFC.`4648`.Base64.encode(bytes[start..<min(start + step, bytes.count)], into: &output)
            }
            return output
        }

        public static func decode(_ bytes: [Byte]) -> [Byte]? {
            var codes: [ASCII.Code] = []
            codes.reserveCapacity(bytes.count)
            for byte in bytes {
                guard byte.bitPattern < 0x80 else { return nil }
                codes.append(ASCII.Code(unchecked: byte))
            }
            return IETF.RFC.`4648`.Base64.decode(codes, strictness: .lenient)
        }
    }
#endif
