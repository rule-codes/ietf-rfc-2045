public import Byte

extension IETF.RFC.`2045`.Parameter {

    public static func attributes(_ value: some Swift::Collection<Byte>) -> [(name: String, value: String)] {
        segments(value).dropFirst().compactMap { segment in
            guard let equals = segment.firstIndex(of: 0x3D) else { return nil }
            let name = trimmed(segment[..<equals])
            var text = trimmed(segment[(equals + 1)...])
            guard !name.isEmpty, !text.isEmpty else { return nil }
            if text.count >= 2, text.first == 0x22, text.last == 0x22 {
                text = ArraySlice(unquoted(text.dropFirst().dropLast()))
            }
            return (String(decoding: name, as: UTF8.self), String(decoding: text, as: UTF8.self))
        }
    }

    private static func segments(_ value: some Swift::Collection<Byte>) -> [ArraySlice<UInt8>] {
        let units = value.map(\.bitPattern)
        var segments: [ArraySlice<UInt8>] = []
        var start = 0
        var quoted = false
        var escaped = false
        for (index, unit) in units.enumerated() {
            if escaped {
                escaped = false
            } else if quoted, unit == 0x5C {
                escaped = true
            } else if unit == 0x22 {
                quoted.toggle()
            } else if unit == 0x3B, !quoted {
                segments.append(units[start..<index])
                start = index + 1
            }
        }
        segments.append(units[start...])
        return segments
    }

    private static func trimmed(_ units: ArraySlice<UInt8>) -> ArraySlice<UInt8> {
        let isSpace: (UInt8) -> Bool = { $0 == 0x20 || $0 == 0x09 || $0 == 0x0D || $0 == 0x0A }
        let start = units.firstIndex { !isSpace($0) } ?? units.endIndex
        let end = units.lastIndex { !isSpace($0) }.map { $0 + 1 } ?? start
        return units[start..<end]
    }

    private static func unquoted(_ units: ArraySlice<UInt8>) -> [UInt8] {
        var result: [UInt8] = []
        var escaped = false
        for unit in units {
            if !escaped, unit == 0x5C {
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
        let essence = try Self(ascii: value.prefix { $0.bitPattern != 0x3B })
        var parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
        for attribute in IETF.RFC.`2045`.Parameter.attributes(value) {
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
