#if Coder
    import Byte

    extension IETF.RFC.`2045`.Grammar {

        @usableFromInline
        static func requiresQuoting(_ value: String) -> Bool {
            value.isEmpty || !value.utf8.allSatisfy { isTokenCharacter(Byte(bitPattern: $0)) }
        }
    }
#endif
