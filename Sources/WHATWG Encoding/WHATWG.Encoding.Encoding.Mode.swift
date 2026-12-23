#if Multibyte
    extension WHATWG.Encoding.Encoding {

        enum Mode {

            case ascii

            case roman

            case katakana

            case jis0208
        }
    }

    extension WHATWG.Encoding.Encoding.Mode {

        init?(escape: ArraySlice<UInt8>) {
            switch (escape.first, escape.dropFirst().first) {
            case (0x28, 0x42): self = .ascii
            case (0x28, 0x4A): self = .roman
            case (0x28, 0x49): self = .katakana
            case (0x24, 0x40), (0x24, 0x42): self = .jis0208
            default: return nil
            }
        }

        func step(_ rest: ArraySlice<UInt8>) -> WHATWG.Encoding.Encoding.Step {
            let lead = rest[rest.startIndex]
            switch self {
            case .ascii, .roman:
                guard lead < 0x80, lead != 0x0E, lead != 0x0F else { return .init(nil, length: 1) }
                return switch (self, lead) {
                case (.roman, 0x5C): .init("\u{00A5}", length: 1)
                case (.roman, 0x7E): .init("\u{203E}", length: 1)
                default: .init(Unicode.Scalar(lead), length: 1)
                }

            case .katakana:
                guard 0x21...0x5F ~= lead else { return .init(nil, length: 1) }
                return .init(Unicode.Scalar(0xFF61 + UInt32(lead - 0x21)), length: 1)

            case .jis0208:
                guard 0x21...0x7E ~= lead, let trail = rest.dropFirst().first, trail != 0x1B
                else { return .init(nil, length: 1) }
                guard 0x21...0x7E ~= trail else { return .init(nil, length: 2) }
                return .init(
                    WHATWG.Encoding.Index.jis0208[Int(lead - 0x21) * 94 + Int(trail - 0x21)],
                    length: 2
                )
            }
        }
    }
#endif
