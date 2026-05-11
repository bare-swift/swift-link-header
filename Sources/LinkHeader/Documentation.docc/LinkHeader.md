# ``LinkHeader``

RFC 8288 `Link:` header parsing and serialization — Sendable, Foundation-free.

## Overview

`LinkHeader` parses HTTP `Link` field-values into an ordered list of `Link`
entries, each carrying a target URI and a list of parameters (token,
quoted-string, or RFC 8187 extended values). The serializer produces a
round-trippable form for in-place transformation.

```swift
import LinkHeader

let header = #"<https://api.example.com/?page=2>; rel="next""#
let links = try LinkHeader.parse(header)
print(links[0].rel ?? "")       // "next"
print(links[0].target)          // "https://api.example.com/?page=2"

let out = LinkHeader.serialize(links)
```

RFC 8187 extended values are decoded with their declared charset (UTF-8 in
practice). The convenience `Link.title` prefers the extended form when both
`title` and `title*` are present, matching RFC 8288 § 3.4.1.

URI resolution and link-relation registry validation are out of scope for
v0.1 — feed already-resolved target URIs in, or use swift-uri.

## Topics

### Top-level API

- ``LinkHeader/parse(_:)``
- ``LinkHeader/serialize(_:)``

### Value types

- ``LinkHeader/Link``
- ``LinkHeader/Parameter``
- ``LinkHeader/Parameter/Value``

### Errors

- ``LinkHeaderError``
