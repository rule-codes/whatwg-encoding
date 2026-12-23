#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func big5(_ rest: ArraySlice<UInt8>) -> Step {
            let lead = rest[rest.startIndex]
            guard 0x81...0xFE ~= lead, let trail = rest.dropFirst().first else { return Step(nil, length: 1) }
            guard 0x40...0x7E ~= trail || 0xA1...0xFE ~= trail else { return .pair(nil, trail: trail) }
            let pointer = Int(lead - 0x81) * 157 + Int(trail - (trail < 0x7F ? 0x40 : 0x62))
            return switch pointer {
            case 1133: Step("\u{00CA}", mark: "\u{0304}", length: 2)
            case 1135: Step("\u{00CA}", mark: "\u{030C}", length: 2)
            case 1164: Step("\u{00EA}", mark: "\u{0304}", length: 2)
            case 1166: Step("\u{00EA}", mark: "\u{030C}", length: 2)
            default: .pair(WHATWG.Encoding.Index.big5[pointer], trail: trail)
            }
        }
    }
#endif
