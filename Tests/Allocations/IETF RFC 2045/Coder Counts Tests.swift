#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_2045
    import Testing

    extension Allocations {
        static let contentType = IETF.RFC.`2045`.ContentType.textPlain
        static let charset = IETF.RFC.`2045`.Charset.utf8
        static let parameterName = IETF.RFC.`2045`.Parameter.Name.charset
        static let encoding = IETF.RFC.`2045`.ContentTransferEncoding.base64
        static let charsetBytes: [Byte] = "utf-8".utf8.map(Byte.init(bitPattern:))
        static let encodingBytes: [Byte] = "base64".utf8.map(Byte.init(bitPattern:))
        static let encodedBytes: [Byte] = "TWFu".utf8.map(Byte.init(bitPattern:))
        static let typeBytes: [Byte] = "text/plain".utf8.map(Byte.init(bitPattern:))

        @Test
        func `[Byte].init(_:) builds the array it returns from a Charset`() {
            Self.record(
                "[Byte].init(_: IETF.RFC.`2045`.Charset)",
                expected: 1
            ) {
                Benchmark.consume([Byte](Self.charset))
            }
        }

        @Test
        func `[Byte].init(_:) builds the array it returns from a ContentTransferEncoding`() {
            Self.record(
                "[Byte].init(_: IETF.RFC.`2045`.ContentTransferEncoding)",
                expected: 1
            ) {
                Benchmark.consume([Byte](Self.encoding))
            }
        }

        @Test
        func `[Byte].init(_:) builds the array it returns from a ContentType`() {
            Self.record(
                "[Byte].init(_: IETF.RFC.`2045`.ContentType)",
                expected: 1
            ) {
                Benchmark.consume([Byte](Self.contentType))
            }
        }

        @Test
        func `[Byte].init(_:) builds the array it returns from a Parameter.Name`() {
            Self.record(
                "[Byte].init(_: IETF.RFC.`2045`.Parameter.Name)",
                expected: 1
            ) {
                Benchmark.consume([Byte](Self.parameterName))
            }
        }

        @Test
        func `[Byte].init(_:) builds the array it returns from the field name of ContentTransferEncoding`() {
            Self.record(
                "[Byte].init(_: IETF.RFC.`2045`.ContentTransferEncoding.Type)",
                expected: 1
            ) {
                Benchmark.consume([Byte](IETF.RFC.`2045`.ContentTransferEncoding.self))
            }
        }

        @Test
        func `[Byte].init(_:) builds the array it returns from the field name of ContentType`() {
            Self.record(
                "[Byte].init(_: IETF.RFC.`2045`.ContentType.Type)",
                expected: 1
            ) {
                Benchmark.consume([Byte](IETF.RFC.`2045`.ContentType.self))
            }
        }

        @Test
        func `Charset.serialize(_:into:) grows an empty buffer of ASCII.Code once`() {
            Self.record(
                "IETF.RFC.`2045`.Charset.serialize(_: IETF.RFC.`2045`.Charset, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`2045`.Charset.serialize(Self.charset, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Charset.serialize(_:into:) grows an empty buffer of Byte once`() {
            Self.record(
                "IETF.RFC.`2045`.Charset.serialize(_: IETF.RFC.`2045`.Charset, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [Byte] = []
                IETF.RFC.`2045`.Charset.serialize(Self.charset, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ContentTransferEncoding.serialize(_:into:) grows an empty buffer of ASCII.Code once`() {
            Self.record(
                "IETF.RFC.`2045`.ContentTransferEncoding.serialize(_: IETF.RFC.`2045`.ContentTransferEncoding, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`2045`.ContentTransferEncoding.serialize(Self.encoding, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ContentTransferEncoding.serialize(_:into:) grows an empty buffer of Byte once`() {
            Self.record(
                "IETF.RFC.`2045`.ContentTransferEncoding.serialize(_: IETF.RFC.`2045`.ContentTransferEncoding, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [Byte] = []
                IETF.RFC.`2045`.ContentTransferEncoding.serialize(Self.encoding, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Parameter.Name.serialize(_:into:) grows an empty buffer of ASCII.Code once`() {
            Self.record(
                "IETF.RFC.`2045`.Parameter.Name.serialize(_: IETF.RFC.`2045`.Parameter.Name, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`2045`.Parameter.Name.serialize(Self.parameterName, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Parameter.Name.serialize(_:into:) grows an empty buffer of Byte once`() {
            Self.record(
                "IETF.RFC.`2045`.Parameter.Name.serialize(_: IETF.RFC.`2045`.Parameter.Name, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [Byte] = []
                IETF.RFC.`2045`.Parameter.Name.serialize(Self.parameterName, into: &buffer)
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
        func `Base64.encode(_:) fills the one array it returns`() {
            Self.record("IETF.RFC.`2045`.Base64.encode(_:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2045`.Base64.encode(Self.typeBytes))
            }
        }

        @Test
        func `Base64.decode(_:) reads over the code array it builds`() {
            // CEILING: the codes are one array and the result is the other.
            Self.record("IETF.RFC.`2045`.Base64.decode(_:)", expected: 2) {
                Benchmark.consume(IETF.RFC.`2045`.Base64.decode(Self.encodedBytes))
            }
        }
    }
#endif
