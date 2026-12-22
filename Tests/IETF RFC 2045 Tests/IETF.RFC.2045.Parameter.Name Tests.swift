import Byte
import IETF_RFC_2045
import Testing

@Suite
struct `IETF.RFC.2045.Parameter.Name Tests` {

    @Test
    func `a parameter name reads from its text form`() throws {
        let name = try IETF.RFC.`2045`.Parameter.Name("charset")
        #expect(name == IETF.RFC.`2045`.Parameter.Name.charset)
    }

    @Test
    func `a parameter name reads from ASCII bytes`() throws {
        let name = try IETF.RFC.`2045`.Parameter.Name(ascii: [Byte](utf8: "boundary"))
        #expect(name == IETF.RFC.`2045`.Parameter.Name.boundary)
    }

    @Test
    func `parameter names compare case-insensitively`() throws {
        #expect(try IETF.RFC.`2045`.Parameter.Name("CharSet") == IETF.RFC.`2045`.Parameter.Name("charset"))
        #expect(try IETF.RFC.`2045`.Parameter.Name("BOUNDARY") == "boundary")
    }

    @Test
    func `a parameter name keeps the spelling it was given`() throws {
        let name = try IETF.RFC.`2045`.Parameter.Name("CharSet")
        #expect(name.rawValue == "CharSet")
        #expect(name.description == "CharSet")
    }

    @Test
    func `the standard parameter names spell their RFC 2045 attribute names`() {
        #expect(IETF.RFC.`2045`.Parameter.Name.charset.rawValue == "charset")
        #expect(IETF.RFC.`2045`.Parameter.Name.boundary.rawValue == "boundary")
        #expect(IETF.RFC.`2045`.Parameter.Name.name.rawValue == "name")
    }

    @Test
    func `parameter names order case-insensitively`() throws {
        #expect(try IETF.RFC.`2045`.Parameter.Name("Boundary") < IETF.RFC.`2045`.Parameter.Name("charset"))
    }

    @Test
    func `an empty parameter name is refused`() {
        #expect(throws: IETF.RFC.`2045`.Parameter.Name.Error.empty) {
            try IETF.RFC.`2045`.Parameter.Name("")
        }
    }

    @Test
    func `a parameter name containing a tspecial is refused`() {
        #expect(throws: IETF.RFC.`2045`.Parameter.Name.Error.self) {
            try IETF.RFC.`2045`.Parameter.Name("char;set")
        }
    }

    @Test
    func `a parameter name containing a space is refused`() {
        #expect(throws: IETF.RFC.`2045`.Parameter.Name.Error.self) {
            try IETF.RFC.`2045`.Parameter.Name("char set")
        }
    }

    @Test
    func `a parameter name outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`2045`.Parameter.Name.Error.nonASCII("charsét")) {
            try IETF.RFC.`2045`.Parameter.Name("charsét")
        }
    }

    @Test
    func `quoted values are unescaped and raw UTF-8 is kept`() {
        let attributes = IETF.RFC.`2045`.Parameter.attributes([Byte](utf8: "attachment; filename=\"a;\\\"café.txt\"; size=1"))

        #expect(attributes.map(\.name) == ["filename", "size"])
        #expect(attributes.map(\.value) == ["a;\"café.txt", "1"])
    }

    @Test
    func `a parameter name has a raw representation only when it is a token`() {
        #expect(IETF.RFC.`2045`.Parameter.Name(rawValue: "Charset") == .charset)
        #expect(IETF.RFC.`2045`.Parameter.Name(rawValue: "a b") == nil)
    }
}
