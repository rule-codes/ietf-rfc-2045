public import ASCII
public import Byte
public import IANA_Media_Types

extension IETF.RFC.`2045` {

    public struct ContentType: Sendable, Hashable {

        public let mediaType: IETF.RFC.`6838`.MediaType

        public let parameters: [IETF.RFC.`2045`.Parameter.Name: String]

        public init(
            __unchecked: Void,
            mediaType: IETF.RFC.`6838`.MediaType,
            parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
        ) {
            self.mediaType = mediaType
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`2045`.ContentType {

    public init(
        _ mediaType: IETF.RFC.`6838`.MediaType,
        parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
    ) throws(Error) {
        var named = parameters
        for parameter in mediaType.parameters {
            let name: IETF.RFC.`2045`.Parameter.Name
            do throws(IETF.RFC.`2045`.Parameter.Name.Error) {
                name = try IETF.RFC.`2045`.Parameter.Name(parameter.name.description)
            } catch {
                throw .invalidParameter(parameter.name.description, reason: error.description)
            }
            guard named.updateValue(parameter.value, forKey: name) == nil else {
                throw .invalidParameter(parameter.name.description, reason: "parameter name is repeated")
            }
        }
        for value in named.values {
            try Self.validate(value: value)
        }
        self.init(
            __unchecked: (),
            mediaType: IETF.RFC.`6838`.MediaType(type: mediaType.type, subtype: mediaType.subtype),
            parameters: named
        )
    }

    public init(
        type: String,
        subtype: String,
        parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
    ) throws(Error) {
        try self.init(
            IETF.RFC.`6838`.MediaType(type: try Self.name(type), subtype: try Self.name(subtype, isSubtype: true)),
            parameters: parameters
        )
    }

    public var type: IETF.RFC.`6838`.MediaType.Name {
        mediaType.type
    }

    public var subtype: IETF.RFC.`6838`.MediaType.Name {
        mediaType.subtype
    }

    static func validate(value: String) throws(Error) {
        guard IETF.RFC.`2045`.Grammar.isASCII(value.utf8) else {
            throw Error.nonASCII(value)
        }
    }

    private static func name(_ text: String, isSubtype: Bool = false) throws(Error) -> IETF.RFC.`6838`.MediaType.Name {
        guard !text.isEmpty else {
            throw isSubtype ? Error.emptySubtype(text) : Error.emptyType(text)
        }
        guard IETF.RFC.`2045`.Grammar.isASCII(text.utf8) else {
            throw Error.nonASCII(text)
        }
        do throws(IETF.RFC.`6838`.MediaType.Name.Error) {
            return try IETF.RFC.`6838`.MediaType.Name(text)
        } catch {
            throw Error.invalidName(text, error)
        }
    }
}

extension IETF.RFC.`2045`.ContentType {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        try self.init(units: text.utf8) { text }
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(units: bytes.lazy.map { $0.bitPattern }) { IETF.RFC.`2045`.Grammar.text(bytes) }
    }

    @inlinable
    init<Units: Swift::Collection>(
        units: Units,
        text: () -> String
    ) throws(Error) where Units.Element == UInt8 {

        guard !units.isEmpty else {
            throw Error.empty
        }

        guard IETF.RFC.`2045`.Grammar.isASCII(units) else {
            throw Error.nonASCII(text())
        }

        guard units.prefix(while: { $0 != ASCII.Code.semicolon.underlying }).contains(ASCII.Code.solidus.underlying)
        else {
            throw Error.missingSeparator(text())
        }

        try self.init(separated: units.map(Byte.init(bitPattern:)))
    }

    @usableFromInline
    init(separated bytes: [Byte]) throws(Error) {

        let (mediaType, list) = IETF.RFC.`2045`.Grammar.divided(bytes[...], at: .semicolon)
        let (type, subtype) = IETF.RFC.`2045`.Grammar.divided(mediaType, at: .solidus)

        let typeBytes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(type)
        let subtypeBytes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(subtype)

        guard !typeBytes.isEmpty else {
            throw Error.emptyType(IETF.RFC.`2045`.Grammar.text(bytes))
        }

        guard !subtypeBytes.isEmpty else {
            throw Error.emptySubtype(IETF.RFC.`2045`.Grammar.text(bytes))
        }

        var parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]

        var remaining: ArraySlice<Byte>? = list
        while let segment = IETF.RFC.`2045`.Grammar.nextSegment(of: &remaining) {
            guard let parameter = try Self.parameter(segment, in: bytes) else {
                continue
            }
            parameters[parameter.name] = parameter.value
        }

        try self.init(
            type: IETF.RFC.`2045`.Grammar.text(typeBytes),
            subtype: IETF.RFC.`2045`.Grammar.text(subtypeBytes),
            parameters: parameters
        )
    }

