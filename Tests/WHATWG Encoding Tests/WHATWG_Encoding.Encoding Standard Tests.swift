import Byte
import Testing
import WHATWG_Encoding

extension `WHATWG.Encoding.Encoding Tests`.Test {

    @Suite
    struct Standard {

        typealias Test = `WHATWG.Encoding.Encoding Tests`.Test

        static let differences: [String: String] = Dictionary(
            uniqueKeysWithValues: marked.map { ($0, mark) } + replaced.map { ("api-replacement-encodings.any.js \($0)", replacement) }
        )

        static let mark = "a byte order mark overrides the encoding in the standard's decode"

        static let marked = [
            "legacy-mb-schinese/gb18030/gb18030-decoder.any.js text gb18030 feff",
            "legacy-mb-schinese/gb18030/gb18030-decoder.any.js text gbk feff",
            "textdecoder-mistakes.any.js error gb18030 feff",
            "textdecoder-mistakes.any.js error gbk feff",
            "textdecoder-mistakes.any.js text gb18030 feff",
            "textdecoder-mistakes.any.js text gbk feff",
        ]

        static let replacement = "only the TextDecoder interface refuses the replacement encoding"

        static let replaced = ["csiso2022kr", "hz-gb-2312", "iso-2022-cn", "iso-2022-cn-ext", "iso-2022-kr", "replacement"]
    }
}

extension `WHATWG.Encoding.Encoding Tests`.Test.Standard {

    @Test
    func `every label of encodings_json names its encoding`() throws {
        var count = 0
        for (label, name) in try Test.labels() {
            let encoding = WHATWG.Encoding.Encoding.allCases.first { $0.name == name }
            for spelled in [label, label.uppercased(), " \t\n\u{0C}\r\(label)", "\(label) \t\n\u{0C}\r"] {
                #expect(WHATWG.Encoding.Encoding(label: spelled) == encoding, "\(spelled)")
            }
            for space in ["\u{0}", "\u{0B}", "\u{A0}", "\u{2028}", "\u{2029}"] {
                for spelled in [space + label, label + space, space + label + space] {
                    #expect(WHATWG.Encoding.Encoding(label: spelled) == nil, "\(spelled.debugDescription)")
                }
            }
            count += 1
        }
        #expect(count == 228)
    }

    @Test
    func `no label the standard does not know names an encoding`() throws {
        let rows = try Test.rows("web-platform-tests/unsupported-labels.tsv")
        var differing: Set<String> = []
        for row in rows where WHATWG.Encoding.Encoding(label: row[0]) != nil {
            differing.insert("\(row[1]) \(row[0])")
        }
        #expect(differing == Set(Self.replaced.map { "api-replacement-encodings.any.js \($0)" }))
        #expect(rows.count == 173)
    }

    @Test
    func `every pointer of every single byte index decodes as the index says`() throws {
        var count = 0
        for encoding in WHATWG.Encoding.Encoding.allCases {
            let name = encoding == .iso8859_8_i ? "iso-8859-8" : encoding.name.lowercased()
            guard ["ibm", "iso-8859", "koi8", "mac", "windows", "x-mac"].contains(where: name.hasPrefix) else { continue }
            let index = try Test.index(name)
            for pointer in 0..<128 {
                #expect(Test.decoded(encoding, [UInt8(pointer + 0x80)]) == [index[pointer] ?? 0xFFFD], "\(name) \(pointer)")
                count += 1
            }
        }
        #expect(count == 28 * 128)
    }

    @Test
    func `every row of the web platform tests decodes as expected`() throws {
        var differing: Set<String> = []
        var count = 0
        for row in try Test.rows("web-platform-tests/decode.tsv") {
            let (expectation, label, hex, text, file) = (row[0], row[1], row[2], row[3], row[4])
            guard let encoding = WHATWG.Encoding.Encoding(label: label) else { continue }
            let output = Test.decoded(encoding, Test.octets(hex: hex))
            let expected = Test.scalars(hex: text)
            let holds =
                switch expectation {
                case "text": output == expected
                case "error": output.contains(0xFFFD)
                case "not": output != expected

                default:
                    Int(expectation.dropFirst(3)).map { output.indices.contains($0) && [output[$0]] == expected } ?? false
                }
            if !holds { differing.insert("\(file) \(expectation) \(label) \(hex)") }
            count += 1
        }
        #expect(differing.subtracting(Self.differences.keys).sorted() == [])
        #if Multibyte
            #expect(differing == Set(Self.marked))
            #expect(count == 1985)
        #else
            #expect(differing == [])
            #expect(count == 1041)
        #endif
    }
}
