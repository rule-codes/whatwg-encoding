#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func eucKR(_ rest: ArraySlice<UInt8>) -> Step {
            let lead = rest[rest.startIndex]
            guard 0x81...0xFE ~= lead, let trail = rest.dropFirst().first else { return Step(nil, length: 1) }
            guard 0x41...0xFE ~= trail else { return .pair(nil, trail: trail) }
            return .pair(WHATWG.Encoding.Index.eucKR[Int(lead - 0x81) * 190 + Int(trail - 0x41)], trail: trail)
        }
    }
#endif
