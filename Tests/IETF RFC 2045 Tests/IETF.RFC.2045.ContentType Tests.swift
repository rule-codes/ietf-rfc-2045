import Byte
import IETF_RFC_2045
import Testing

@Suite
struct `IETF.RFC.2045.ContentType Tests` {

    @Test
    func `a content type is built from a type and a subtype`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(type: "text", subtype: "plain")
        #expect(contentType.type.description == "text")
        #expect(contentType.subtype.description == "plain")
        #expect(contentType.parameters.isEmpty)
    }

    @Test
    func `a content type carries its parameters`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(
            type: "text",
            subtype: "plain",
            parameters: [.charset: IETF.RFC.`2045`.Charset.utf8.rawValue]
        )
        #expect(contentType.charset == IETF.RFC.`2045`.Charset.utf8)
        #expect(contentType == IETF.RFC.`2045`.ContentType.textPlainUTF8)
    }

    @Test
    func `a multipart content type carries its boundary`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType.multipartMixed(boundary: "----boundary42")
        #expect(contentType.isMultipart)
        #expect(contentType.boundary == "----boundary42")
    }

    @Test
    func `type and subtype are normalised to lower case`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(type: "TEXT", subtype: "HTML")
        #expect(contentType.type.description == "text")
        #expect(contentType.subtype.description == "html")
        #expect(contentType == IETF.RFC.`2045`.ContentType.textHTML)
    }

    @Test
    func `content types compare case-insensitively in type and subtype`() throws {
        #expect(
            try IETF.RFC.`2045`.ContentType(type: "Text", subtype: "Plain")
                == IETF.RFC.`2045`.ContentType(type: "text", subtype: "plain")
        )
    }

    @Test
    func `the text content types classify as text`() {
        #expect(IETF.RFC.`2045`.ContentType.textPlain.isText)
        #expect(IETF.RFC.`2045`.ContentType.textHTML.isText)
        #expect(!IETF.RFC.`2045`.ContentType.applicationJSON.isText)
    }

    @Test
    func `the standard content types spell their registered media types`() {
        #expect(IETF.RFC.`2045`.ContentType.textPlain.subtype.description == "plain")
        #expect(IETF.RFC.`2045`.ContentType.textHTML.subtype.description == "html")
        #expect(IETF.RFC.`2045`.ContentType.applicationJSON.type.description == "application")
        #expect(IETF.RFC.`2045`.ContentType.applicationJSON.subtype.description == "json")
        #expect(IETF.RFC.`2045`.ContentType.applicationOctetStream.subtype.description == "octet-stream")
        #expect(IETF.RFC.`2045`.ContentType.imageSVG.subtype.description == "svg+xml")
        #expect(
            IETF.RFC.`2045`.ContentType.applicationXWWWFormURLEncoded.subtype.description
                == "x-www-form-urlencoded"
        )
    }

    @Test
    func `a named attachment content type carries the name parameter`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType.applicationPDF(name: "invoice.pdf")
        #expect(contentType.parameters[.name] == "invoice.pdf")
    }

    @Test
    func `an empty type is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.emptyType("")) {
            try IETF.RFC.`2045`.ContentType(type: "", subtype: "plain")
        }
    }

    @Test
    func `an empty subtype is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.emptySubtype("")) {
            try IETF.RFC.`2045`.ContentType(type: "text", subtype: "")
        }
    }

    @Test
    func `a subtype containing a separator is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.self) {
            try IETF.RFC.`2045`.ContentType(type: "text", subtype: "plain/other")
        }
    }

    @Test
    func `a type outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII("téxt")) {
            try IETF.RFC.`2045`.ContentType(type: "téxt", subtype: "plain")
        }
    }

    @Test
    func `a content type reads from its text form`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType("text/html; charset=UTF-8")
        #expect(contentType.type.description == "text")
        #expect(contentType.subtype.description == "html")
        #expect(contentType.charset == IETF.RFC.`2045`.Charset.utf8)
        #expect(contentType == IETF.RFC.`2045`.ContentType.textHTMLUTF8)
    }

    @Test
    func `a content type reads from ASCII bytes`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(ascii: [Byte](utf8: "image/png"))
        #expect(contentType == IETF.RFC.`2045`.ContentType.imagePNG)
    }

    @Test
    func `the text form is case-insensitive in type and subtype and ignores surrounding whitespace`() throws {
        #expect(try IETF.RFC.`2045`.ContentType("TEXT/PLAIN").type.description == "text")
        #expect(try IETF.RFC.`2045`.ContentType("  text / plain  ").subtype.description == "plain")
    }

    @Test
    func `the text form reads a quoted parameter value and unescapes its quoted pairs`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(#"multipart/mixed; boundary="----=_Part "1234"""#)
        #expect(contentType.isMultipart)
        #expect(contentType.boundary == #"----=_Part "1234""#)
    }

    @Test
    func `the text form keeps a semicolon inside a quoted parameter value`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(#"text/plain; name="a;b"; charset=UTF-8"#)
        #expect(contentType.parameters[.name] == "a;b")
        #expect(contentType.charset == IETF.RFC.`2045`.Charset.utf8)
    }

    @Test
    func `parameter names in the text form match case-insensitively`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType("multipart/mixed; BOUNDARY=abc; Charset=UTF-8")
        #expect(contentType.boundary == "abc")
        #expect(contentType.parameters[.charset] == "UTF-8")
    }

    @Test
    func `a trailing semicolon in the text form is tolerated`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType("text/plain; charset=UTF-8;")
        #expect(contentType.charset == IETF.RFC.`2045`.Charset.utf8)
    }

    @Test
    func `an empty text form is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.empty) {
            try IETF.RFC.`2045`.ContentType("")
        }
    }

    @Test
    func `a text form without a solidus is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.missingSeparator("text")) {
            try IETF.RFC.`2045`.ContentType("text")
        }
    }

    @Test
    func `a text form with an empty subtype is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.emptySubtype("text/")) {
            try IETF.RFC.`2045`.ContentType("text/")
        }
    }

    @Test
    func `a text form with a parameter that has no value is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.self) {
            try IETF.RFC.`2045`.ContentType("text/plain; charset")
        }
    }

    @Test
    func `a text form with a parameter name containing a tspecial is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.self) {
            try IETF.RFC.`2045`.ContentType("text/plain; char@set=UTF-8")
        }
    }

    @Test
    func `a text form outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII("téxt/plain")) {
            try IETF.RFC.`2045`.ContentType("téxt/plain")
        }
    }

    @Test
    func `a parameter value with an octet of 0x80 or more is refused`() {
        let value = "r\u{80}sum\u{FF}.pdf"
        #expect(value.utf8.contains(0x80))
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(value)) {
            try IETF.RFC.`2045`.ContentType(
                type: "application",
                subtype: "pdf",
                parameters: [.name: value]
            )
        }
    }

    @Test
    func `a named attachment with an octet of 0x80 or more is refused`() {
        let name = "r\u{80}sum\u{FF}.pdf"
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(name)) {
            try IETF.RFC.`2045`.ContentType.applicationPDF(name: name)
        }
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(name)) {
            try IETF.RFC.`2045`.ContentType.applicationOctetStream(name: name)
        }
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(name)) {
            try IETF.RFC.`2045`.ContentType.imageJPEG(name: name)
        }
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(name)) {
            try IETF.RFC.`2045`.ContentType.imagePNG(name: name)
        }
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(name)) {
            try IETF.RFC.`2045`.ContentType.imageGIF(name: name)
        }
    }

    @Test
    func `a boundary with an octet of 0x80 or more is refused`() {
        let boundary = "\u{FF}\u{80}"
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(boundary)) {
            try IETF.RFC.`2045`.ContentType.multipartMixed(boundary: boundary)
        }
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.nonASCII(boundary)) {
            try IETF.RFC.`2045`.ContentType.multipartAlternative(boundary: boundary)
        }
    }

    @Test
    func `the text form with an octet of 0x80 or 0xFF is refused`() {
        for octet: UInt8 in [0x80, 0xFF] {
            var bytes = [Byte](utf8: "text/plain; name=a")
            bytes.append(Byte(bitPattern: octet))
            #expect(throws: IETF.RFC.`2045`.ContentType.Error.self) {
                try IETF.RFC.`2045`.ContentType(ascii: bytes)
            }
        }
    }

    @Test func `A media type with parameters becomes a content type that holds its essence and its parameters`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(try IETF.RFC.`6838`.MediaType("text/plain; charset=utf-8"))
        #expect(contentType.mediaType == IETF.RFC.`2045`.ContentType.textPlain.mediaType)
        #expect(contentType.parameters[.charset] == "utf-8")
    }

    @Test func `A type that is no RFC 6838 name is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.invalidName("-x", .invalidFirst(UInt8(ascii: "-")))) {
            try IETF.RFC.`2045`.ContentType(type: "-x", subtype: "plain")
        }
    }

    @Test
    func `a recovered content type keeps its type and the parameters that are sound`() throws {
        let type = try IETF.RFC.`2045`.ContentType(
            recovering: [Byte](utf8: "application/pdf; name=\"café.pdf\"; foo*=bar; a b=c; charset=utf-8")
        )

        #expect(type.subtype.description == "pdf")
        #expect(type.parameters[.charset] == "utf-8")
        #expect(type.parameters[.name] == nil)
    }

    @Test(arguments: [String?.none, "file"])
    func `an attachment content type carries a name only when one is given`(name: String?) throws {
        let contentTypes = [
            try IETF.RFC.`2045`.ContentType.applicationOctetStream(name: name),
            try IETF.RFC.`2045`.ContentType.applicationPDF(name: name),
            try IETF.RFC.`2045`.ContentType.imageJPEG(name: name),
            try IETF.RFC.`2045`.ContentType.imagePNG(name: name),
            try IETF.RFC.`2045`.ContentType.imageGIF(name: name),
        ]
        #expect(contentTypes.allSatisfy { $0.parameters[.name] == name })
    }

    @Test
    func `a multipart alternative content type carries its boundary`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType.multipartAlternative(boundary: "b1")
        #expect(contentType == (try IETF.RFC.`2045`.ContentType("multipart/alternative; boundary=b1")))
    }

    @Test
    func `a content type without a charset, or with one that is no token, has none`() throws {
        #expect(IETF.RFC.`2045`.ContentType.textPlain.charset == nil)
        #expect(try IETF.RFC.`2045`.ContentType(#"text/plain; charset="utf 8""#).charset == nil)
    }

    @Test
    func `a text form with an empty type is refused`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.emptyType(" /plain")) {
            try IETF.RFC.`2045`.ContentType(" /plain")
        }
    }

    @Test
    func `a solidus in a parameter does not separate the type`() {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.missingSeparator("text; a=b/c")) {
            try IETF.RFC.`2045`.ContentType("text; a=b/c")
        }
    }

    @Test(arguments: [
        ("text/plain; a", "Parameter is missing its '=' sign"),
        ("text/plain; =b", "Parameter name cannot be empty"),
        ("text/plain; a= ", "Parameter value is empty"),
        ("text/plain; a=b c", "Parameter value must be a token or a quoted-string"),
        ("text/plain; a=\"", "Parameter value must be a token or a quoted-string"),
    ])
    func `a malformed parameter is refused with its reason`(text: String, reason: String) {
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.invalidParameter(text, reason: reason)) {
            try IETF.RFC.`2045`.ContentType(text)
        }
    }

    @Test
    func `the text form reads quoted pairs, empty segments and whitespace around the equals sign`() throws {
        let contentType = try IETF.RFC.`2045`.ContentType(#"text/plain;; name = "a\"b;\\" ; x="";"#)
        #expect(contentType.parameters == [.name: #"a"b;\"#, try .init("x"): ""])
    }

    @Test
    func `a media type parameter that is no token, or is given twice, is refused`() throws {
        let foreign = IETF.RFC.`6838`.MediaType(
            type: .text,
            subtype: try .init("plain"),
            parameters: [.init(name: .init(__unchecked: (), rawValue: "a b"), value: "c")]
        )
        #expect(throws: IETF.RFC.`2045`.ContentType.Error.self) { try IETF.RFC.`2045`.ContentType(foreign) }
        let twice = try IETF.RFC.`6838`.MediaType("text/plain; charset=utf-8")
        #expect(
            throws: IETF.RFC.`2045`.ContentType.Error.invalidParameter("charset", reason: "parameter name is repeated")
        ) {
            try IETF.RFC.`2045`.ContentType(twice, parameters: [.charset: "us-ascii"])
        }
    }
}
