import Byte
import Foundation
import IETF_RFC_8259
import Testing
import WHATWG_Encoding

extension `WHATWG.Encoding.Encoding Tests`.Test {

    static func fixture(_ path: String) throws -> String {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures")
        return try String(contentsOf: folder.appendingPathComponent(path), encoding: .utf8)
    }

    static func rows(_ path: String) throws -> [[String]] {
        try fixture(path).split(whereSeparator: \.isNewline).map { $0.split(separator: "\t", omittingEmptySubsequences: false).map(String.init) }
    }

    static func labels() throws -> [(label: String, name: String)] {
        let file = try fixture("encoding/encodings.json")
        let sections = try #require(try IETF.RFC.`8259`.Decode.parse([Byte](utf8: file)).array)
        return try sections.flatMap { section in
            try #require(section["encodings"]?.array).flatMap { encoding in
                let name = try #require(encoding["name"]?.string)
                return try #require(encoding["labels"]?.array).map { label in (try #require(label.string), name) }
            }
        }
    }

    static func index(_ name: String) throws -> [Int: UInt32] {
        var entries: [Int: UInt32] = [:]
        for line in try fixture("encoding/index-\(name).txt").split(whereSeparator: \.isNewline) where !line.hasPrefix("#") {
            let fields = line.split(separator: "\t")
            guard fields.count > 1, let pointer = Int(fields[0].drop(while: { $0 == " " })), let code = UInt32(fields[1].dropFirst(2), radix: 16)
            else { continue }
            entries[pointer] = code
        }
        return entries
    }

    static func scalars(hex: String) -> [UInt32] {
        hex.split(separator: " ").compactMap { UInt32($0, radix: 16) }
    }

    static func octets(hex: String) -> [UInt8] {
        let digits = Array(hex)
        return stride(from: 0, to: digits.count, by: 2).compactMap { UInt8(String(digits[$0...($0 + 1)]), radix: 16) }
    }

    static func decoded(_ encoding: WHATWG.Encoding.Encoding, _ octets: [UInt8]) -> [UInt32] {
        encoding.decode(bytes(octets)).unicodeScalars.map(\.value)
    }
}
