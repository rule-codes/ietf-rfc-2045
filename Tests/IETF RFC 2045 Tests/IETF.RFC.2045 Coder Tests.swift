#if Coder
    import ASCII
    import ASCII_Grammar
    import Binary
    import Byte
    import Coder
    import Cursor
    import IETF_RFC_2045
    import Parser
    import IETF_RFC_5322
    import Serializer
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `IETF.RFC.2045 Tests` {}

    extension `IETF.RFC.2045 Tests` {
        @Suite struct Coder {}
    }

    extension `IETF.RFC.2045 Tests`.Coder {
        @Suite struct `Content type on the wire` {}

        @Suite struct `Content transfer encoding on the wire` {}

        @Suite struct `Charset on the wire` {}

        @Suite struct `Parameter name on the wire` {}

        @Suite struct `MIME headers` {}
    }

    extension `IETF.RFC.2045 Tests`.Coder.`Content type on the wire` {

        @Test
        func `reads a media type and stops at the first foreign byte`() throws {
            var input = [Byte](utf8: "text/plain\r\nContent-Length: 12")[...]
            #expect(try IETF.RFC.`2045`.ContentType.coder.parse(&input) == IETF.RFC.`2045`.ContentType.textPlain)
            #expect(input.first == ASCII.Code.cr.byte)
        }

        @Test
        func `reads a media type with a parameter`() throws {
            var input = [Byte](utf8: "text/html; charset=UTF-8")[...]
            let contentType = try IETF.RFC.`2045`.ContentType.coder.parse(&input)
            #expect(contentType == IETF.RFC.`2045`.ContentType.textHTMLUTF8)
            #expect(contentType.charset == IETF.RFC.`2045`.Charset.utf8)
            #expect(input.isEmpty)
        }

        @Test
        func `reads a quoted parameter value`() throws {
            var input = [Byte](utf8: #"multipart/mixed; boundary="----=_Part 1234""#)[...]
            let contentType = try IETF.RFC.`2045`.ContentType.coder.parse(&input)
            #expect(contentType.boundary == "----=_Part 1234")
            #expect(contentType.isMultipart)
        }

        @Test
        func `reads a parameter list whose names match case-insensitively`() throws {
            var input = [Byte](utf8: "multipart/mixed; BOUNDARY=abc; Charset=UTF-8")[...]
            let contentType = try IETF.RFC.`2045`.ContentType.coder.parse(&input)
            #expect(contentType.boundary == "abc")
            #expect(contentType.parameters[.charset] == "UTF-8")
        }

        @Test
        func `leaves a malformed parameter unread`() throws {
            var input = [Byte](utf8: "text/plain; charset")[...]
            let contentType = try IETF.RFC.`2045`.ContentType.coder.parse(&input)
            #expect(contentType == IETF.RFC.`2045`.ContentType.textPlain)
            #expect(String(decoding: input, as: UTF8.self) == "; charset")
        }

        @Test
        func `restores the cursor when the media type has no separator`() {
            var input = [Byte](utf8: "text plain")[...]
            #expect(throws: IETF.RFC.`2045`.ContentType.Error.missingSeparator("text")) {
                try IETF.RFC.`2045`.ContentType.coder.parse(&input)
            }
            #expect(input.count == 10)
        }

        @Test(arguments: [
            (" /plain", IETF.RFC.`2045`.ContentType.Error.emptyType("")),
            (" text/;", .emptySubtype("text")),
            ("text/*", .invalidName("*", .invalidFirst(UInt8(ascii: "*")))),
        ])
        func `restores the cursor when the media type is refused`(
            text: String,
            error: IETF.RFC.`2045`.ContentType.Error
        ) {
            var input = [Byte](utf8: text)[...]
            #expect(throws: error) { try IETF.RFC.`2045`.ContentType.coder.parse(&input) }
            #expect(input == [Byte](utf8: text)[...])
        }

        @Test(arguments: [" ", "\t x", " ; b", "; =b", "; a=", "; a=;", #"; a="b"#, #"; a="b\""#, "; a:b", ";", "é"])
        func `leaves what is no parameter unread`(rest: String) throws {
            var input = [Byte](utf8: "text/plain" + rest)[...]
            #expect(try IETF.RFC.`2045`.ContentType.coder.parse(&input) == .textPlain)
            #expect(String(decoding: input, as: UTF8.self) == rest)
        }

        @Test
        func `reads whitespace around the media type and its semicolon`() throws {
            var input = [Byte](utf8: "\t text/plain ;\tcharset=UTF-8")[...]
            #expect(try IETF.RFC.`2045`.ContentType.coder.parse(&input) == .textPlainUTF8)
            #expect(input.isEmpty)
        }

        @Test
        func `reads quoted pairs`() throws {
            var input = [Byte](utf8: #"text/plain; name="a\"b\\c";"#)[...]
            #expect(try IETF.RFC.`2045`.ContentType.coder.parse(&input).parameters == [.name: #"a"b\c"#])
            #expect(input.count == 1)
        }

        @Test
        func `serializes the canonical field value with its parameters sorted`() throws {
            let contentType = try IETF.RFC.`2045`.ContentType(
                type: "multipart",
                subtype: "mixed",
                parameters: [.charset: "UTF-8", .boundary: "abc"]
            )
            var buffer: [Byte] = []
            try IETF.RFC.`2045`.ContentType.coder.serialize(contentType, into: &buffer)
            #expect(
                String(decoding: buffer, as: UTF8.self)
                    == "multipart/mixed; boundary=abc; charset=UTF-8"
            )
        }

        @Test
        func `serializes a parameter value that is not a token as a quoted string`() throws {
            let contentType = try IETF.RFC.`2045`.ContentType.multipartMixed(boundary: "----=_Part 1234")
            #expect(contentType.description == #"multipart/mixed; boundary="----=_Part 1234""#)
        }

        @Test
        func `escapes quotes and backslashes inside a quoted parameter value`() throws {
            let contentType = try IETF.RFC.`2045`.ContentType(
                type: "text",
                subtype: "plain",
                parameters: [.name: #"a"b\c"#]
            )
            #expect(contentType.description == #"text/plain; name="a\"b\\c""#)
            #expect(try IETF.RFC.`2045`.ContentType(contentType.description) == contentType)
        }

        @Test
        func `encodes through the codable seam and reads the bytes back`() throws {
            let contentType = IETF.RFC.`2045`.ContentType.textPlainUTF8
            var bytes: [Byte] = []
            try IETF.RFC.`2045`.ContentType.coder.serialize(contentType, into: &bytes)
            var input = bytes[...]
            #expect(try IETF.RFC.`2045`.ContentType.coder.parse(&input) == contentType)
        }

        @Test
        func `a media type round trips through its text form`() throws {
            let text = "text/plain; charset=UTF-8"
            #expect(try IETF.RFC.`2045`.ContentType(text).description == text)
            #expect(IETF.RFC.`2045`.ContentType(rawValue: text)?.rawValue == text)
            #expect(IETF.RFC.`2045`.ContentType(rawValue: "text") == nil)
        }

        @Test
        func `a media type renders its header value and its serialized bytes`() {
            let contentType = IETF.RFC.`2045`.ContentType.textHTMLUTF8
            #expect(contentType.headerValue == "text/html; charset=UTF-8")
            #expect(contentType.rawValue == "text/html; charset=UTF-8")
            #expect([Byte](contentType) == [Byte](utf8: "text/html; charset=UTF-8"))
            #expect(contentType.serialized == [Byte](utf8: "text/html; charset=UTF-8"))
        }

        @Test
        func `a media type writes itself into an ASCII buffer`() {
            var buffer: [ASCII.Code] = []
            IETF.RFC.`2045`.ContentType.serialize(.imageSVG, into: &buffer)
            #expect(String(decoding: buffer.lazy.map(\.underlying), as: UTF8.self) == "image/svg+xml")
        }

        @Test(.hang)
        func `every value writes itself into a byte buffer`() throws {
            let quoted = try IETF.RFC.`2045`.ContentType(
                type: "text",
                subtype: "plain",
                parameters: [.name: #"a "b" \c"#]
            )
            func text(_ write: (inout [Byte]) -> Void) -> String {
                var buffer: [Byte] = []
                write(&buffer)
                return String(decoding: buffer.lazy.map(\.bitPattern), as: UTF8.self)
            }
            #expect(text { IETF.RFC.`2045`.ContentType.serialize(quoted, into: &$0) } == quoted.rawValue)
            #expect(text { IETF.RFC.`2045`.Charset.serialize(.utf8, into: &$0) } == "UTF-8")
            #expect(text { IETF.RFC.`2045`.Parameter.Name.serialize(.boundary, into: &$0) } == "boundary")
            #expect(text { IETF.RFC.`2045`.ContentTransferEncoding.serialize(.base64, into: &$0) } == "base64")
        }

        @Test
        func `the Content-Type field name serializes to bytes`() {
            #expect([Byte](IETF.RFC.`2045`.ContentType.self) == [Byte](utf8: "Content-Type"))
        }
    }

    extension `IETF.RFC.2045 Tests`.Coder.`Content transfer encoding on the wire` {

        @Test
        func `reads a mechanism name and stops at the first foreign byte`() throws {
            var input = [Byte](utf8: "base64\r\n")[...]
            #expect(try IETF.RFC.`2045`.ContentTransferEncoding.coder.parse(&input) == .base64)
            #expect(input.first == ASCII.Code.cr.byte)
        }

        @Test
        func `reads a mechanism name case-insensitively`() throws {
            var input = [Byte](utf8: "Quoted-Printable")[...]
            #expect(try IETF.RFC.`2045`.ContentTransferEncoding.coder.parse(&input) == .quotedPrintable)
        }

        @Test
        func `reads whitespace before a mechanism name`() throws {
            var input = [Byte](utf8: " \t8bit")[...]
            #expect(try IETF.RFC.`2045`.ContentTransferEncoding.coder.parse(&input) == .eightBit)
        }

        @Test
        func `restores the cursor on an unknown mechanism name`() {
            var input = [Byte](utf8: "uuencode")[...]
            #expect(
                throws: IETF.RFC.`2045`.ContentTransferEncoding.Error.unrecognizedEncoding("uuencode")
            ) {
                try IETF.RFC.`2045`.ContentTransferEncoding.coder.parse(&input)
            }
            #expect(input.count == 8)
        }

        @Test
        func `serializes the mechanism name`() throws {
            var buffer: [Byte] = []
            try IETF.RFC.`2045`.ContentTransferEncoding.coder.serialize(.base64, into: &buffer)
            #expect(String(decoding: buffer, as: UTF8.self) == "base64")
        }

        @Test
        func `a mechanism writes itself into an ASCII buffer`() {
            var buffer: [ASCII.Code] = []
            IETF.RFC.`2045`.ContentTransferEncoding.serialize(.quotedPrintable, into: &buffer)
            #expect(
                String(decoding: buffer.lazy.map(\.underlying), as: UTF8.self)
                    == "quoted-printable"
            )
        }

        @Test
        func `a mechanism serializes to bytes`() {
            #expect(IETF.RFC.`2045`.ContentTransferEncoding.sevenBit.serialized == [Byte](utf8: "7bit"))
            #expect([Byte](IETF.RFC.`2045`.ContentTransferEncoding.eightBit) == [Byte](utf8: "8bit"))
            #expect(
                [Byte](IETF.RFC.`2045`.ContentTransferEncoding.self)
                    == [Byte](utf8: "Content-Transfer-Encoding")
            )
        }

        @Test
        func `a mechanism round trips through the codable seam`() throws {
            var bytes: [Byte] = []
            try IETF.RFC.`2045`.ContentTransferEncoding.coder.serialize(IETF.RFC.`2045`.ContentTransferEncoding.base64, into: &bytes)
            var input = bytes[...]
            #expect(try IETF.RFC.`2045`.ContentTransferEncoding.coder.parse(&input) == .base64)
        }
    }

    extension `IETF.RFC.2045 Tests`.Coder.`Charset on the wire` {

        @Test
        func `reads a charset identifier and stops at the first foreign byte`() throws {
            var input = [Byte](utf8: "utf-8; rest")[...]
            #expect(try IETF.RFC.`2045`.Charset.coder.parse(&input) == IETF.RFC.`2045`.Charset.utf8)
            #expect(input.first == ASCII.Code.semicolon.byte)
        }

        @Test
        func `serializes a charset identifier`() throws {
            var buffer: [Byte] = []
            try IETF.RFC.`2045`.Charset.coder.serialize(.iso88591, into: &buffer)
            #expect(String(decoding: buffer, as: UTF8.self) == "ISO-8859-1")
        }

        @Test
        func `a charset serializes to bytes`() {
            #expect(IETF.RFC.`2045`.Charset.utf8.serialized == [Byte](utf8: "UTF-8"))
            #expect([Byte](IETF.RFC.`2045`.Charset.usASCII) == [Byte](utf8: "US-ASCII"))
        }

        @Test
        func `a charset round trips through the codable seam`() throws {
            var bytes: [Byte] = []
            try IETF.RFC.`2045`.Charset.coder.serialize(IETF.RFC.`2045`.Charset.windows1252, into: &bytes)
            var input = bytes[...]
            #expect(try IETF.RFC.`2045`.Charset.coder.parse(&input) == IETF.RFC.`2045`.Charset.windows1252)
        }

        @Test
        func `restores the cursor on an empty charset identifier`() {
            var input = [Byte](utf8: "; charset=UTF-8")[...]
            #expect(throws: IETF.RFC.`2045`.Charset.Error.empty) {
                try IETF.RFC.`2045`.Charset.coder.parse(&input)
            }
            #expect(input.count == 15)
        }
    }

    extension `IETF.RFC.2045 Tests`.Coder.`Parameter name on the wire` {

        @Test
        func `reads a parameter name and stops at the equals sign`() throws {
            var input = [Byte](utf8: "boundary=abc")[...]
            #expect(try IETF.RFC.`2045`.Parameter.Name.coder.parse(&input) == IETF.RFC.`2045`.Parameter.Name.boundary)
            #expect(input.first == ASCII.Code.equalsSign.byte)
        }

        @Test
        func `restores the cursor on an empty parameter name`() {
            var input = [Byte](utf8: "=abc")[...]
            #expect(throws: IETF.RFC.`2045`.Parameter.Name.Error.empty) {
                try IETF.RFC.`2045`.Parameter.Name.coder.parse(&input)
            }
            #expect(input.count == 4)
        }

        @Test
        func `serializes a parameter name`() throws {
            var buffer: [Byte] = []
            try IETF.RFC.`2045`.Parameter.Name.coder.serialize(.charset, into: &buffer)
            #expect(String(decoding: buffer, as: UTF8.self) == "charset")
        }

        @Test
        func `a parameter name serializes to bytes`() {
            #expect(IETF.RFC.`2045`.Parameter.Name.name.serialized == [Byte](utf8: "name"))
            #expect([Byte](IETF.RFC.`2045`.Parameter.Name.boundary) == [Byte](utf8: "boundary"))
        }

        @Test
        func `a parameter name round trips through the codable seam`() throws {
            var bytes: [Byte] = []
            try IETF.RFC.`2045`.Parameter.Name.coder.serialize(IETF.RFC.`2045`.Parameter.Name.charset, into: &bytes)
            var input = bytes[...]
            #expect(try IETF.RFC.`2045`.Parameter.Name.coder.parse(&input) == IETF.RFC.`2045`.Parameter.Name.charset)
        }
    }

    extension `IETF.RFC.2045 Tests`.Coder {

        @Test
        func `text up to 0x7F writes itself into an ASCII buffer`() throws {
            let contentType = try IETF.RFC.`2045`.ContentType(type: "text", subtype: "plain", parameters: [.name: "\u{7F}"])
            var buffer: [ASCII.Code] = []
            IETF.RFC.`2045`.ContentType.serialize(contentType, into: &buffer)
            #expect(String(decoding: buffer.map(\.underlying), as: UTF8.self) == "text/plain; name=\"\u{7F}\"")
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `unchecked text from 0x80 stops a write into an ASCII buffer`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer: [ASCII.Code] = []
                    IETF.RFC.`2045`.Charset.serialize(.init(__unchecked: (), rawValue: "\u{80}"), into: &buffer)
                }
                await #expect(processExitsWith: .failure) {
                    var buffer: [ASCII.Code] = []
                    IETF.RFC.`2045`.Parameter.Name.serialize(.init(__unchecked: (), rawValue: "\u{80}"), into: &buffer)
                }
                await #expect(processExitsWith: .failure) {
                    var buffer: [ASCII.Code] = []
                    IETF.RFC.`2045`.ContentType.serialize(
                        .init(__unchecked: (), mediaType: IETF.RFC.`2045`.ContentType.textPlain.mediaType, parameters: [.name: "\u{80}"]),
                        into: &buffer
                    )
                }
            }
        #endif
    }

    extension `IETF.RFC.2045 Tests`.Coder.`MIME headers` {

        @Test
        func `a content type becomes an RFC 5322 header`() throws {
            let header = try IETF.RFC.`5322`.Header(IETF.RFC.`2045`.ContentType.textPlainUTF8)
            #expect(header.name == IETF.RFC.`5322`.Header.Name.contentType)
            #expect(header.value.rawValue == "text/plain; charset=UTF-8")
        }

        @Test
        func `a transfer encoding becomes an RFC 5322 header`() throws {
            let header = try IETF.RFC.`5322`.Header(IETF.RFC.`2045`.ContentTransferEncoding.base64)
            #expect(header.name == IETF.RFC.`5322`.Header.Name.contentTransferEncoding)
            #expect(header.value.rawValue == "base64")
        }
    }
#endif
