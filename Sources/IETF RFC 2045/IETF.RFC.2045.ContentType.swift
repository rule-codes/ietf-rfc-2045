public import ASCII
public import Byte

extension IETF.RFC.`2045` {

    public struct ContentType: Sendable {

        public let type: String

        public let subtype: String

        public let parameters: [IETF.RFC.`2045`.Parameter.Name: String]

        public init(
            __unchecked: Void,
            type: String,
            subtype: String,
            parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
        ) {
            self.type = type
            self.subtype = subtype
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`2045`.ContentType: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(type.lowercased())
        hasher.combine(subtype.lowercased())
        hasher.combine(parameters)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.type.lowercased() == rhs.type.lowercased()
            && lhs.subtype.lowercased() == rhs.subtype.lowercased()
            && lhs.parameters == rhs.parameters
    }
}

extension IETF.RFC.`2045`.ContentType {

    public init(
        type: String,
        subtype: String,
        parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]
    ) throws(Error) {

        guard !type.isEmpty else {
            throw Error.emptyType(type)
        }

        guard !subtype.isEmpty else {
            throw Error.emptySubtype(subtype)
        }

        try Self.validate(token: type)
        try Self.validate(token: subtype)
        for value in parameters.values {
            try Self.validate(value: value)
        }

        self.init(
            __unchecked: (),
            type: type.lowercased(),
            subtype: subtype.lowercased(),
            parameters: parameters
        )
    }

    static func validate(value: String) throws(Error) {
        guard IETF.RFC.`2045`.Grammar.isASCII(value.utf8) else {
            throw Error.nonASCII(value)
        }
    }

    private static func validate(token: String) throws(Error) {

        guard IETF.RFC.`2045`.Grammar.isASCII(token.utf8) else {
            throw Error.nonASCII(token)
        }

        for unit in token.utf8 {

            let code = ASCII.Code(unit)

            guard code.isVisible else {
                throw Error.invalidCharacter(
                    token,
                    byte: code,
                    reason: "Type and subtype must not contain control characters or space"
                )
            }

            guard !IETF.RFC.`2045`.Grammar.tspecials.contains(code) else {
                throw Error.invalidCharacter(
                    token,
                    byte: code,
                    reason: "Type and subtype must not contain tspecials: ()<>@,;:\\\"/[]?="
                )
            }
        }
    }
}

extension IETF.RFC.`2045`.ContentType {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard !bytes.isEmpty else {
            throw Error.empty
        }

        let codes: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codes = try IETF.RFC.`2045`.Grammar.codes(bytes)
        } catch {
            throw Error.nonASCII(IETF.RFC.`2045`.Grammar.text(bytes))
        }

        try self.init(codes: codes)
    }

    @usableFromInline
    init(codes: [ASCII.Code]) throws(Error) {

        let text = IETF.RFC.`2045`.Grammar.string(codes)

        let mediaTypeCodes: ArraySlice<ASCII.Code>
        let parameterCodes: ArraySlice<ASCII.Code>?

        if let firstSemicolon = codes.firstIndex(of: ASCII.Code.semicolon) {
            mediaTypeCodes = codes[..<firstSemicolon]
            parameterCodes = codes[(firstSemicolon + 1)...]
        } else {
            mediaTypeCodes = codes[...]
            parameterCodes = nil
        }

        guard let solidus = mediaTypeCodes.firstIndex(of: ASCII.Code.solidus) else {
            throw Error.missingSeparator(text)
        }

        let typeCodes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(mediaTypeCodes[..<solidus])
        let subtypeCodes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(
            mediaTypeCodes[(solidus + 1)...]
        )

        guard !typeCodes.isEmpty else {
            throw Error.emptyType(text)
        }

        guard !subtypeCodes.isEmpty else {
            throw Error.emptySubtype(text)
        }

        var parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]

        if let parameterCodes {
            for segment in Self.parameterSegments(parameterCodes) {
                guard let parameter = try Self.parameter(segment, in: text) else {
                    continue
                }
                parameters[parameter.name] = parameter.value
            }
        }

        try self.init(
            type: IETF.RFC.`2045`.Grammar.string(typeCodes),
            subtype: IETF.RFC.`2045`.Grammar.string(subtypeCodes),
            parameters: parameters
        )
    }

    private static func parameterSegments(
        _ codes: ArraySlice<ASCII.Code>
    ) -> [ArraySlice<ASCII.Code>] {

        var segments: [ArraySlice<ASCII.Code>] = []
        var segmentStart = codes.startIndex
        var inQuotedString = false
        var inQuotedPair = false

        for index in codes.indices {

            let code = codes[index]

            if inQuotedPair {
                inQuotedPair = false
            } else if inQuotedString {
                if code == ASCII.Code.reverseSolidus {
                    inQuotedPair = true
                } else if code == ASCII.Code.quotationMark {
                    inQuotedString = false
                }
            } else if code == ASCII.Code.quotationMark {
                inQuotedString = true
            } else if code == ASCII.Code.semicolon {
                segments.append(codes[segmentStart..<index])
                segmentStart = index + 1
            }
        }

        segments.append(codes[segmentStart...])
        return segments
    }

    private static func parameter(
        _ segment: ArraySlice<ASCII.Code>,
        in text: String
    ) throws(Error) -> (name: IETF.RFC.`2045`.Parameter.Name, value: String)? {

        let trimmed = IETF.RFC.`2045`.Grammar.trimmingWhitespace(segment)

        guard !trimmed.isEmpty else {
            return nil
        }

        guard let equals = trimmed.firstIndex(of: ASCII.Code.equalsSign) else {
            throw Error.invalidParameter(text, reason: "Parameter is missing its '=' sign")
        }

        let nameCodes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(trimmed[..<equals])
        let valueCodes = IETF.RFC.`2045`.Grammar.trimmingWhitespace(trimmed[(equals + 1)...])

        let name: IETF.RFC.`2045`.Parameter.Name
        do throws(IETF.RFC.`2045`.Parameter.Name.Error) {
            name = try IETF.RFC.`2045`.Parameter.Name(
                ascii: nameCodes.lazy.map({ $0.byte })
            )
        } catch {
            throw Error.invalidParameter(text, reason: error.description)
        }

        let isQuoted =
            valueCodes.count >= 2
            && valueCodes.first == ASCII.Code.quotationMark
            && valueCodes.last == ASCII.Code.quotationMark

        guard isQuoted else {
            guard !valueCodes.isEmpty else {
                throw Error.invalidParameter(text, reason: "Parameter value is empty")
            }
            guard valueCodes.allSatisfy(IETF.RFC.`2045`.Grammar.isTokenCharacter) else {
                throw Error.invalidParameter(
                    text,
                    reason: "Parameter value must be a token or a quoted-string"
                )
            }
            return (name, IETF.RFC.`2045`.Grammar.string(valueCodes))
        }

        var unescaped: [ASCII.Code] = []
        unescaped.reserveCapacity(valueCodes.count)
        var escaped = false
        for code in valueCodes.dropFirst().dropLast() {
            if escaped {
                unescaped.append(code)
                escaped = false
            } else if code == ASCII.Code.reverseSolidus {
                escaped = true
            } else {
                unescaped.append(code)
            }
        }

        return (name, IETF.RFC.`2045`.Grammar.string(unescaped))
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
        type.lowercased() == "multipart"
    }

    public var isText: Bool {
        type.lowercased() == "text"
    }
}