    private static func parameter(
        _ segment: ArraySlice<Byte>,
        in bytes: [Byte]
    ) throws(Error) -> (name: IETF.RFC.`2045`.Parameter.Name, value: String)? {

        let trimmed = IETF.RFC.`2045`.Grammar.trimmingWhitespace(segment)

        guard !trimmed.isEmpty else {
            return nil
        }

        let (nameBytes, assigned) = IETF.RFC.`2045`.Grammar.divided(trimmed, at: .equalsSign)
        guard nameBytes.count < trimmed.count else {
            throw Error.invalidParameter(
                IETF.RFC.`2045`.Grammar.text(bytes),
                reason: "Parameter is missing its '=' sign"
            )
        }

        let name: IETF.RFC.`2045`.Parameter.Name
        do throws(IETF.RFC.`2045`.Parameter.Name.Error) {
            name = try IETF.RFC.`2045`.Parameter.Name(
                ascii: IETF.RFC.`2045`.Grammar.trimmingWhitespace(nameBytes)
            )
        } catch {
            throw Error.invalidParameter(IETF.RFC.`2045`.Grammar.text(bytes), reason: error.description)
        }

        let valueBytes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(assigned)
        if let content = IETF.RFC.`2045`.Grammar.quotedContent(valueBytes) {
            return (name, IETF.RFC.`2045`.Grammar.text(content))
        }
        guard !valueBytes.isEmpty else {
            throw Error.invalidParameter(
                IETF.RFC.`2045`.Grammar.text(bytes),
                reason: "Parameter value is empty"
            )
        }
        guard valueBytes.allSatisfy({ IETF.RFC.`2045`.Grammar.isTokenCharacter($0) }) else {
            throw Error.invalidParameter(
                IETF.RFC.`2045`.Grammar.text(bytes),
                reason: "Parameter value must be a token or a quoted-string"
            )
        }
        return (name, IETF.RFC.`2045`.Grammar.text(valueBytes))
    }
}

extension IETF.RFC.`2045`.ContentType {

    public var charset: IETF.RFC.`2045`.Charset? {
        guard let value = parameters[.charset] else { return nil }
        do throws(IETF.RFC.`2045`.Charset.Error) {
            return try IETF.RFC.`2045`.Charset(value)
        } catch {
            return nil
        }
    }

    public var boundary: String? {
        parameters[.boundary]
    }

    public var isMultipart: Bool {
        mediaType.type == .multipart
    }

    public var isText: Bool {
        mediaType.type == .text
    }
}

extension IETF.RFC.`2045`.ContentType {

    public static let textPlain = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .plain
    )

    public static let textPlainUTF8 = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .plain,
        parameters: [.charset: IETF.RFC.`2045`.Charset.utf8.rawValue]
    )

    public static let textHTML = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .html
    )

    public static let textHTMLUTF8 = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .html,
        parameters: [.charset: IETF.RFC.`2045`.Charset.utf8.rawValue]
    )

    public static func multipartAlternative(
        boundary: String
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        try validate(value: boundary)
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .multipartAlternative,
            parameters: [.boundary: boundary]
        )
    }

    public static func multipartMixed(
        boundary: String
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        try validate(value: boundary)
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .multipartMixed,
            parameters: [.boundary: boundary]
        )
    }

    public static let applicationOctetStream = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .octetStream
    )

    public static func applicationOctetStream(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .octetStream,
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let applicationPDF = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .pdf
    )

    public static func applicationPDF(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .pdf,
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let imageJPEG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .jpeg
    )

    public static func imageJPEG(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .jpeg,
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let imagePNG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .png
    )

    public static func imagePNG(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .png,
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let imageGIF = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .gif
    )

    public static func imageGIF(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            mediaType: .gif,
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }
}

extension IETF.RFC.`2045`.ContentType {

    public static let videoMP4 = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .mp4
    )

    public static let videoWebM = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .webm
    )

    public static let videoOgg = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .oggVideo
    )

    public static let audioMPEG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .mp3
    )

    public static let audioOgg = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .oggAudio
    )

    public static let audioWav = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .wav
    )

    public static let audioWebM = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .webmAudio
    )

    public static let imageWEBP = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .webp
    )

    public static let imageAVIF = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .avif
    )

    public static let imageSVG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .svg
    )

    public static let imageXIcon = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .ico
    )

    public static let textCSS = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .css
    )

    public static let textJavaScript = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .javascript
    )

    public static let applicationJSON = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .json
    )

    public static let applicationManifestJSON = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .webManifest
    )

    public static let applicationRSSXML = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .rss
    )

    public static let applicationAtomXML = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .atom
    )

    public static let applicationXWWWFormURLEncoded = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        mediaType: .formUrlEncoded
    )
}
