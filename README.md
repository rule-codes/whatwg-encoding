# whatwg-encoding

Use this package when you have bytes and an encoding label, such as a `charset` parameter or a meta tag in an HTML page, and need the text the way a browser would read it. Start from `WHATWG_Encoding.Encoding`: resolve the label with `WHATWG_Encoding.Encoding.init(label:)`, then call `WHATWG_Encoding.Encoding.decode(_:)`. It decodes only. It covers UTF-8, UTF-16BE, UTF-16LE, the legacy single-byte encodings, `replacement` and `x-user-defined`.

## Laws

- A label is matched after trimming leading and trailing ASCII whitespace, ignoring case.
- Labels resolve as the standard says, not by their literal meaning. `iso-8859-1`, `latin1`, `ascii` and `us-ascii` all give `WHATWG_Encoding.Encoding.windows1252`.
- Labels of the legacy multi-byte encodings, such as `shift_jis`, give nil, the same as an unknown label.
- A byte order mark wins over the encoding you decode with. A leading UTF-8, UTF-16BE or UTF-16LE mark switches to that encoding, and the mark itself is dropped from the text.
- Decoding never fails. Invalid UTF-8, a byte a single-byte encoding leaves unmapped, and an odd trailing byte in UTF-16 each become U+FFFD.
- Every single-byte encoding and `x-user-defined` decode bytes below 0x80 as ASCII. `x-user-defined` maps each byte from 0x80 up to U+F780 onward.
- `WHATWG_Encoding.Encoding.replacement` decodes any non-empty input to a single U+FFFD, and empty input to the empty string.
- `WHATWG_Encoding.Encoding.name` is the standard's canonical name, such as `ISO-8859-8-I` or `x-mac-cyrillic`.
