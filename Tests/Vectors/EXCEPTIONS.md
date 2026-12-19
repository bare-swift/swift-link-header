# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file records how the tests differ from upstream.

## Source: none

swift-link-header is a native bare-swift package. It implements the RFC 8288 `Link` header (with RFC 8187 extended values) directly, not by translating a Rust crate, so there are no upstream test vectors to port.

For stability criterion S1 (`docs/stability.md`), the test suite under `Tests/` stands in for upstream vectors. It covers the spec's grammar, the examples the spec gives, and the error cases. Features listed under "Out of scope" in the README have no tests because they aren't implemented.
