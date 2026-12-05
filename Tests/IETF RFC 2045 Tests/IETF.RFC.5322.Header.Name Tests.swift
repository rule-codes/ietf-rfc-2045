import IETF_RFC_2045
import IETF_RFC_5322
import Testing

enum `IETF.RFC.5322.Header.Name Tests` {}

extension `IETF.RFC.5322.Header.Name Tests` {
    @Suite
    struct `IETF.RFC.5322.Header.Name MIME Tests` {

        @Test
        func `the MIME header names spell their RFC 2045 field names`() {
            #expect(IETF.RFC.`5322`.Header.Name.contentType.rawValue == "Content-Type")
            #expect(
                IETF.RFC.`5322`.Header.Name.contentTransferEncoding.rawValue
                    == "Content-Transfer-Encoding"
            )
            #expect(IETF.RFC.`5322`.Header.Name.mimeVersion.rawValue == "MIME-Version")
            #expect(IETF.RFC.`5322`.Header.Name.contentId.rawValue == "Content-ID")
            #expect(IETF.RFC.`5322`.Header.Name.contentDescription.rawValue == "Content-Description")
        }

        @Test
        func `MIME header names compare case-insensitively`() throws {
            #expect(try IETF.RFC.`5322`.Header.Name("content-type") == .contentType)
        }
    }
}
