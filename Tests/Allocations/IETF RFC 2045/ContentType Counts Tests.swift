#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_2045
    import Testing

    extension Allocations {
        @Test
        func `multipartAlternative keeps its boundary in a dictionary`() {
            Self.record("IETF.RFC.`2045`.ContentType.multipartAlternative(boundary:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2045`.ContentType.multipartAlternative(boundary: "a"))
            }
        }

        @Test
        func `multipartMixed keeps its boundary in a dictionary`() {
            Self.record("IETF.RFC.`2045`.ContentType.multipartMixed(boundary:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2045`.ContentType.multipartMixed(boundary: "a"))
            }
        }
    }
#endif
