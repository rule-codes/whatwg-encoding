# web-platform-tests decoder cases

Taken from the `encoding/` folder of https://github.com/web-platform-tests/wpt at commit `4ad746aa56904f76f7ae069c404c66de1e30564d`, under the BSD 3-Clause licence in `LICENSE.md`. The JavaScript and HTML wrappers are removed; the last column of each row names the file it came from.

- `decode.tsv`: expectation, label, input bytes in hex, expected scalars in hex, file. The expectation is `text` (the whole output), `at n` (the scalar at index n), `error` (the output holds U+FFFD, where the original expects a fatal decoder to throw) or `not` (the output is not this text). Rows that repeat are kept once.
- `unsupported-labels.tsv`: a label the standard does not know, file.

Left out, because the package has no such interface: encoders and form or URL encoding, streaming decoders, the `fatal` and `ignoreBOM` options, and properties of the JavaScript objects. Left out, because they repeat the index files or `encodings.json`: the single-byte and `*-decode.html` and `*_chars.html` tables, `textdecoder-labels.any.js` and `resources/`.
