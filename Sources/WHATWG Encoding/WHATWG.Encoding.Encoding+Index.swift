extension WHATWG.Encoding.Encoding {

    var index: [Unicode.Scalar?]? {
        switch self {
        case .ibm866: WHATWG.Encoding.Index.ibm866
        case .iso8859_2: WHATWG.Encoding.Index.iso8859_2
        case .iso8859_3: WHATWG.Encoding.Index.iso8859_3
        case .iso8859_4: WHATWG.Encoding.Index.iso8859_4
        case .iso8859_5: WHATWG.Encoding.Index.iso8859_5
        case .iso8859_6: WHATWG.Encoding.Index.iso8859_6
        case .iso8859_7: WHATWG.Encoding.Index.iso8859_7
        case .iso8859_8: WHATWG.Encoding.Index.iso8859_8
        case .iso8859_8_i: WHATWG.Encoding.Index.iso8859_8
        case .iso8859_10: WHATWG.Encoding.Index.iso8859_10
        case .iso8859_13: WHATWG.Encoding.Index.iso8859_13
        case .iso8859_14: WHATWG.Encoding.Index.iso8859_14
        case .iso8859_15: WHATWG.Encoding.Index.iso8859_15
        case .iso8859_16: WHATWG.Encoding.Index.iso8859_16
        case .koi8_r: WHATWG.Encoding.Index.koi8_r
        case .koi8_u: WHATWG.Encoding.Index.koi8_u
        case .macintosh: WHATWG.Encoding.Index.macintosh
        case .windows874: WHATWG.Encoding.Index.windows874
        case .windows1250: WHATWG.Encoding.Index.windows1250
        case .windows1251: WHATWG.Encoding.Index.windows1251
        case .windows1252: WHATWG.Encoding.Index.windows1252
        case .windows1253: WHATWG.Encoding.Index.windows1253
        case .windows1254: WHATWG.Encoding.Index.windows1254
        case .windows1255: WHATWG.Encoding.Index.windows1255
        case .windows1256: WHATWG.Encoding.Index.windows1256
        case .windows1257: WHATWG.Encoding.Index.windows1257
        case .windows1258: WHATWG.Encoding.Index.windows1258
        case .xMacCyrillic: WHATWG.Encoding.Index.xMacCyrillic
        case .xUserDefined: WHATWG.Encoding.Index.xUserDefined
        case .utf8, .replacement, .utf16be, .utf16le: nil

        #if Multibyte
            case .gbk, .gb18030, .big5, .euc_jp, .iso2022_jp, .shift_jis, .euc_kr: nil
        #endif
        }
    }
}
