#if Multibyte
    extension WHATWG.Encoding.Index {

        struct Ranges: Sendable {

            let identifier: StaticString

            let date: StaticString

            let pointers: [UInt32]

            let scalars: [UInt32]
        }
    }

    extension WHATWG.Encoding.Index.Ranges {

        subscript(pointer: UInt32) -> Unicode.Scalar? {
            guard pointer <= 39419 || 189_000...1_237_575 ~= pointer else { return nil }
            if pointer == 7457 { return "\u{E7C7}" }
            var low = 0
            var high = pointers.count
            while high - low > 1 {
                let middle = (low + high) / 2
                if pointers[middle] <= pointer { low = middle } else { high = middle }
            }
            return Unicode.Scalar(scalars[low] + pointer - pointers[low])
        }
    }
#endif