extension IETF.RFC.`2045`.ContentType {

    public static let textPlain = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "text",
        subtype: "plain"
    )

    public static let textPlainUTF8 = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "text",
        subtype: "plain",
        parameters: [.charset: IETF.RFC.`2045`.Charset.utf8.rawValue]
    )

    public static let textHTML = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "text",
        subtype: "html"
    )

    public static let textHTMLUTF8 = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "text",
        subtype: "html",
        parameters: [.charset: IETF.RFC.`2045`.Charset.utf8.rawValue]
    )

    public static func multipartAlternative(
        boundary: String
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        try validate(value: boundary)
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "multipart",
            subtype: "alternative",
            parameters: [.boundary: boundary]
        )
    }

    public static func multipartMixed(
        boundary: String
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        try validate(value: boundary)
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "multipart",
            subtype: "mixed",
            parameters: [.boundary: boundary]
        )
    }

    public static let applicationOctetStream = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "octet-stream"
    )

    public static func applicationOctetStream(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "application",
            subtype: "octet-stream",
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let applicationPDF = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "pdf"
    )

    public static func applicationPDF(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "application",
            subtype: "pdf",
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let imageJPEG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "jpeg"
    )

    public static func imageJPEG(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "image",
            subtype: "jpeg",
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let imagePNG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "png"
    )

    public static func imagePNG(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "image",
            subtype: "png",
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }

    public static let imageGIF = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "gif"
    )

    public static func imageGIF(
        name: String? = nil
    ) throws(Error) -> IETF.RFC.`2045`.ContentType {
        if let name { try validate(value: name) }
        return IETF.RFC.`2045`.ContentType(
            __unchecked: (),
            type: "image",
            subtype: "gif",
            parameters: name.map { [.name: $0] } ?? [:]
        )
    }
}

extension IETF.RFC.`2045`.ContentType {

    public static let videoMP4 = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "video",
        subtype: "mp4"
    )

    public static let videoWebM = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "video",
        subtype: "webm"
    )

    public static let videoOgg = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "video",
        subtype: "ogg"
    )

    public static let audioMPEG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "audio",
        subtype: "mpeg"
    )

    public static let audioOgg = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "audio",
        subtype: "ogg"
    )

    public static let audioWav = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "audio",
        subtype: "wav"
    )

    public static let audioWebM = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "audio",
        subtype: "webm"
    )

    public static let imageWEBP = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "webp"
    )

    public static let imageAVIF = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "avif"
    )

    public static let imageSVG = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "svg+xml"
    )

    public static let imageXIcon = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "image",
        subtype: "x-icon"
    )

    public static let textCSS = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "text",
        subtype: "css"
    )

    public static let textJavaScript = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "text",
        subtype: "javascript"
    )

    public static let applicationJSON = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "json"
    )

    public static let applicationManifestJSON = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "manifest+json"
    )

    public static let applicationRSSXML = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "rss+xml"
    )

    public static let applicationAtomXML = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "atom+xml"
    )

    public static let applicationXWWWFormURLEncoded = IETF.RFC.`2045`.ContentType(
        __unchecked: (),
        type: "application",
        subtype: "x-www-form-urlencoded"
    )
}
