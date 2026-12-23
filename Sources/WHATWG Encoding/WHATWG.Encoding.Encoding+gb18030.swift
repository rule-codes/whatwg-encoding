#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func gb18030(_ rest: ArraySlice<UInt8>) -> Step {
            let lead = rest[rest.startIndex]
            if lead == 0x80 { return Step("\u{20AC}", length: 1) }
            guard lead != 0xFF, let trail = rest.dropFirst().first else { return Step(nil, length: 1) }
            switch trail {
            case 0x30...0x39: return fourBytes(rest)

            case 0x40...0x7E, 0x80...0xFE:
                let pointer = Int(lead - 0x81) * 190 + Int(trail - (trail < 0x7F ? 0x40 : 0x41))
                return .pair(WHATWG.Encoding.Index.gb18030[pointer], trail: trail)

            default: return .pair(nil, trail: trail)
            }
        }

        private static func fourBytes(_ rest: ArraySlice<UInt8>) -> Step {
            let start = rest.startIndex
            guard rest.count > 2 else { return Step(nil, length: 2) }
            guard 0x81...0xFE ~= rest[start + 2] else { return Step(nil, length: 1) }
            guard rest.count > 3 else { return Step(nil, length: 3) }
            guard 0x30...0x39 ~= rest[start + 3] else { return Step(nil, length: 1) }
            let high = UInt32(rest[start] - 0x81) * 10 + UInt32(rest[start + 1] - 0x30)
            let low = UInt32(rest[start + 2] - 0x81) * 10 + UInt32(rest[start + 3] - 0x30)
            return Step(WHATWG.Encoding.Index.gb18030Ranges[high * 1260 + low], length: 4)
        }
    }
#endif
