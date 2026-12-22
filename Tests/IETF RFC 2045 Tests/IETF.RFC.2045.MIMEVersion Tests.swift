import IETF_RFC_2045
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.2045.MIMEVersion Tests` {

    @Test
    func `the current version is 1.0`() {
        #expect(IETF.RFC.`2045`.MIMEVersion.current.major == 1)
        #expect(IETF.RFC.`2045`.MIMEVersion.current.minor == 0)
        #expect(IETF.RFC.`2045`.MIMEVersion.current.description == "1.0")
    }

    @Test
    func `a version reads from its field body, whitespace and comment allowed`() throws {
        let version = try IETF.RFC.`2045`.MIMEVersion("  1.0 (produced by MetaSend Vx.x)  ")
        #expect(version == .current)
        #expect(version.comment == "produced by MetaSend Vx.x")
        #expect(version.description == "1.0 (produced by MetaSend Vx.x)")
    }

    @Test
    func `a comment keeps its quoted pairs and nested parentheses`() throws {
        let version = try IETF.RFC.`2045`.MIMEVersion(#"1.0 (Mac OS X Mail 16.0 \(3826.700.71\))"#)
        #expect(version.comment == #"Mac OS X Mail 16.0 \(3826.700.71\)"#)
        #expect(try IETF.RFC.`2045`.MIMEVersion("1.0 (a (b) c)").comment == "a (b) c")
    }

    @Test
    func `versions compare by their numbers, not their comments`() throws {
        #expect(try IETF.RFC.`2045`.MIMEVersion(major: 1, minor: 0, comment: "x") == .current)
        #expect(try IETF.RFC.`2045`.MIMEVersion("2.1") != .current)
    }

    @Test
    func `a malformed field body is refused`() {
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.empty) { try IETF.RFC.`2045`.MIMEVersion("  ") }
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.invalidFormat("1")) { try IETF.RFC.`2045`.MIMEVersion("1") }
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.invalidFormat("1.0 x")) {
            try IETF.RFC.`2045`.MIMEVersion("1.0 x")
        }
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.nonASCII("1.\u{00E9}0")) {
            try IETF.RFC.`2045`.MIMEVersion("1.\u{00E9}0")
        }
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.self) { try IETF.RFC.`2045`.MIMEVersion("1.0 (open") }
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.self) { try IETF.RFC.`2045`.MIMEVersion("1.0 (a) (b)") }
    }

    @Test
    func `a comment that could inject a header line is refused`() {
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.self) {
            try IETF.RFC.`2045`.MIMEVersion(major: 1, minor: 0, comment: "x)\r\nBcc: attacker@evil.com\r\n(")
        }
        #expect(throws: IETF.RFC.`2045`.MIMEVersion.Error.self) {
            try IETF.RFC.`2045`.MIMEVersion(major: 1, minor: 0, comment: "unbalanced)")
        }
    }

    @Test
    func `a version makes the MIME-Version header field`() throws {
        let header = try IETF.RFC.`5322`.Header(IETF.RFC.`2045`.MIMEVersion.current)
        #expect(header.name == .mimeVersion)
        #expect(header.value.rawValue == "1.0")
    }

    @Test
    func `versions that differ only in comment are one member of a set`() throws {
        let commented = try IETF.RFC.`2045`.MIMEVersion("1.0 (produced by MetaSend)")
        #expect(Set([commented, .current]).count == 1)
    }

    @Test
    func `a comment may hold a tab`() throws {
        #expect(try IETF.RFC.`2045`.MIMEVersion("1.0 (a\tb)").comment == "a\tb")
    }
}
