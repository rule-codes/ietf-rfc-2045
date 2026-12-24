public import Byte

extension IETF.RFC.`2045`.Parameter {

    public static func attributes(_ value: some Swift::Collection<Byte>) -> [(name: String, value: String)] {
        attributes(in: [Byte](value))
    }

    private static func attributes(in bytes: [Byte]) -> [(name: String, value: String)] {
        var attributes: [(name: String, value: String)] = []
        var start = 0
        var first = true
        var quoted = false
        var escaped = false
        func read(upTo end: Int) {
            defer {
                first = false
                start = end + 1
            }
            guard !first else { return }
            let segment = bytes[start..<end]
            guard let equals = segment.firstIndex(where: { $0.bitPattern == 0x3D }) else { return }
            let name = trimmed(segment[..<equals])
            var text = trimmed(segment[(equals + 1)...])
            guard !name.isEmpty, !text.isEmpty else { return }
            if text.count >= 2, text.first?.bitPattern == 0x22, text.last?.bitPattern == 0x22 {
                text = ArraySlice(unquoted(text.dropFirst().dropLast()))
            }
            attributes.append((string(name), string(text)))
        }
        for (index, byte) in bytes.enumerated() {
            let unit = byte.bitPattern
            if escaped {
                escaped = false
            } else if quoted, unit == 0x5C {
                escaped = true
            } else if unit == 0x22 {
                quoted.toggle()
            } else if unit == 0x3B, !quoted {
                read(upTo: index)
            }
        }
        read(upTo: bytes.count)
        return attributes
    }

    private static func string(_ bytes: ArraySlice<Byte>) -> String {
        String(decoding: bytes.lazy.map(\.bitPattern), as: UTF8.self)
    }

    private static func trimmed(_ units: ArraySlice<Byte>) -> ArraySlice<Byte> {
        let isSpace: (Byte) -> Bool = {
            $0.bitPattern == 0x20 || $0.bitPattern == 0x09 || $0.bitPattern == 0x0D || $0.bitPattern == 0x0A
        }
        let start = units.firstIndex { !isSpace($0) } ?? units.endIndex
        let end = units.lastIndex { !isSpace($0) }.map { $0 + 1 } ?? start
        return units[start..<end]
    }

    private static func unquoted(_ units: ArraySlice<Byte>) -> [Byte] {
        var result: [Byte] = []
        var escaped = false
        for unit in units {
            if !escaped, unit.bitPattern == 0x5C {
                escaped = true
            } else {
                result.append(unit)
                escaped = false
            }
        }
        return result
    }
}

extension IETF.RFC.`2045`.ContentType {

    public init(recovering value: some Swift::Collection<Byte>) throws(Error) {
        let bytes = [Byte](value)
        let essence = try Self(ascii: bytes.prefix { $0.bitPattern != 0x3B })
        var parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
        for attribute in IETF.RFC.`2045`.Parameter.attributes(bytes) {
            guard IETF.RFC.`2045`.Grammar.isASCII(attribute.value.utf8) else { continue }
            do throws(IETF.RFC.`2045`.Parameter.Name.Error) {
                parameters[try IETF.RFC.`2045`.Parameter.Name(attribute.name)] = attribute.value
            } catch {
                continue
            }
        }
        self.init(__unchecked: (), mediaType: essence.mediaType, parameters: parameters)
    }
}
