# swift-link-header

RFC 8288 `Link:` header parser and serializer — Sendable, Foundation-free, typed throws.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/bare-swift/swift-link-header.git", from: "0.1.0")
```

Then depend on the `LinkHeader` product:

```swift
.product(name: "LinkHeader", package: "swift-link-header")
```

## Usage

```swift
import LinkHeader

let header = #"<https://api.example.com/?page=2>; rel="next"; title*=UTF-8'en'Page%202"#

let links = try LinkHeader.parse(header)
for link in links {
    print(link.target)   // "https://api.example.com/?page=2"
    print(link.rel ?? "") // "next"
    print(link.title ?? "") // "Page 2"
}

let out = LinkHeader.serialize([
    LinkHeader.Link(target: "/page/3", parameters: [
        .init(name: "rel", value: .quoted("next"))
    ])
])
// "</page/3>; rel=\"next\""
```

## Scope

- RFC 8288 `Link` header field-value parsing and serialization
- Multiple `,`-separated links with `;`-separated parameters
- Token, quoted-string (with backslash escapes), and RFC 8187 extended values
- Convenience accessors for `rel` and `title` (extended-form preferred)

Out of scope for v0.1:

- URI resolution against a base — feed already-resolved targets in, or use swift-uri
- Link relation type registry validation
- IDNA / non-ASCII host handling inside targets

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-link-header/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
