import Byte
import IETF_RFC_2045
import Testing

@Suite
struct `IETF.RFC.2045.ContentTransferEncoding Tests` {

    @Test
    func `an encoding reads from its text form`() throws {
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("base64") == .base64)
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("quoted-printable") == .quotedPrintable)
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("7bit") == .sevenBit)
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("8bit") == .eightBit)
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("binary") == .binary)
    }

    @Test
    func `an encoding reads from ASCII bytes`() throws {
        let encoding = try IETF.RFC.`2045`.ContentTransferEncoding(ascii: [Byte](utf8: "base64"))
        #expect(encoding == .base64)
    }

    @Test
    func `an encoding name is case-insensitive and ignores surrounding whitespace`() throws {
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("BASE64") == .base64)
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("  Quoted-Printable  ") == .quotedPrintable)
    }

    @Test
    func `an encoding spells its RFC 2045 mechanism name`() {
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.sevenBit.description == "7bit")
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.eightBit.description == "8bit")
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.binary.description == "binary")
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.quotedPrintable.description == "quoted-printable")
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.base64.description == "base64")
    }

    @Test
    func `the encoded mechanisms are the ones that survive a seven-bit transport`() {
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.base64.isEncoded)
        #expect(IETF.RFC.`2045`.ContentTransferEncoding.quotedPrintable.isEncoded)
        #expect(!IETF.RFC.`2045`.ContentTransferEncoding.sevenBit.isEncoded)
        #expect(!IETF.RFC.`2045`.ContentTransferEncoding.eightBit.isEncoded)
        #expect(!IETF.RFC.`2045`.ContentTransferEncoding.binary.isEncoded)

        #expect(IETF.RFC.`2045`.ContentTransferEncoding.base64.isBinarySafe)
        #expect(!IETF.RFC.`2045`.ContentTransferEncoding.binary.isBinarySafe)
    }

    @Test
    func `an empty encoding name is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentTransferEncoding.Error.empty) {
            try IETF.RFC.`2045`.ContentTransferEncoding("   ")
        }
    }

    @Test
    func `an unknown encoding name is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentTransferEncoding.Error.unrecognizedEncoding("uuencode")) {
            try IETF.RFC.`2045`.ContentTransferEncoding("uuencode")
        }
    }

    @Test
    func `an encoding name outside ASCII is refused and named`() {
        let error = IETF.RFC.`2045`.ContentTransferEncoding.Error.nonASCII("base64é")
        #expect(throws: error) { try IETF.RFC.`2045`.ContentTransferEncoding("base64é") }
        #expect(error.description == "Non-ASCII byte in 'base64é'")
    }

    @Test(arguments: ["base6", "base644", "base64 x", "base 64", "b\u{01}se64", "quoted\rprintable", "\u{17}bit"])
    func `a name that only resembles an encoding is refused`(text: String) {
        #expect(throws: IETF.RFC.`2045`.ContentTransferEncoding.Error.unrecognizedEncoding(text)) {
            try IETF.RFC.`2045`.ContentTransferEncoding(text)
        }
    }

    @Test
    func `tabs around an encoding name are ignored`() throws {
        #expect(try IETF.RFC.`2045`.ContentTransferEncoding("\t8BIT \t") == .eightBit)
    }
}
