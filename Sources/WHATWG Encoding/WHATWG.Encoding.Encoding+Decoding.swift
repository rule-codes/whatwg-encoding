public import Byte

extension WHATWG.Encoding.Encoding {

    @inlinable
    public func decode(_ bytes: some Swift.Collection<Byte>) -> String {
        decode(octets: bytes.map { $0.bitPattern })
    }

    @usableFromInline
    func decode(octets: [UInt8]) -> String {
        let first = octets.first
        let second = octets.count > 1 ? octets[1] : nil
        if first == 0xEF, second == 0xBB, octets.count > 2, octets[2] == 0xBF {
            return WHATWG.Encoding.Encoding.utf8.decode(withoutMark: octets.dropFirst(3))
        }
        if first == 0xFE, second == 0xFF {
            return WHATWG.Encoding.Encoding.utf16be.decode(withoutMark: octets.dropFirst(2))
        }
        if first == 0xFF, second == 0xFE {
            return WHATWG.Encoding.Encoding.utf16le.decode(withoutMark: octets.dropFirst(2))
        }
        return decode(withoutMark: ArraySlice(octets))
    }

    func decode(withoutMark octets: ArraySlice<UInt8>) -> String {
        if let index { return Self.text(octets, index: index) }
        switch self {
        case .utf16be, .utf16le:
            return Self.utf16(octets, bigEndian: self == .utf16be)

        case .replacement:
            return octets.isEmpty ? "" : "\u{FFFD}"

        #if Multibyte
            case .gbk, .gb18030:
                return Self.multibyte(octets, next: Self.gb18030)

            case .big5:
                return Self.multibyte(octets, next: Self.big5)

            case .euc_jp:
                return Self.multibyte(octets, next: Self.eucJP)

            case .iso2022_jp:
                return Self.iso2022JP(octets)

            case .shift_jis:
                return Self.multibyte(octets, next: Self.shiftJIS)

            case .euc_kr:
                return Self.multibyte(octets, next: Self.eucKR)
        #endif

        default:
            return String(decoding: octets, as: UTF8.self)
        }
    }

    static func text(_ octets: ArraySlice<UInt8>, index: [Unicode.Scalar?]) -> String {
        var text = String()
        text.reserveCapacity(octets.count)
        for octet in octets {
            text.unicodeScalars.append(single(octet, index: index))
        }
        return text
    }

    static func single(_ octet: UInt8, index: [Unicode.Scalar?]) -> Unicode.Scalar {
        octet < 0x80 ? Unicode.Scalar(octet) : index[Int(octet - 0x80)] ?? "\u{FFFD}"
    }

    static func utf16(_ octets: ArraySlice<UInt8>, bigEndian: Bool) -> String {
        let pairs = stride(from: octets.startIndex, to: octets.endIndex - 1, by: 2).map { position in
            bigEndian
                ? UInt16(octets[position]) << 8 | UInt16(octets[position + 1])
                : UInt16(octets[position + 1]) << 8 | UInt16(octets[position])
        }
        return String(decoding: pairs, as: UTF16.self) + (octets.count % 2 == 1 ? "\u{FFFD}" : "")
    }
}
