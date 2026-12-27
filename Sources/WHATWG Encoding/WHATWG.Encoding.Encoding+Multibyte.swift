#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func multibyte(_ octets: ArraySlice<UInt8>, next: (UInt8, ArraySlice<UInt8>) -> Step) -> String {
            var text = String()
            text.reserveCapacity(octets.count)
            var rest = octets
            while let first = rest.first {
                if first < 0x80 {
                    text.unicodeScalars.append(Unicode.Scalar(first))
                    rest.removeFirst()
                    continue
                }
                let step = next(first, rest)
                text.unicodeScalars.append(step.scalar ?? "\u{FFFD}")
                if let mark = step.mark { text.unicodeScalars.append(mark) }
                rest = rest.dropFirst(Int(step.length))
            }
            return text
        }
    }
#endif
