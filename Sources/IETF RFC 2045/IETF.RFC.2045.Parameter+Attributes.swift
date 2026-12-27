import ASCII
public import Byte

extension IETF.RFC.`2045`.Parameter {

    public static func attributes(_ value: some Swift::Collection<Byte>) -> [(name: String, value: String)] {
        var remaining: ArraySlice<Byte>? = ArraySlice([Byte](value))
        _ = IETF.RFC.`2045`.Grammar.nextSegment(of: &remaining)
        var attributes: [(name: String, value: String)] = []
        while let segment = IETF.RFC.`2045`.Grammar.nextSegment(of: &remaining) {
            if let attribute = attribute(segment) { attributes.append(attribute) }
        }
        return attributes
    }

    private static func attribute(_ segment: ArraySlice<Byte>) -> (name: String, value: String)? {
        let (nameBytes, assigned) = IETF.RFC.`2045`.Grammar.divided(segment, at: .equalsSign)
        let name = IETF.RFC.`2045`.Grammar.trimmingWhitespace(nameBytes)
        let text = IETF.RFC.`2045`.Grammar.trimmingWhitespace(assigned)
        guard !name.isEmpty, !text.isEmpty else { return nil }
        guard let content = IETF.RFC.`2045`.Grammar.quotedContent(text) else {
            return (name: IETF.RFC.`2045`.Grammar.text(name), value: IETF.RFC.`2045`.Grammar.text(text))
        }
        return (name: IETF.RFC.`2045`.Grammar.text(name), value: IETF.RFC.`2045`.Grammar.text(content))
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
