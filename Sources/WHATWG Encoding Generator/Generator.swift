struct Generator {

    let name: String

    let identifier: String

    let dated: String

    let entries: [(pointer: Int, scalar: Int)]
}

extension Generator {

    init(reading name: String) throws(Error) {
        var identifier: String?
        var dated: String?
        var entries: [(pointer: Int, scalar: Int)] = []
        while let line = readLine() {
            if line.hasPrefix("# Identifier: ") { identifier = String(line.dropFirst(14)) }
            if line.hasPrefix("# Date: ") { dated = String(line.dropFirst(8)) }
            guard !line.isEmpty, !line.hasPrefix("#") else { continue }
            let fields = line.split(separator: "\t")
            guard fields.count > 1, let pointer = Int(fields[0].drop { $0 == " " }), let scalar = Int(fields[1].dropFirst(2), radix: 16) else {
                throw .line(line)
            }
            entries.append((pointer, scalar))
        }
        guard let identifier, let dated, !entries.isEmpty else { throw .header }
        self.init(name: name, identifier: identifier, dated: dated, entries: entries)
    }

    var source: String {
        """
        #if Multibyte
            extension WHATWG.Encoding.Index {

                static let \(name) = \(type)(
                    identifier: "\(identifier)",
                    date: "\(dated)",
        \(lists)
                )
            }
        #endif

        """
    }

    private var isRanges: Bool { name.hasSuffix("Ranges") }

    private var type: String {
        if isRanges { return "Ranges" }
        return entries.contains { $0.scalar > 0xFFFF } ? "Table<UInt32>" : "Table<UInt16>"
    }

    private var lists: String {
        if isRanges { return list("pointers", entries.map { String($0.pointer) }) + ",\n" + list("scalars", entries.map { hex($0.scalar) }) }
        var units = Array(repeating: 0, count: (entries.lazy.map(\.pointer).max() ?? 0) + 1)
        for entry in entries { units[entry.pointer] = entry.scalar }
        return list("units", units.map(hex))
    }

    private func hex(_ value: Int) -> String {
        let digits = String(value, radix: 16, uppercase: true)
        return "0x" + String(repeating: "0", count: max(0, 4 - digits.count)) + digits
    }

    private func list(_ label: String, _ items: [String]) -> String {
        let rows = stride(from: 0, to: items.count, by: 16).map { start in
            "                " + items[start..<min(start + 16, items.count)].joined(separator: ", ") + ",\n"
        }
        return "            \(label): [\n" + rows.joined() + "            ]"
    }
}
