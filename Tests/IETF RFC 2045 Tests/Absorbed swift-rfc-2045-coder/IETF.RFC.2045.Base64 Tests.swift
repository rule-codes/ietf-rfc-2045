#if Coder
    import ASCII
    import Byte
    import IETF_RFC_2045
    import Testing

    @Suite
    struct `IETF.RFC.2045.Base64 Tests` {

        static func lines(_ count: Int) -> [Int] {
            let encoded = IETF.RFC.`2045`.Base64.encode([Byte](repeating: Byte(bitPattern: 0), count: count))
            return String(decoding: encoded.map(\.underlying), as: UTF8.self)
                .split(separator: "\r\n", omittingEmptySubsequences: false)
                .map(\.utf8.count)
        }

        @Test(arguments: [
            (0, [0]), (1, [4]), (54, [72]), (57, [76]), (58, [76, 4]),
            (111, [76, 72]), (114, [76, 76]), (115, [76, 76, 4]),
        ])
        func `a line ends at 76 characters and the last line has no break`(count: Int, expected: [Int]) {
            #expect(Self.lines(count) == expected)
        }

        @Test
        func `the lines hold the plain base64 text`() {
            let encoded = IETF.RFC.`2045`.Base64.encode([Byte](utf8: String(repeating: "Man", count: 20)))
            #expect(
                encoded.map(\.byte)
                    == [Byte](utf8: String(repeating: "TWFu", count: 19) + "\r\nTWFu")
            )
        }

        @Test(arguments: [0, 1, 2, 3, 56, 57, 58, 113, 114, 115, 1000])
        func `content comes back from its lines`(count: Int) {
            let content = (0..<count).map { Byte(bitPattern: UInt8(truncatingIfNeeded: $0)) }
            let encoded = IETF.RFC.`2045`.Base64.encode(content).map(\.byte)
            #expect(IETF.RFC.`2045`.Base64.decode(encoded) == content)
        }

        @Test
        func `one long line and bare line feeds are read too`() {
            let content = [Byte](utf8: String(repeating: "Man", count: 40))
            let line = String(repeating: "TWFu", count: 40)
            let broken = String(repeating: "TWFu", count: 19) + "\n" + String(repeating: "TWFu", count: 21) + "\r\n"
            #expect(IETF.RFC.`2045`.Base64.decode([Byte](utf8: line)) == content)
            #expect(IETF.RFC.`2045`.Base64.decode([Byte](utf8: broken)) == content)
        }

        @Test
        func `spaces and tabs between the codes are skipped`() {
            #expect(IETF.RFC.`2045`.Base64.decode([Byte](utf8: " TW\tFu TWFu ")) == [Byte](utf8: "ManMan"))
        }

        @Test
        func `text outside the alphabet is refused`() {
            #expect(IETF.RFC.`2045`.Base64.decode([Byte](utf8: "not!!valid")) == nil)
            #expect(IETF.RFC.`2045`.Base64.decode([Byte](utf8: "é")) == nil)
        }
    }
#endif
