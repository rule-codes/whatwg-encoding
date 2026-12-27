#if Multibyte
    extension WHATWG.Encoding.Encoding {

        struct Step {

            let scalar: Unicode.Scalar?

            let mark: Unicode.Scalar?

            let length: UInt8

            init(_ scalar: Unicode.Scalar?, mark: Unicode.Scalar? = nil, length: UInt8) {
                self.scalar = scalar
                self.mark = mark
                self.length = length
            }
        }
    }

    extension WHATWG.Encoding.Encoding.Step {

        static func pair(_ scalar: Unicode.Scalar?, trail: UInt8) -> Self {
            Self(scalar, length: scalar == nil && trail < 0x80 ? 1 : 2)
        }
    }
#endif
