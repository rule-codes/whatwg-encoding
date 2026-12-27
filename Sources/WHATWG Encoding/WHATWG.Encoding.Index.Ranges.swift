#if Multibyte
    internal import Standard_Library_Extensions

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
            if pointer == 7457 { return "\u{E7C7}" }
            let position = pointers.index(partitioning: { $0 > pointer }) &- 1
            guard
                pointer <= 39419 || 189_000...1_237_575 ~= pointer,
                let start = pointers.element(at: position),
                let scalar = scalars.element(at: position)
            else { return nil }
            return Unicode.Scalar(scalar &+ (pointer &- start))
        }
    }
#endif
