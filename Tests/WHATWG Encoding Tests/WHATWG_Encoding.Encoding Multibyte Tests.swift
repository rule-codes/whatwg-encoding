#if Multibyte
    import Byte
    import NIST_FIPS_180_4
    import Testing
    import WHATWG_Encoding

    extension `WHATWG.Encoding.Encoding Tests`.Test {

        @Suite
        struct Multibyte {}

        static func scalars(_ encoding: WHATWG.Encoding.Encoding, _ octets: [UInt8]) -> [Unicode.Scalar] {
            Array(encoding.decode(bytes(octets)).unicodeScalars)
        }

        static func entry(_ encoding: WHATWG.Encoding.Encoding, _ octets: [UInt8]) -> UInt32? {
            let decoded = scalars(encoding, octets)
            return decoded.count == 1 && decoded[0] != "\u{FFFD}" ? decoded[0].value : nil
        }

        static func identifier(_ entries: [UInt32?]) -> String {
            identifier(list: "[" + entries.map { $0.map { String($0) } ?? "None" }.joined(separator: ", ") + "]")
        }

        static func identifier(list: String) -> String { NIST.FIPS.`180-4`.SHA256.digest([Byte](utf8: list)).hex }

        static func octets(_ values: Int...) -> [UInt8] {
            values.map(UInt8.init)
        }

        static func reads(_ encoding: WHATWG.Encoding.Encoding, _ octets: [UInt8], as text: String) -> Bool {
            encoding.decode(bytes(octets)).utf8.elementsEqual(text.utf8)
        }

        static func trail(_ cell: Int, high: Int) -> UInt8 {
            UInt8(cell < 0x3F ? cell + 0x40 : cell + high)
        }

        static func fourBytes(_ pointer: Int) -> [UInt8] {
            [UInt8(pointer / 12600 + 0x81), UInt8(pointer / 1260 % 10 + 0x30), UInt8(pointer / 10 % 126 + 0x81), UInt8(pointer % 10 + 0x30)]
        }
    }

    extension `WHATWG.Encoding.Encoding Tests`.Test.Multibyte {

        typealias Test = `WHATWG.Encoding.Encoding Tests`.Test

        @Test(
            arguments: [
                (.gbk, "GBK", ["chinese", "csgb2312", "csiso58gb231280", "gb2312", "gb_2312", "gb_2312-80", "gbk", "iso-ir-58", "x-gbk"]),
                (.gb18030, "gb18030", ["gb18030"]), (.big5, "Big5", ["big5", "big5-hkscs", "cn-big5", "csbig5", "x-x-big5"]),
                (.euc_jp, "EUC-JP", ["cseucpkdfmtjapanese", "euc-jp", "x-euc-jp"]), (.iso2022_jp, "ISO-2022-JP", ["csiso2022jp", "iso-2022-jp"]),
                (.shift_jis, "Shift_JIS", ["csshiftjis", "ms932", "ms_kanji", "shift-jis", "shift_jis", "sjis", "windows-31j", "x-sjis"]),
                (
                    .euc_kr, "EUC-KR",
                    ["cseuckr", "csksc56011987", "euc-kr", "iso-ir-149", "korean", "ks_c_5601-1987", "ks_c_5601-1989", "ksc5601", "ksc_5601", "windows-949"]
                ),
            ] as [(WHATWG.Encoding.Encoding, String, [String])]
        )
        func `every label of the standard names its encoding`(encoding: WHATWG.Encoding.Encoding, name: String, labels: [String]) {
            #expect(encoding.name == name)
            for label in labels + labels.map({ $0.uppercased() }) { #expect(WHATWG.Encoding.Encoding(label: label) == encoding, "\(label)") }
        }

        @Test(arguments: [.gb18030, .gbk] as [WHATWG.Encoding.Encoding])
        func `every entry of index gb18030 has the published identifier`(
            encoding: WHATWG.Encoding.Encoding
        ) {
            let entries = (0..<23940).map { pointer in
                let trail = pointer % 190
                return Test.entry(encoding, [UInt8(pointer / 190 + 0x81), Test.trail(trail, high: 0x41)])
            }
            #expect(Test.identifier(entries) == "ff1c9a923b5d24f9761b3a2de2c0f07b395f9f6f36519508944de4f0415be81c")
        }

        @Test
        func `every entry of index gb18030 ranges has the published identifier`() {
            var ranges: [String] = []
            var previous: UInt32?
            for pointer in 0...39419 {
                let scalar = pointer == 7457 ? 0x1E3F : Test.scalars(.gb18030, Test.fourBytes(pointer)).first?.value
                if scalar != previous.map({ $0 + 1 }) || previous == nil { ranges.append("[\(pointer), \(scalar.map { String($0) } ?? "None")]") }
                previous = scalar
            }
            ranges.append("[189000, \(Test.entry(.gb18030, Test.fourBytes(189_000)) ?? 0)]")
            #expect(ranges.count == 207)
            #expect(Test.identifier(list: "[" + ranges.joined(separator: ", ") + "]") == "f963aaa1653f630c523e7b04729fb4e4458f35806c45eb5c179445623138f0c0")
            #expect(Test.entry(.gb18030, Test.fourBytes(7457)) == 0xE7C7)
        }

        @Test
        func `four byte pointers past the index are the supplementary planes or null`() {
            for pointer in stride(from: 189_000, through: 1_237_575, by: 997) {
                #expect(Test.entry(.gb18030, Test.fourBytes(pointer)) == UInt32(pointer - 189_000 + 0x10000))
            }
            for pointer in [39420, 188_999, 1_237_576, 1_587_599] { #expect(Test.scalars(.gb18030, Test.fourBytes(pointer)) == ["\u{FFFD}"]) }
        }

        @Test
        func `every entry of index Big5 has the published identifier`() {
            let entries = (0..<19782).map { pointer in
                let trail = pointer % 157
                return Test.entry(.big5, [UInt8(pointer / 157 + 0x81), Test.trail(trail, high: 0x62)])
            }
            #expect(Test.identifier(entries) == "8dfc771062e7be0810919082c2c06baa2236147909e0ecc235b1cb9ad782ac82")
        }

        @Test
        func `every entry of index EUC-KR has the published identifier`() {
            let entries = (0..<23940).map { pointer in Test.entry(.euc_kr, Test.octets(pointer / 190 + 0x81, pointer % 190 + 0x41)) }
            #expect(Test.identifier(entries) == "1d97134cbf187263585bc8f593ca4196654ed4c7a673f5672eaad4f5d9fdc4ba")
        }

        @Test
        func `every entry of index jis0208 has the published identifier and all three encodings read it`() {
            let entries = (0..<11280).map { pointer -> UInt32? in
                let lead = pointer / 188
                let trail = pointer % 188
                let scalar = Test.entry(.shift_jis, [UInt8(lead < 0x1F ? lead + 0x81 : lead + 0xC1), Test.trail(trail, high: 0x41)])
                guard 8836...10715 ~= pointer else { return scalar }
                #expect(scalar == UInt32(0xE000 + pointer - 8836))
                return nil
            }
            #expect(Test.identifier(entries) == "cbaa91f3deb7d0841faf5c33041fc15a285da0e87e64ab802c4bf04b7c4da861")
            for pointer in 0..<8836 {
                let row = UInt8(pointer / 94)
                let cell = UInt8(pointer % 94)
                #expect(Test.entry(.euc_jp, [row + 0xA1, cell + 0xA1]) == entries[pointer])
                #expect(Test.entry(.iso2022_jp, [0x1B, 0x24, 0x42, row + 0x21, cell + 0x21]) == entries[pointer])
            }
        }

        @Test
        func `every entry of index jis0212 has the published identifier`() {
            let entries = (0..<8836).map { pointer in Test.entry(.euc_jp, Test.octets(0x8F, pointer / 94 + 0xA1, pointer % 94 + 0xA1)) }
            #expect(Test.identifier(entries) == "83bf90dd1c591a4355730d8c4567efc499d74da7490531019ef22a879991cfb7")
        }

        @Test
        func `text in each encoding decodes`() {
            #expect(WHATWG.Encoding.Encoding.gbk.decode(Test.bytes([0xD6, 0xD0, 0xCE, 0xC4, 0x21])) == "中文!")
            #expect(WHATWG.Encoding.Encoding.big5.decode(Test.bytes([0xA4, 0xA4, 0xA4, 0xE5, 0x21])) == "中文!")
            #expect(WHATWG.Encoding.Encoding.shift_jis.decode(Test.bytes([0x93, 0xFA, 0x96, 0x7B, 0x21])) == "日本!")
            #expect(WHATWG.Encoding.Encoding.euc_jp.decode(Test.bytes([0xC6, 0xFC, 0xCB, 0xDC, 0x21])) == "日本!")
            #expect(WHATWG.Encoding.Encoding.euc_kr.decode(Test.bytes([0xC7, 0xD1, 0xB1, 0xDB, 0x21])) == "한글!")
        }

        @Test(
            arguments: [
                ([0x73], "s"), ([0x80], "\u{20AC}"), ([0xFF], "\u{FFFD}"), ([0x81], "\u{FFFD}"), ([0x81, 0x28], "\u{FFFD}("), ([0x81, 0x40], "\u{4E02}"),
                ([0x81, 0x7E], "\u{4E8A}"), ([0x81, 0x7F], "\u{FFFD}\u{007F}"), ([0x81, 0x80], "\u{4E90}"), ([0x81, 0xFE], "\u{4FA2}"),
                ([0x81, 0xFF], "\u{FFFD}"), ([0xFE, 0x40], "\u{FA0C}"), ([0xFE, 0xFE], "\u{E4C5}"), ([0x73, 0xFE, 0xFF], "s\u{FFFD}"), ([0x81, 0x30], "\u{FFFD}"),
                ([0x81, 0x30, 0xFE], "\u{FFFD}"), ([0x81, 0x30, 0xFF], "\u{FFFD}0\u{FFFD}"), ([0x81, 0x30, 0xFE, 0x29], "\u{FFFD}0\u{FFFD})"),
                ([0xFE, 0x39, 0xFE, 0x39], "\u{FFFD}"), ([0x81, 0x35, 0xF4, 0x36], "\u{1E3E}"), ([0x81, 0x35, 0xF4, 0x37], "\u{E7C7}"),
                ([0x81, 0x35, 0xF4, 0x38], "\u{1E40}"), ([0x84, 0x31, 0xA4, 0x39], "\u{FFFF}"), ([0x84, 0x31, 0xA5, 0x30], "\u{FFFD}"),
                ([0x8F, 0x39, 0xFE, 0x39], "\u{FFFD}"), ([0x90, 0x30, 0x81, 0x30], "\u{10000}"), ([0xE3, 0x32, 0x9A, 0x35], "\u{10FFFF}"),
                ([0xE3, 0x32, 0x9A, 0x36], "\u{FFFD}"), ([0x83, 0x36, 0xC8, 0x30], "\u{E7C8}"), ([0xA1, 0xAD], "\u{2026}"), ([0xA1, 0xAB], "\u{FF5E}"),
                ([0xA3, 0xA0], "\u{3000}"), ([0xA6, 0xD9], "\u{FE10}"), ([0xA6, 0xDA], "\u{FE12}"), ([0xA6, 0xDB], "\u{FE11}"), ([0xA6, 0xDC], "\u{FE13}"),
                ([0xA6, 0xDD], "\u{FE14}"), ([0xA6, 0xDE], "\u{FE15}"), ([0xA6, 0xDF], "\u{FE16}"), ([0xA6, 0xEC], "\u{FE17}"), ([0xA6, 0xED], "\u{FE18}"),
                ([0xA6, 0xF3], "\u{FE19}"), ([0xFE, 0x59], "\u{9FB4}"), ([0xFE, 0x61], "\u{9FB5}"), ([0xFE, 0x66], "\u{9FB6}"), ([0xFE, 0x67], "\u{9FB7}"),
                ([0xFE, 0x6D], "\u{9FB8}"), ([0xFE, 0x7E], "\u{9FB9}"), ([0xFE, 0x90], "\u{9FBA}"), ([0xFE, 0xA0], "\u{9FBB}"),
                ([0x82, 0x35, 0x90, 0x37], "\u{9FB4}"), ([0x82, 0x35, 0x90, 0x38], "\u{9FB5}"), ([0x82, 0x35, 0x90, 0x39], "\u{9FB6}"),
                ([0x82, 0x35, 0x91, 0x30], "\u{9FB7}"), ([0x82, 0x35, 0x91, 0x31], "\u{9FB8}"), ([0x82, 0x35, 0x91, 0x32], "\u{9FB9}"),
                ([0x82, 0x35, 0x91, 0x33], "\u{9FBA}"), ([0x82, 0x35, 0x91, 0x34], "\u{9FBB}"), ([0x84, 0x31, 0x82, 0x36], "\u{FE10}"),
                ([0x84, 0x31, 0x82, 0x37], "\u{FE11}"), ([0x84, 0x31, 0x82, 0x38], "\u{FE12}"), ([0x84, 0x31, 0x82, 0x39], "\u{FE13}"),
                ([0x84, 0x31, 0x83, 0x30], "\u{FE14}"), ([0x84, 0x31, 0x83, 0x31], "\u{FE15}"), ([0x84, 0x31, 0x83, 0x32], "\u{FE16}"),
                ([0x84, 0x31, 0x83, 0x33], "\u{FE17}"), ([0x84, 0x31, 0x83, 0x34], "\u{FE18}"), ([0x84, 0x31, 0x83, 0x35], "\u{FE19}"),
            ] as [([UInt8], String)]
        )
        func `gb18030 and GBK read each sequence as the standard says`(octets: [UInt8], text: String) {
            #expect(Test.reads(.gb18030, octets, as: text))
            #expect(Test.reads(.gbk, octets, as: text))
        }

        @Test(
            arguments: [
                ([0xAB], "\u{FFFD}"), ([0xAB, 0xB5, 0xAB], "\u{594F}\u{FFFD}"), ([0xAB, 0xAB, 0xAB], "\u{5782}\u{FFFD}"), ([0xFF], "\u{FFFD}"),
                ([0xAB, 0xAB, 0xFF], "\u{5782}\u{FFFD}"), ([0xAB, 0x31], "\u{FFFD}1"), ([0xAB, 0xFF], "\u{FFFD}"), ([0xC8, 0xF2], "\u{FFFD}"),
                ([0x80], "\u{FFFD}"), ([0x81, 0x40], "\u{FFFD}@"), ([0x81, 0x81], "\u{FFFD}"), ([0x87, 0x87, 0x40], "\u{FFFD}@"),
                ([0x88, 0x62], "\u{00CA}\u{0304}"), ([0x88, 0x64], "\u{00CA}\u{030C}"), ([0x88, 0xA3], "\u{00EA}\u{0304}"), ([0x88, 0xA5], "\u{00EA}\u{030C}"),
            ] as [([UInt8], String)]
        )
        func `Big5 reads an invalid sequence as the standard says`(octets: [UInt8], text: String) {
            #expect(Test.reads(.big5, octets, as: text))
        }

        @Test(
            arguments: [
                ([0xB0], "\u{FFFD}"), ([0xB0, 0xB5, 0xB0], "\u{5727}\u{FFFD}"), ([0xB0, 0xB0, 0xB0], "\u{65ED}\u{FFFD}"), ([0xFF], "\u{FFFD}"),
                ([0xB0, 0xB5, 0xFF], "\u{5727}\u{FFFD}"), ([0x91], "\u{FFFD}"), ([0xB0, 0xB5, 0x91], "\u{5727}\u{FFFD}"), ([0xB0, 0x31], "\u{FFFD}1"),
                ([0xB0, 0xFF], "\u{FFFD}"), ([0xB0, 0xA0], "\u{FFFD}"), ([0xA2, 0xB9], "\u{FFFD}"), ([0x8E, 0xB1], "\u{FF71}"), ([0x8E, 0xE0], "\u{FFFD}"),
                ([0x8E, 0x41], "\u{FFFD}A"), ([0x8F, 0xA2, 0xAF], "\u{02D8}"), ([0x8F, 0xA2], "\u{FFFD}"), ([0x8F, 0xA2, 0x41], "\u{FFFD}A"),
                ([0x8F, 0xA1, 0xA1], "\u{FFFD}"), ([0x8F, 0x41], "\u{FFFD}A"), ([0x8E], "\u{FFFD}"), ([0x5C, 0x7E, 0xA1, 0xDD], "\u{005C}~\u{FF0D}"),
            ] as [([UInt8], String)]
        )
        func `EUC-JP reads an invalid sequence as the standard says`(octets: [UInt8], text: String) {
            #expect(Test.reads(.euc_jp, octets, as: text))
        }

        @Test(
            arguments: [
                ([0xFA], "\u{FFFD}"), ([0xFA, 0x6E, 0xFA], "\u{4F56}\u{FFFD}"), ([0xFA, 0xFA, 0xFA], "\u{6D04}\u{FFFD}"), ([0xFF], "\u{FFFD}"),
                ([0xA0], "\u{FFFD}"), ([0xE1], "\u{FFFD}"), ([0xFA, 0xFA, 0xFF], "\u{6D04}\u{FFFD}"), ([0xFA, 0xFD], "\u{FFFD}"), ([0xFA, 0xFE], "\u{FFFD}"),
                ([0x81, 0xB5], "\u{FFFD}"), ([0x80], "\u{0080}"), ([0x81, 0x20], "\u{FFFD} "), ([0x81, 0x7F], "\u{FFFD}\u{007F}"), ([0x85, 0x40], "\u{FFFD}@"),
                ([0xF0, 0x40], "\u{E000}"), ([0xF9, 0xFC], "\u{E757}"), ([0xA1, 0xDF], "\u{FF61}\u{FF9F}"), ([0x5C, 0x7E, 0x81, 0x7C], "\u{005C}~\u{FF0D}"),
            ] as [([UInt8], String)]
        )
        func `Shift_JIS reads an invalid sequence as the standard says`(octets: [UInt8], text: String) {
            #expect(Test.reads(.shift_jis, octets, as: text))
        }

        @Test(
            arguments: [
                ([0xB0], "\u{FFFD}"), ([0xB0, 0xB5, 0xB0], "\u{AC20}\u{FFFD}"), ([0xB0, 0xB0, 0xB0], "\u{AC19}\u{FFFD}"), ([0xFF], "\u{FFFD}"),
                ([0xB0, 0xB0, 0xFF], "\u{AC19}\u{FFFD}"), ([0xB0, 0x31], "\u{FFFD}1"), ([0xB0, 0xFF], "\u{FFFD}"), ([0x81, 0x5B], "\u{FFFD}["),
                ([0x80], "\u{FFFD}"),
            ] as [([UInt8], String)]
        )
        func `EUC-KR reads an invalid sequence as the standard says`(octets: [UInt8], text: String) {
            #expect(Test.reads(.euc_kr, octets, as: text))
        }

        @Test(
            arguments: [
                ([0x1B, 0x24], "\u{FFFD}$"), ([0x1B, 0x24, 0x50], "\u{FFFD}$P"), ([0x1B, 0x28, 0x42, 0x50], "P"),
                ([0x1B, 0x28, 0x42, 0x1B, 0x28, 0x42, 0x50], "\u{FFFD}P"), ([0x50, 0x1B, 0x28, 0x42, 0x50], "PP"), ([0x5C, 0x5D, 0x7E], "\u{005C}]~"),
                ([0x0D, 0x0E, 0x0F, 0x10], "\u{000D}\u{FFFD}\u{FFFD}\u{0010}"), ([0x1B, 0x28, 0x4A, 0x5C, 0x5D, 0x7E], "\u{00A5}]\u{203E}"),
                ([0x1B, 0x28, 0x4A, 0x0D, 0x0E, 0x0F, 0x10], "\u{000D}\u{FFFD}\u{FFFD}\u{0010}"),
                ([0x1B, 0x28, 0x4A, 0x1B, 0x1B, 0x28, 0x49, 0x50], "\u{FFFD}\u{FF90}"), ([0x1B, 0x28, 0x49, 0x50], "\u{FF90}"),
                ([0x1B, 0x28, 0x49, 0x1B, 0x24, 0x40, 0x50, 0x50], "\u{FFFD}\u{4F69}"), ([0x1B, 0x28, 0x49, 0x1B, 0x50], "\u{FFFD}\u{FF90}"),
                ([0x1B, 0x28, 0x49, 0x1B, 0x24, 0x50], "\u{FFFD}\u{FF64}\u{FF90}"), ([0x1B, 0x28, 0x49, 0x50, 0x1B, 0x28, 0x49, 0x50], "\u{FF90}\u{FF90}"),
                ([0x1B, 0x28, 0x49, 0x0D, 0x0E, 0x0F, 0x10], "\u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD}"), ([0x1B, 0x24, 0x40, 0x50, 0x50], "\u{4F69}"),
                ([0x1B, 0x24, 0x42, 0x50, 0x50], "\u{4F69}"), ([0x1B, 0x24, 0x42, 0x1B, 0x50, 0x50], "\u{FFFD}\u{4F69}"),
                ([0x1B, 0x24, 0x40, 0x1B, 0x24, 0x40], "\u{FFFD}"), ([0x1B, 0x24, 0x40, 0x1B, 0x24, 0x40, 0x50, 0x50], "\u{FFFD}\u{4F69}"),
                ([0x1B, 0x24, 0x40, 0x1B, 0x24, 0x42, 0x50, 0x50], "\u{FFFD}\u{4F69}"),
                ([0x1B, 0x24, 0x40, 0x1B, 0x24, 0x50, 0x50], "\u{FFFD}\u{3070}\u{FFFD}"),
                ([0x1B, 0x24, 0x40, 0x50, 0x1B, 0x24, 0x40, 0x50, 0x50], "\u{FFFD}\u{4F69}"), ([0x1B, 0x24, 0x40, 0x20, 0x50], "\u{FFFD}\u{FFFD}"),
                ([0x1B, 0x24, 0x40, 0x50, 0x20], "\u{FFFD}"), ([0x50, 0x1B], "P\u{FFFD}"), ([0x50, 0x1B, 0x24], "P\u{FFFD}$"),
                ([0x50, 0x1B, 0x50], "P\u{FFFD}P"), ([0x50, 0x1B, 0x28, 0x42], "P"), ([0x50, 0x1B, 0x28, 0x4A], "P"), ([0x50, 0x1B, 0x28, 0x49], "P"),
                ([0x50, 0x1B, 0x24, 0x40], "P"), ([0x50, 0x1B, 0x24, 0x42], "P"), ([0x0E, 0x24, 0x42, 0x79, 0x56, 0x1B, 0x28, 0x42], "\u{FFFD}$ByV"),
                ([0x1B, 0x28, 0x4A, 0x0F, 0x1B, 0x28, 0x42], "\u{FFFD}"), ([0x1B, 0x28, 0x49, 0x65, 0x1B, 0x28, 0x42], "\u{FFFD}"),
                ([0x1B, 0x24, 0x42, 0x7F, 0x56, 0x1B, 0x28, 0x42], "\u{FFFD}\u{FFFD}"), ([0x1B, 0x24, 0x42, 0x24, 0x74], "\u{FFFD}"),
                ([0x1B, 0x24, 0x42, 0x79, 0x7F, 0x1B, 0x28, 0x42], "\u{FFFD}"), ([0x1B, 0x65, 0x79, 0x56, 0x1B, 0x28, 0x42], "\u{FFFD}eyV"),
                ([0x1B, 0x24, 0x65, 0x79, 0x56, 0x1B, 0x28, 0x42], "\u{FFFD}$eyV"), ([0x1B, 0x24, 0x42, 0x79], "\u{FFFD}"), ([0x80], "\u{FFFD}"),
            ] as [([UInt8], String)]
        )
        func `ISO-2022-JP follows its escapes as the standard says`(octets: [UInt8], text: String) {
            #expect(Test.reads(.iso2022_jp, octets, as: text))
        }
    }
#endif
