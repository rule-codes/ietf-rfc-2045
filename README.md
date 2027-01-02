# ietf-rfc-2045

An independent implementation of IETF RFC 2045. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read, build or write the MIME header values of RFC 2045: a Content-Type with its parameters, a Content-Transfer-Encoding, or a charset name.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2045", branch: "main")`
- `.product(name: "IETF RFC 2045", package: "ietf-rfc-2045")`
- `.product(name: "IETF RFC 2045 Foundation Integration", package: "ietf-rfc-2045")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 2045` (library)
- `IETF RFC 2045 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_2045

- `IETF.RFC.2045` (enum)
- `IETF.RFC.2045.Base64` (enum)
- `IETF.RFC.2045.Charset` (struct)
- `IETF.RFC.2045.Charset.Coder` (struct)
- `IETF.RFC.2045.Charset.Coder.Failure` (typealias)
- `IETF.RFC.2045.Charset.Coder.Output` (typealias)
- `IETF.RFC.2045.Charset.Error` (enum)
- `IETF.RFC.2045.ContentTransferEncoding` (enum)
- `IETF.RFC.2045.ContentTransferEncoding.Coder` (struct)
- `IETF.RFC.2045.ContentTransferEncoding.Coder.Failure` (typealias)
- `IETF.RFC.2045.ContentTransferEncoding.Coder.Output` (typealias)
- `IETF.RFC.2045.ContentTransferEncoding.Error` (enum)
- `IETF.RFC.2045.ContentType` (struct)
- `IETF.RFC.2045.ContentType.Coder` (struct)
- `IETF.RFC.2045.ContentType.Coder.Failure` (typealias)
- `IETF.RFC.2045.ContentType.Coder.Output` (typealias)
- `IETF.RFC.2045.ContentType.Error` (enum)
- `IETF.RFC.2045.MIMEVersion` (struct)
- `IETF.RFC.2045.MIMEVersion.Error` (enum)
- `IETF.RFC.2045.Parameter` (enum)
- `IETF.RFC.2045.Parameter.Name` (struct)
- `IETF.RFC.2045.Parameter.Name.Coder` (struct)
- `IETF.RFC.2045.Parameter.Name.Coder.Failure` (typealias)
- `IETF.RFC.2045.Parameter.Name.Coder.Output` (typealias)
- `IETF.RFC.2045.Parameter.Name.Error` (enum)

## Later documents

- Does not follow RFC 2231: Section 7 extends the MIME parameter grammar with character sets, languages and continuations; ietf-rfc-2231 implements that, so this package keeps the plain RFC 2045 grammar.
- Follows RFC 6532: Section 3.5 lets new message/ types such as message/global use a content-transfer-encoding; this package ties no encoding to any media type, so nothing it does differs.
