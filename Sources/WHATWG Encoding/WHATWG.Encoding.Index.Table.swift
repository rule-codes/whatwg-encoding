#if Multibyte
    extension WHATWG.Encoding.Index {

        struct Table<Unit: FixedWidthInteger & UnsignedInteger & Sendable>: Sendable {

            let identifier: StaticString

            let date: StaticString

            let units: [Unit]
        }
    }

    extension WHATWG.Encoding.Index.Table {

        subscript(pointer: UInt32) -> Unicode.Scalar? {
            guard pointer < units.count, units[Int(pointer)] != 0 else { return nil }
            return Unicode.Scalar(UInt32(truncatingIfNeeded: units[Int(pointer)]))
        }
    }
#endif
