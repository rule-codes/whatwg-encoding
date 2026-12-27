import Byte
import Testing
import WHATWG_Encoding

enum `WHATWG.Encoding.Encoding Tests` {}

extension `WHATWG.Encoding.Encoding Tests` {

    @Suite
    struct Test {

        @Suite
        struct Unit {}

        @Suite
        struct `Edge Case` {}

        static func bytes(_ octets: [UInt8]) -> [Byte] {
            octets.map(Byte.init(bitPattern:))
        }
    }
}

extension `WHATWG.Encoding.Encoding Tests`.Test.Unit {

    @Test
    func `labels resolve case insensitively after trimming`() {
        #expect(WHATWG.Encoding.Encoding(label: " UTF-8\t") == .utf8)
        #expect(WHATWG.Encoding.Encoding(label: "utf8") == .utf8)
        #expect(WHATWG.Encoding.Encoding(label: "Windows-1252") == .windows1252)
    }

    @Test
    func `latin1 and ascii labels mean windows 1252`() {
        #expect(WHATWG.Encoding.Encoding(label: "iso-8859-1") == .windows1252)
        #expect(WHATWG.Encoding.Encoding(label: "latin1") == .windows1252)
        #expect(WHATWG.Encoding.Encoding(label: "us-ascii") == .windows1252)
    }

    @Test
    func `windows 1252 decodes the euro sign and accents`() {
        let decoded = WHATWG.Encoding.Encoding.windows1252.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x80, 0x20, 0x63, 0x61, 0x66, 0xE9]))

        #expect(decoded == "€ café")
    }

    @Test
    func `iso 8859 15 differs from windows 1252 at A4`() {
        #expect(WHATWG.Encoding.Encoding.iso8859_15.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0xA4])) == "€")
        #expect(WHATWG.Encoding.Encoding.windows1252.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0xA4])) == "¤")
    }

    @Test
    func `UTF-8 decodes`() {
        #expect(WHATWG.Encoding.Encoding.utf8.decode([Byte](utf8: "Factuur – café")) == "Factuur – café")
    }

    @Test
    func `UTF-16 decodes in both byte orders`() {
        #expect(WHATWG.Encoding.Encoding.utf16le.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x41, 0x00, 0xAC, 0x20])) == "A€")
        #expect(WHATWG.Encoding.Encoding.utf16be.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x00, 0x41, 0x20, 0xAC])) == "A€")
    }

    @Test
    func `a byte order mark overrides the encoding`() {
        #expect(WHATWG.Encoding.Encoding.windows1252.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0xEF, 0xBB, 0xBF, 0xC3, 0xA9])) == "é")
        #expect(WHATWG.Encoding.Encoding.windows1252.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0xFF, 0xFE, 0xE9, 0x00])) == "é")
        #expect(WHATWG.Encoding.Encoding.windows1252.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0xFE, 0xFF, 0x00, 0xE9])) == "é")
    }

    @Test
    func `every single byte encoding decodes ASCII unchanged`() {
        let ascii = [Byte](utf8: "Invoice 42")
        for encoding in WHATWG.Encoding.Encoding.allCases where encoding != .replacement && encoding != .utf16be && encoding != .utf16le {
            #expect(encoding.decode(ascii) == "Invoice 42", "\(encoding.name)")
        }
    }

    @Test
    func `names follow the specification`() {
        let names: [(WHATWG.Encoding.Encoding, String)] = [
            (.utf8, "UTF-8"), (.ibm866, "IBM866"), (.iso8859_2, "ISO-8859-2"), (.iso8859_3, "ISO-8859-3"), (.iso8859_4, "ISO-8859-4"),
            (.iso8859_5, "ISO-8859-5"), (.iso8859_6, "ISO-8859-6"), (.iso8859_7, "ISO-8859-7"), (.iso8859_8, "ISO-8859-8"),
            (.iso8859_8_i, "ISO-8859-8-I"), (.iso8859_10, "ISO-8859-10"), (.iso8859_13, "ISO-8859-13"), (.iso8859_14, "ISO-8859-14"),
            (.iso8859_15, "ISO-8859-15"), (.iso8859_16, "ISO-8859-16"), (.koi8_r, "KOI8-R"), (.koi8_u, "KOI8-U"), (.macintosh, "macintosh"),
            (.windows874, "windows-874"), (.windows1250, "windows-1250"), (.windows1251, "windows-1251"), (.windows1252, "windows-1252"),
            (.windows1253, "windows-1253"), (.windows1254, "windows-1254"), (.windows1255, "windows-1255"), (.windows1256, "windows-1256"),
            (.windows1257, "windows-1257"), (.windows1258, "windows-1258"), (.xMacCyrillic, "x-mac-cyrillic"), (.replacement, "replacement"),
            (.utf16be, "UTF-16BE"), (.utf16le, "UTF-16LE"), (.xUserDefined, "x-user-defined"),
        ]
        for (encoding, name) in names { #expect(encoding.name == name) }
    }

    @Test(arguments: WHATWG.Encoding.Encoding.allCases)
    func `the name of an encoding is one of its labels`(encoding: WHATWG.Encoding.Encoding) {
        #expect(WHATWG.Encoding.Encoding(label: encoding.name) == encoding)
    }
}

