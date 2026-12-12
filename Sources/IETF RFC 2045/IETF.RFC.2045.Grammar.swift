public import ASCII
public import Byte

extension IETF.RFC.`2045` {

    @usableFromInline
    enum Grammar {}
}

extension IETF.RFC.`2045`.Grammar {
    @usableFromInline
    static let tspecials: Set<ASCII.Code> = [
        ASCII.Code.leftParenthesis,
        ASCII.Code.rightParenthesis,
        ASCII.Code.lessThanSign,
        ASCII.Code.greaterThanSign,
        ASCII.Code.commercialAt,
        ASCII.Code.comma,
        ASCII.Code.semicolon,
        ASCII.Code.colon,
        ASCII.Code.reverseSolidus,
        ASCII.Code.quotationMark,
        ASCII.Code.solidus,
        ASCII.Code.leftSquareBracket,
        ASCII.Code.rightSquareBracket,
        ASCII.Code.questionMark,
        ASCII.Code.equalsSign,
    ]

    @usableFromInline
    static func isTokenCharacter(_ code: ASCII.Code) -> Bool {
        code.isVisible && !tspecials.contains(code)
    }

    static func isWhitespace(_ code: ASCII.Code) -> Bool {
        code == ASCII.Code.space
            || code == ASCII.Code.htab
            || code == ASCII.Code.lf
            || code == ASCII.Code.cr
    }

    static func trimmingWhitespace(
        _ codes: ArraySlice<ASCII.Code>
    ) -> ArraySlice<ASCII.Code> {
        var start = codes.startIndex
        var end = codes.endIndex
        while start < end && isWhitespace(codes[start]) {
            start += 1
        }
        while end > start && isWhitespace(codes[end - 1]) {
            end -= 1
        }
        return codes[start..<end]
    }

    @inlinable
    static func codes<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(ASCII.Code.Error) -> [ASCII.Code] where Bytes.Element == Byte {
        var built: [ASCII.Code] = []
        built.reserveCapacity(bytes.count)
        for byte in bytes {
            built.append(try ASCII.Code(byte))
        }
        return built
    }

    @inlinable
    static func isASCII<Units: Swift::Sequence>(_ units: Units) -> Bool where Units.Element == UInt8 {
        units.allSatisfy { $0 < 0x80 }
    }

    static func string(_ codes: some Swift::Collection<ASCII.Code>) -> String {
        var result = ""
        for code in codes { result.unicodeScalars.append(Unicode.Scalar(code.underlying)) }
        return result
    }

    @inlinable
    static func text<Bytes: Swift::Collection>(_ bytes: Bytes) -> String where Bytes.Element == Byte {
        var result = ""
        for byte in bytes {
            guard byte.bitPattern < 0x80 else { return String(decoding: bytes, as: UTF8.self) }
            result.unicodeScalars.append(Unicode.Scalar(byte.bitPattern))
        }
        return result
    }
}
