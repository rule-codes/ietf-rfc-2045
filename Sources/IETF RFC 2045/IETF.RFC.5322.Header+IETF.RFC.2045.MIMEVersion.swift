public import IETF_RFC_5322

extension IETF.RFC.`5322`.Header {

    public init(_ version: IETF.RFC.`2045`.MIMEVersion) throws(Value.Error) {
        try self.init(name: .mimeVersion, value: .init(version.description))
    }
}
