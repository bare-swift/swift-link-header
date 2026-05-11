// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// RFC 8288 `Link` header primitives — parse, model, and serialize hypermedia
/// links carried in HTTP responses.
///
/// `LinkHeader` is Sendable, Foundation-free, and uses typed throws. It does
/// not resolve relative URIs (out of scope) or apply RFC 5987 percent-decoding
/// to extended-value targets beyond ASCII pass-through; downstream code is
/// expected to feed already-decoded URI references in or use swift-uri.
public enum LinkHeader {}
