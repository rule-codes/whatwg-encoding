#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Testing
    import WHATWG_Encoding

    extension Allocations {
        @Test
        func `Encoding by label, and decode`() {
            let label = " Latin1\t"
            let ascii: [Byte] = Array("plain".utf8).map(Byte.init(bitPattern:))
            let latin: [Byte] = [0x63, 0x61, 0x66, 0xE9].map(Byte.init(bitPattern:))
            Self.record("WHATWG.Encoding.Encoding.init(label:)", expected: 0) {
                Benchmark.consume(WHATWG.Encoding.Encoding(label: label))
            }
            Self.record("WHATWG.Encoding.Encoding.decode(_:)", expected: 1) {
                Benchmark.consume(WHATWG.Encoding.Encoding.utf8.decode(ascii))
            }
            Self.record("WHATWG.Encoding.Encoding.decode(_:) windows-1252", expected: 1) {
                Benchmark.consume(WHATWG.Encoding.Encoding.windows1252.decode(latin))
            }
            let kanji: [Byte] = [0x93, 0xFA, 0x96, 0x7B].map(Byte.init(bitPattern:))
            Self.record("WHATWG.Encoding.Encoding.decode(_:) Shift_JIS", expected: 1) {
                Benchmark.consume(WHATWG.Encoding.Encoding.shift_jis.decode(kanji))
            }
        }
    }
#endif
