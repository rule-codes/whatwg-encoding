#if Multibyte
    extension WHATWG.Encoding.Encoding {

        static func eucKR(_ lead: UInt8, _ rest: ArraySlice<UInt8>) -> Step {
            guard 0x81...0xFE ~= lead, let trail = rest.dropFirst().first else { return Step(nil, length: 1) }
            guard 0x41...0xFE ~= trail else { return .pair(nil, trail: trail) }
            return .pair(WHATWG.Encoding.Index.eucKR[UInt32(lead &- 0x81) * 190 + UInt32(trail &- 0x41)], trail: trail)
        }
    }
#endif
