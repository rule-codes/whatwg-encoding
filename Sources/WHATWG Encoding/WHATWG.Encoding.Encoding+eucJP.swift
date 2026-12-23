#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func eucJP(_ rest: ArraySlice<UInt8>) -> Step {
            let lead = rest[rest.startIndex]
            guard 0x8E...0x8F ~= lead || 0xA1...0xFE ~= lead, let trail = rest.dropFirst().first
            else { return Step(nil, length: 1) }
            if lead == 0x8E, 0xA1...0xDF ~= trail {
                return Step(Unicode.Scalar(0xFF61 + UInt32(trail - 0xA1)), length: 2)
            }
            guard 0xA1...0xFE ~= trail, lead != 0x8E else { return .pair(nil, trail: trail) }
            guard lead == 0x8F else {
                return .pair(WHATWG.Encoding.Index.jis0208[jisPointer(lead, trail)], trail: trail)
            }
            guard let last = rest.dropFirst(2).first else { return Step(nil, length: 2) }
            let scalar = 0xA1...0xFE ~= last ? WHATWG.Encoding.Index.jis0212[jisPointer(trail, last)] : nil
            return Step(scalar, length: last < 0x80 ? 2 : 3)
        }

        private static func jisPointer(_ lead: UInt8, _ trail: UInt8) -> Int {
            Int(lead - 0xA1) * 94 + Int(trail - 0xA1)
        }
    }
#endif
