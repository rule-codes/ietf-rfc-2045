import ASCII
import Byte
import IETF_RFC_2045
import Testing

@Suite
struct `IETF.RFC.2045.Charset Tests` {

    @Test
    func `a charset reads from its text form`() throws {
        let charset = try IETF.RFC.`2045`.Charset("utf-8")
        #expect(charset == IETF.RFC.`2045`.Charset.utf8)
        #expect(charset.description == "UTF-8")
    }

    @Test
    func `a charset reads from ASCII bytes`() throws {
        let charset = try IETF.RFC.`2045`.Charset(ascii: [Byte](utf8: "iso-8859-1"))
        #expect(charset == IETF.RFC.`2045`.Charset.iso88591)
    }

    @Test
    func `charsets compare case-insensitively`() throws {
        #expect(try IETF.RFC.`2045`.Charset("UTF-8") == IETF.RFC.`2045`.Charset("utf-8"))
        #expect(try IETF.RFC.`2045`.Charset("us-ascii") == "US-ASCII")
    }

    @Test
    func `the standard charsets spell their IANA names`() {
        #expect(IETF.RFC.`2045`.Charset.utf8.rawValue == "UTF-8")
        #expect(IETF.RFC.`2045`.Charset.usASCII.rawValue == "US-ASCII")
        #expect(IETF.RFC.`2045`.Charset.iso88591.rawValue == "ISO-8859-1")
        #expect(IETF.RFC.`2045`.Charset.iso88592.rawValue == "ISO-8859-2")
        #expect(IETF.RFC.`2045`.Charset.iso885915.rawValue == "ISO-8859-15")
        #expect(IETF.RFC.`2045`.Charset.utf16.rawValue == "UTF-16")
        #expect(IETF.RFC.`2045`.Charset.utf16BE.rawValue == "UTF-16BE")
        #expect(IETF.RFC.`2045`.Charset.utf16LE.rawValue == "UTF-16LE")
        #expect(IETF.RFC.`2045`.Charset.utf32.rawValue == "UTF-32")
        #expect(IETF.RFC.`2045`.Charset.windows1252.rawValue == "WINDOWS-1252")
    }

    @Test
    func `an empty charset identifier is refused`() {
        #expect(throws: IETF.RFC.`2045`.Charset.Error.empty) {
            try IETF.RFC.`2045`.Charset("")
        }
    }

    @Test
    func `a charset identifier with a space is refused`() throws {
        #expect(throws: IETF.RFC.`2045`.Charset.Error.self) {
            try IETF.RFC.`2045`.Charset("utf 8")
        }
    }

    @Test
    func `a charset identifier with a tspecial is refused`() {
        for text in ["utf-8;", "utf/8", "utf=8", "\"utf-8\"", "(utf-8)", "utf,8"] {
            #expect(throws: IETF.RFC.`2045`.Charset.Error.self) {
                try IETF.RFC.`2045`.Charset(text)
            }
        }
    }

    @Test
    func `a charset identifier with non-tspecial symbols is accepted`() throws {
        let charset = try IETF.RFC.`2045`.Charset("x-user_defined.1+a")
        #expect(charset.rawValue == "X-USER_DEFINED.1+A")
    }

    @Test
    func `a charset identifier outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`2045`.Charset.Error.nonASCII("utf-8é")) {
            try IETF.RFC.`2045`.Charset("utf-8é")
        }
    }

    @Test
    func `an invalid charset identifier has no raw representation`() {
        #expect(IETF.RFC.`2045`.Charset(rawValue: "") == nil)
    }

    @Test
    func `charsets read from text in another case are one member of a set`() throws {
        #expect(Set([try IETF.RFC.`2045`.Charset("utf-8"), .utf8]).count == 1)
    }

    @Test
    func `a missing charset equals no identifier, and a present one matches in any case`() {
        let missing: IETF.RFC.`2045`.Charset? = nil
        let present: IETF.RFC.`2045`.Charset? = .utf8
        #expect(!(missing == "utf-8"))
        #expect(present == "utf-8")
    }

    @Test
    func `a charset read from bytes that are no token is refused with its text`() {
        #expect(throws: IETF.RFC.`2045`.Charset.Error.nonASCII("utf-8é")) {
            try IETF.RFC.`2045`.Charset(ascii: [Byte](utf8: "utf-8é"))
        }
    }

    @Test
    func `a valid charset identifier has a raw representation`() {
        #expect(IETF.RFC.`2045`.Charset(rawValue: "utf-8") == .utf8)
    }

    @Test
    func `the first character that is no token character is named, unless an octet is outside ASCII`() {
        #expect {
            try IETF.RFC.`2045`.Charset("a b;c")
        } throws: { error in
            guard case .invalidCharacter("a b;c", let byte, _)? = error as? IETF.RFC.`2045`.Charset.Error else { return false }
            return byte.underlying == UInt8(ascii: " ")
        }
        #expect(throws: IETF.RFC.`2045`.Charset.Error.nonASCII("a b\u{80}")) {
            try IETF.RFC.`2045`.Charset("a b\u{80}")
        }
    }
}
