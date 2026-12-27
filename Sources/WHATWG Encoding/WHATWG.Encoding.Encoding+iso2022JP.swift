#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func iso2022JP(_ octets: ArraySlice<UInt8>) -> String {
            var text = String()
            text.reserveCapacity(octets.count)
            var rest = octets
            var mode = Mode.ascii
            var isAfterEscape = false
            while let first = rest.first {
                if first == 0x1B, let escaped = Mode(escape: rest.dropFirst()) {
                    if isAfterEscape { text.unicodeScalars.append("\u{FFFD}") }
                    mode = escaped
                    isAfterEscape = true
                    rest = rest.dropFirst(3)
                    continue
                }
                let step = first == 0x1B ? Step(nil, length: 1) : mode.step(first, rest)
                text.unicodeScalars.append(step.scalar ?? "\u{FFFD}")
                isAfterEscape = false
                rest = rest.dropFirst(Int(step.length))
            }
            return text
        }
    }
#endif
