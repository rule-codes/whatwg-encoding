#if Multibyte
    import Byte
    import Testing
    import WHATWG_Encoding

    extension `WHATWG.Encoding.Encoding Tests`.Test.Standard {

        static func pair(_ entry: UInt32?, trail: UInt8) -> [UInt32] {
            entry.map { [$0] } ?? (trail < 0x80 ? [0xFFFD, UInt32(trail)] : [0xFFFD])
        }

        static func trail(_ cell: Int, high: Int) -> UInt8 {
            UInt8(cell < 0x3F ? cell + 0x40 : cell + high)
        }

        @Test(arguments: [.gb18030, .gbk] as [WHATWG.Encoding.Encoding])
        func `every pointer of index gb18030 decodes as the index says`(encoding: WHATWG.Encoding.Encoding) throws {
            let index = try Test.index("gb18030")
            for pointer in 0..<23940 {
                let trail = Self.trail(pointer % 190, high: 0x41)
                #expect(Test.decoded(encoding, [UInt8(pointer / 190 + 0x81), trail]) == Self.pair(index[pointer], trail: trail), "\(pointer)")
            }
        }

        @Test
        func `every pointer of index Big5 decodes as the index says`() throws {
            let index = try Test.index("big5")
            let marked: [Int: [UInt32]] = [1133: [0xCA, 0x304], 1135: [0xCA, 0x30C], 1164: [0xEA, 0x304], 1166: [0xEA, 0x30C]]
            for pointer in 0..<19782 {
                let trail = Self.trail(pointer % 157, high: 0x62)
                let expected = marked[pointer] ?? Self.pair(index[pointer], trail: trail)
                #expect(Test.decoded(.big5, [UInt8(pointer / 157 + 0x81), trail]) == expected, "\(pointer)")
            }
        }

        @Test
        func `every pointer of index EUC-KR decodes as the index says`() throws {
            let index = try Test.index("euc-kr")
            for pointer in 0..<23940 {
                let trail = UInt8(pointer % 190 + 0x41)
                #expect(Test.decoded(.euc_kr, [UInt8(pointer / 190 + 0x81), trail]) == Self.pair(index[pointer], trail: trail), "\(pointer)")
            }
        }

        @Test
        func `every pointer of index jis0208 decodes in all three encodings`() throws {
            let index = try Test.index("jis0208")
            for pointer in 0..<11280 {
                let lead = pointer / 188
                let trail = Self.trail(pointer % 188, high: 0x41)
                let user = 8836...10715 ~= pointer ? UInt32(0xE000 + pointer - 8836) : nil
                let octets = [UInt8(lead < 0x1F ? lead + 0x81 : lead + 0xC1), trail]
                #expect(Test.decoded(.shift_jis, octets) == Self.pair(user ?? index[pointer], trail: trail), "\(pointer)")
            }
            for pointer in 0..<8836 {
                let row = UInt8(pointer / 94)
                let cell = UInt8(pointer % 94)
                let expected = [index[pointer] ?? 0xFFFD]
                #expect(Test.decoded(.euc_jp, [row + 0xA1, cell + 0xA1]) == expected, "\(pointer)")
                #expect(Test.decoded(.iso2022_jp, [0x1B, 0x24, 0x42, row + 0x21, cell + 0x21]) == expected, "\(pointer)")
            }
        }

        @Test
        func `every pointer of index jis0212 decodes as the index says`() throws {
            let index = try Test.index("jis0212")
            for pointer in 0..<8836 {
                let octets = [0x8F, UInt8(pointer / 94 + 0xA1), UInt8(pointer % 94 + 0xA1)]
                #expect(Test.decoded(.euc_jp, octets) == [index[pointer] ?? 0xFFFD], "\(pointer)")
            }
        }

        @Test
        func `every four byte sequence decodes as index gb18030 ranges says`() throws {
            let ranges = try Test.index("gb18030-ranges").sorted { $0.key < $1.key }
            var next = 0
            var wrong: [Int] = []
            for pointer in 0..<1_587_600 {
                while next < ranges.count, ranges[next].key <= pointer { next += 1 }
                let range = ranges[next - 1]
                let expected: UInt32 =
                    if pointer == 7457 { 0xE7C7 } else if (39420..<189_000).contains(pointer) || pointer > 1_237_575 { 0xFFFD } else { range.value + UInt32(pointer - range.key) }
                let octets = [
                    UInt8(pointer / 12600 + 0x81), UInt8(pointer / 1260 % 10 + 0x30), UInt8(pointer / 10 % 126 + 0x81),
                    UInt8(pointer % 10 + 0x30),
                ]
                if Test.decoded(.gb18030, octets) != [expected] { wrong.append(pointer) }
            }
            #expect(wrong.count == 0, "\(wrong.prefix(20))")
        }
    }
#endif
