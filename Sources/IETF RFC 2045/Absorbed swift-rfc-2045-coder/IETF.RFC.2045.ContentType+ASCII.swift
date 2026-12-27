#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2045`.ContentType: ASCII.Parseable {}

    extension IETF.RFC.`2045`.ContentType: ASCII.Serializable,
        Binary.Serializable
    {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.ContentType,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            write(value, into: &buffer) { ASCII.Code($0) }
        }

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.ContentType,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            write(value, into: &buffer) { Byte(bitPattern: $0) }
        }

        static func canonical(_ value: IETF.RFC.`2045`.ContentType) -> [Byte] {
            var buffer: [Byte] = []
            write(value, into: &buffer) { Byte(bitPattern: $0) }
            return buffer
        }

        @inlinable
        static func write<Buffer: RangeReplaceableCollection>(
            _ value: IETF.RFC.`2045`.ContentType,
            into buffer: inout Buffer,
            _ element: (UInt8) -> Buffer.Element
        ) {
            buffer.reserveCapacity(buffer.count &+ capacity(of: value))

            for unit in value.type.description.utf8 { buffer.append(element(unit)) }
            buffer.append(element(ASCII.Code.solidus.underlying))
            for unit in value.subtype.description.utf8 { buffer.append(element(unit)) }

            forEachParameter(of: value) { name, parameterValue in
                write(name: name, value: parameterValue, into: &buffer, element)
            }
        }

        @usableFromInline
        static func capacity(of value: IETF.RFC.`2045`.ContentType) -> Int {
            var capacity = value.type.description.utf8.count &+ 1 &+ value.subtype.description.utf8.count
            for (name, parameterValue) in value.parameters {
                capacity &+= 5 &+ name.description.utf8.count &+ 2 &* parameterValue.utf8.count
            }
            return capacity
        }

        @inlinable
        static func forEachParameter(
            of value: IETF.RFC.`2045`.ContentType,
            _ body: (IETF.RFC.`2045`.Parameter.Name, String) -> Void
        ) {
            guard value.parameters.count > 1 else {
                for (name, parameterValue) in value.parameters { body(name, parameterValue) }
                return
            }
            for (name, parameterValue) in value.parameters.sorted(by: { $0.key < $1.key }) {
                body(name, parameterValue)
            }
        }

        @inlinable
        static func write<Buffer: RangeReplaceableCollection>(
            name: IETF.RFC.`2045`.Parameter.Name,
            value: String,
            into buffer: inout Buffer,
            _ element: (UInt8) -> Buffer.Element
        ) {
            buffer.append(element(ASCII.Code.semicolon.underlying))
            buffer.append(element(ASCII.Code.space.underlying))
            for unit in name.description.utf8 { buffer.append(element(unit)) }
            buffer.append(element(ASCII.Code.equalsSign.underlying))

            guard IETF.RFC.`2045`.Grammar.requiresQuoting(value) else {
                for unit in value.utf8 { buffer.append(element(unit)) }
                return
            }

            buffer.append(element(ASCII.Code.quotationMark.underlying))
            for unit in value.utf8 {
                if unit == ASCII.Code.quotationMark.underlying
                    || unit == ASCII.Code.reverseSolidus.underlying
                {
                    buffer.append(element(ASCII.Code.reverseSolidus.underlying))
                }
                buffer.append(element(unit))
            }
            buffer.append(element(ASCII.Code.quotationMark.underlying))
        }
    }

    extension IETF.RFC.`2045`.ContentType: Swift::RawRepresentable {

        public var rawValue: String {
            var result = ""
            result.reserveCapacity(IETF.RFC.`2045`.ContentType.capacity(of: self))
            result += type.description
            result += "/"
            result += subtype.description
            IETF.RFC.`2045`.ContentType.forEachParameter(of: self) { name, value in
                result += "; "
                result += name.description
                result += "="
                guard IETF.RFC.`2045`.Grammar.requiresQuoting(value) else {
                    result += value
                    return
                }
                result += "\""
                for character in value {
                    if character == "\"" || character == "\\" {
                        result += "\\"
                    }
                    result.append(character)
                }
                result += "\""
            }
            return result
        }

        public init?(rawValue: String) {
            do throws(Error) {
                try self.init(rawValue)
            } catch {
                return nil
            }
        }
    }

    extension IETF.RFC.`2045`.ContentType: CustomStringConvertible {

        public var description: String {
            rawValue
        }
    }

    extension IETF.RFC.`2045`.ContentType {

        public var headerValue: String {
            rawValue
        }
    }

    extension [Byte] {

        public init(_ contentType: IETF.RFC.`2045`.ContentType) {
            self = IETF.RFC.`2045`.ContentType.canonical(contentType)
        }

        public init(_ contentType: IETF.RFC.`2045`.ContentType.Type) {
            self = [Byte]("Content-Type".utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif
