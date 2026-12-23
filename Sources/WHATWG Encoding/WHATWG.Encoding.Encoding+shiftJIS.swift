#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func shiftJIS(_ rest: ArraySlice<UInt8>) -> Step {
            let lead = rest[rest.startIndex]
            switch lead {
            case 0x80: return Step("\u{0080}", length: 1)
            case 0xA1...0xDF: return Step(Unicode.Scalar(0xFF61 + UInt32(lead - 0xA1)), length: 1)
            case 0xA0, 0xFD...0xFF: return Step(nil, length: 1)
            default: break
            }
            guard let trail = rest.dropFirst().first else { return Step(nil, length: 1) }
            guard 0x40...0x7E ~= trail || 0x80...0xFC ~= trail else { return .pair(nil, trail: trail) }
            let row = Int(lead - (lead < 0xA0 ? 0x81 : 0xC1))
            let pointer = row * 188 + Int(trail - (trail < 0x7F ? 0x40 : 0x41))
            return 8836...10715 ~= pointer
                ? Step(Unicode.Scalar(UInt32(0xE000 + pointer - 8836)), length: 2)
                : .pair(WHATWG.Encoding.Index.jis0208[pointer], trail: trail)
        }
    }
#endif
