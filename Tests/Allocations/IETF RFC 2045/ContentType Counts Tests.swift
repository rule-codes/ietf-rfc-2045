#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_2045
    import Testing

    extension Allocations {
        @Test
        func `multipartAlternative keeps its boundary in a dictionary`() {
            Self.record("IETF.RFC.`2045`.ContentType.multipartAlternative(boundary:)", expected: 1) {
                do throws(IETF.RFC.`2045`.ContentType.Error) {
                    Benchmark.consume(try IETF.RFC.`2045`.ContentType.multipartAlternative(boundary: "a"))
                } catch {}
            }
        }

        @Test
        func `multipartMixed keeps its boundary in a dictionary`() {
            Self.record("IETF.RFC.`2045`.ContentType.multipartMixed(boundary:)", expected: 1) {
                do throws(IETF.RFC.`2045`.ContentType.Error) {
                    Benchmark.consume(try IETF.RFC.`2045`.ContentType.multipartMixed(boundary: "a"))
                } catch {}
            }
        }
    }
#endif
