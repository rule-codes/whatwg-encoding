#if Multibyte
    extension WHATWG.Encoding.Index {

        struct Table<Unit: FixedWidthInteger & Sendable>: Sendable {

            let identifier: StaticString

            let date: StaticString

            let units: [Unit]
        }
    }

    extension WHATWG.Encoding.Index.Table {

        subscript(pointer: Int) -> Unicode.Scalar? {
            guard pointer < units.count, units[pointer] != 0 else { return nil }
            return Unicode.Scalar(UInt32(units[pointer]))
        }
    }
#endif
