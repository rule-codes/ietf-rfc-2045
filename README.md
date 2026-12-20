# ietf-rfc-2045

Use this package when you need to read, build or write the MIME header values of RFC 2045: a `Content-Type` with its parameters, a `Content-Transfer-Encoding`, a `MIME-Version`, or a charset name. Start from `IETF.RFC.`2045`.ContentType`, and from `IETF.RFC.`2045`.ContentTransferEncoding`, `IETF.RFC.`2045`.MIMEVersion` or `IETF.RFC.`2045`.Charset` for those fields alone. For multipart bodies and boundaries, use ietf-rfc-2046. To convert a content type to and from the RFC 9110 media type, use ietf-rfc-2045.

## Laws

- A content type holds its type and subtype as an RFC 6838 media type (`mediaType`), stored lowercase, so `TEXT/HTML` and `text/html` give equal values. Its parameters are held apart, keyed by RFC 2045 parameter name.
- Parameter names keep the spelling they were given but compare, hash and sort case-insensitively, so `BOUNDARY=abc` is found under `IETF.RFC.`2045`.Parameter.Name.boundary`.
- Parameter values are kept and compared exactly as given. `text/plain; charset=utf-8` is therefore not equal to `IETF.RFC.`2045`.ContentType.textPlainUTF8`, whose value is `UTF-8`.
- A charset name is stored uppercase and compares case-insensitively, so `utf-8` reads back as `UTF-8`.
- `IETF.RFC.`2045`.ContentType.charset` is nil both when there is no charset parameter and when its value is not a valid charset name.
- `IETF.RFC.`2045`.ContentType.init(_:)` trims whitespace around the type, subtype, parameter names and values. A parameter value is a token or a quoted string. Quoted pairs are unescaped, and a semicolon inside quotes does not end the parameter. Empty segments, such as a trailing semicolon, are skipped. A parameter without an equals sign, or with an empty unquoted value, is refused.
- `IETF.RFC.`2045`.ContentType.init(type:subtype:parameters:)` validates the type and subtype as RFC 6838 names and each parameter value as ASCII. `init(_:parameters:)` takes an RFC 6838 media type and moves its parameters into the content type's own.
- A transfer encoding name is read case-insensitively, ignoring surrounding spaces and tabs. Only `7bit`, `8bit`, `binary`, `quoted-printable` and `base64` are accepted.
- `IETF.RFC.`2045`.ContentTransferEncoding.isEncoded` and `IETF.RFC.`2045`.ContentTransferEncoding.isBinarySafe` are both true for `base64` and `quoted-printable` only. `binary` is not binary safe, because it does not survive a seven-bit transport.
- A MIME version is a major and a minor number with an optional comment, read from text such as `1.0 (produced by MetaSend Vx.x)`. The comment keeps its quoted pairs, and two versions compare by their numbers alone. A comment with a CR, an LF, a non-ASCII byte or unbalanced parentheses is refused, so it can't inject a header line. `IETF.RFC.`5322`.Header.init(_:)` makes the `MIME-Version` field from a version; RFC 5322's message does not write one by itself.
- `IETF.RFC.`2045`.ContentType.rawValue` writes `type/subtype`, then each parameter as `; name=value` in case-insensitive name order. A value that is empty or not a token is quoted, with quotation marks and backslashes escaped. Reading that text back gives an equal value.
- The wire coders read only what belongs to the value and leave the rest of the input, such as a trailing CRLF. `IETF.RFC.`2045`.ContentType.Coder` stops before a malformed parameter and leaves it unread instead of failing. When a coder fails, the input is restored to where it started.
- With `IETF RFC 2045 Foundation Integration`, a charset, parameter name or transfer encoding encodes as its text form. A content type encodes as an object with `type`, `subtype` and a `parameters` dictionary keyed by name. Decoding validates the same way the initializers do.
