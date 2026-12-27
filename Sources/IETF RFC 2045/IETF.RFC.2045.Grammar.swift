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

    static func isTokenCharacter(_ byte: Byte) -> Bool {
        do throws(ASCII.Code.Error) {
            return isTokenCharacter(try ASCII.Code(byte))
        } catch {
            return false
        }
    }

    @inlinable
    static func firstForeign<Units: Swift::Sequence>(
        in units: Units
    ) throws(ASCII.Code.Error) -> ASCII.Code? where Units.Element == UInt8 {
        var foreign: ASCII.Code?
        for unit in units {
            let code = try ASCII.Code(Byte(bitPattern: unit))
            if foreign == nil, !isTokenCharacter(code) { foreign = code }
        }
        return foreign
    }

    static func isWhitespace(_ byte: Byte) -> Bool {
        byte == ASCII.Code.space.byte
            || byte == ASCII.Code.htab.byte
            || byte == ASCII.Code.lf.byte
            || byte == ASCII.Code.cr.byte
    }

    static func trimmingWhitespace(_ bytes: ArraySlice<Byte>) -> ArraySlice<Byte> {
        var trimmed = bytes.drop(while: isWhitespace)
        while let last = trimmed.last, isWhitespace(last) {
            trimmed = trimmed.dropLast()
        }
        return trimmed
    }

    static func divided(
        _ bytes: ArraySlice<Byte>,
        at separator: ASCII.Code
    ) -> (head: ArraySlice<Byte>, tail: ArraySlice<Byte>) {
        let head = bytes.prefix { $0 != separator.byte }
        return (head, bytes.dropFirst(head.count).dropFirst())
    }

    static func nextSegment(of remaining: inout ArraySlice<Byte>?) -> ArraySlice<Byte>? {
        guard let bytes = remaining else { return nil }
        var isQuoted = false
        var isEscaped = false
        let segment = bytes.prefix { byte in
            if isEscaped {
                isEscaped = false
            } else if isQuoted, byte == ASCII.Code.reverseSolidus.byte {
                isEscaped = true
            } else if byte == ASCII.Code.quotationMark.byte {
                isQuoted = !isQuoted
            } else if !isQuoted, byte == ASCII.Code.semicolon.byte {
                return false
            }
            return true
        }
        let rest = bytes.dropFirst(segment.count)
        remaining = rest.isEmpty ? nil : rest.dropFirst()
        return segment
    }

    static func quotedContent(_ bytes: ArraySlice<Byte>) -> [Byte]? {
        let mark = ASCII.Code.quotationMark.byte
        guard bytes.count >= 2, bytes.first == mark, bytes.last == mark else { return nil }
        var isEscaped = false
        return bytes.dropFirst().dropLast().filter { byte in
            guard !isEscaped, byte == ASCII.Code.reverseSolidus.byte else {
                isEscaped = false
                return true
            }
            isEscaped = true
            return false
        }
    }

    @inlinable
    static func isASCII<Units: Swift::Sequence>(_ units: Units) -> Bool where Units.Element == UInt8 {
        units.allSatisfy { $0 < 0x80 }
    }

    @inlinable
    static func text<Bytes: Swift::Collection>(_ bytes: Bytes) -> String where Bytes.Element == Byte {
        String(decoding: bytes, as: UTF8.self)
    }
}
