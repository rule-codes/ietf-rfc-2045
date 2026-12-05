#if Coder
    public import IETF_RFC_5322

    extension IETF.RFC.`5322`.Header.Value {

        public init(_ contentType: IETF.RFC.`2045`.ContentType) throws(Error) {
            try self.init(contentType.rawValue)
        }

        public init(_ encoding: IETF.RFC.`2045`.ContentTransferEncoding) throws(Error) {
            try self.init(encoding.rawValue)
        }
    }

    extension IETF.RFC.`5322`.Header {

        public init(_ contentType: IETF.RFC.`2045`.ContentType) throws(Value.Error) {
            try self.init(name: .contentType, value: .init(contentType))
        }

        public init(_ encoding: IETF.RFC.`2045`.ContentTransferEncoding) throws(Value.Error) {
            try self.init(name: .contentTransferEncoding, value: .init(encoding))
        }
    }
#endif