extension `WHATWG.Encoding.Encoding Tests`.Test.`Edge Case` {

    @Test
    func `an unknown or unsupported label has no encoding`() {
        #expect(WHATWG.Encoding.Encoding(label: "no-such-charset") == nil)
        #if !Multibyte
            #expect(WHATWG.Encoding.Encoding(label: "shift_jis") == nil)
        #endif
    }

    @Test
    func `only ASCII whitespace is trimmed and only ASCII letters are lowered`() {
        #expect(WHATWG.Encoding.Encoding(label: "\r\n\u{0C}utf-8\r\n") == .utf8)
        #expect(WHATWG.Encoding.Encoding(label: "\u{00A0}utf-8") == nil)
        #expect(WHATWG.Encoding.Encoding(label: "\u{212A}oi8-r") == nil)
        #expect(WHATWG.Encoding.Encoding(label: " \t") == nil)
    }

    @Test
    func `invalid UTF-8 becomes replacement characters`() {
        #expect(WHATWG.Encoding.Encoding.utf8.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x61, 0xFF, 0x62])) == "a\u{FFFD}b")
    }

    @Test
    func `an unmapped single byte becomes a replacement character`() {
        #expect(WHATWG.Encoding.Encoding.windows874.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0xDB])) == "\u{FFFD}")
    }

    @Test
    func `an odd trailing UTF-16 byte becomes a replacement character`() {
        #expect(WHATWG.Encoding.Encoding.utf16le.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x41, 0x00, 0x42])) == "A\u{FFFD}")
    }

    @Test
    func `UTF-16 cut short after a lead surrogate ends in one replacement character`() {
        let decoded = WHATWG.Encoding.Encoding.utf16be.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x00, 0x41, 0xD8, 0x3D, 0xDE]))

        #expect(decoded.utf8.elementsEqual("A\u{FFFD}".utf8))
    }

    @Test
    func `the replacement encoding yields one replacement character`() {
        #expect(WHATWG.Encoding.Encoding.replacement.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x1B, 0x24])) == "\u{FFFD}")
        #expect(WHATWG.Encoding.Encoding.replacement.decode([Byte]()).isEmpty)
    }

    @Test
    func `x user defined maps high bytes to the private use area`() {
        #expect(WHATWG.Encoding.Encoding.xUserDefined.decode(`WHATWG.Encoding.Encoding Tests`.Test.bytes([0x41, 0x80, 0xFF])) == "A\u{F780}\u{F7FF}")
    }
}
