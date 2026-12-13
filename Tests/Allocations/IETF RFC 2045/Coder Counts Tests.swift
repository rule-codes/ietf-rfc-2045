#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        static let contentType = IETF.RFC.`2045`.ContentType.textPlain
        static let encoding = IETF.RFC.`2045`.ContentTransferEncoding.base64
        static let charsetBytes: [Byte] = "utf-8".utf8.map(Byte.init(bitPattern:))
        static let encodingBytes: [Byte] = "base64".utf8.map(Byte.init(bitPattern:))
        static let typeBytes: [Byte] = "text/plain".utf8.map(Byte.init(bitPattern:))

        @Test
        func `[Byte].init(_:) builds the byte array it returns`() {
            Self.record("[Byte].init(_:)", expected: 1) {
                Benchmark.consume([Byte](Self.contentType))
            }
        }

        @Test
        func `ContentTransferEncoding.serialize(_:into:) grows an empty buffer once`() {
            Self.record("IETF.RFC.`2045`.ContentTransferEncoding.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2045`.ContentTransferEncoding.serialize(Self.encoding, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Charset.serialize(_:into:) grows an empty buffer once`() {
            Self.record("IETF.RFC.`2045`.Charset.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2045`.Charset.serialize(.utf8, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Parameter.Name.serialize(_:into:) grows an empty buffer once`() {
            Self.record("IETF.RFC.`2045`.Parameter.Name.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2045`.Parameter.Name.serialize(.charset, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Charset.init(ascii:) of a valid name`() {
            Self.record("IETF.RFC.`2045`.Charset.init(ascii:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2045`.Charset(ascii: Self.charsetBytes)) } catch {}
            }
        }

        @Test
        func `ContentTransferEncoding.init(ascii:) of a valid name`() {
            Self.record("IETF.RFC.`2045`.ContentTransferEncoding.init(ascii:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2045`.ContentTransferEncoding(ascii: Self.encodingBytes)) } catch {}
            }
        }

        @Test
        func `Parameter.Name.init(ascii:) of a valid name`() {
            Self.record("IETF.RFC.`2045`.Parameter.Name.init(ascii:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2045`.Parameter.Name(ascii: Self.charsetBytes)) } catch {}
            }
        }

        @Test
        func `ContentType.init(ascii:) parses over the code array it builds`() {
            Self.record("IETF.RFC.`2045`.ContentType.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`2045`.ContentType(ascii: Self.typeBytes)) } catch {}
            }
        }

        @Test
        func `ContentType.init(rawValue:) parses over the code array it builds`() {
            Self.record("IETF.RFC.`2045`.ContentType.init(rawValue:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2045`.ContentType(rawValue: "text/plain"))
            }
        }

        @Test
        func `Header.Value.init(_:) builds an RFC 5322 header value`() {
            Self.record("IETF.RFC.`5322`.Header.Value.init(_:)", expected: 80) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header.Value(Self.contentType)) } catch {}
            }
        }

        @Test
        func `Header.init(_:) builds an RFC 5322 header`() {
            Self.record("IETF.RFC.`5322`.Header.init(_:)", expected: 80) {
                do { Benchmark.consume(try IETF.RFC.`5322`.Header(Self.contentType)) } catch {}
            }
        }
    }
#endif
