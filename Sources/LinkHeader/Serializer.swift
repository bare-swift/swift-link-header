// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension LinkHeader {
    /// Joins multiple links with `", "` per RFC 8288 §3.
    public static func serialize(_ links: [Link]) -> String {
        var out = ""
        var first = true
        for l in links {
            if !first { out.append(", ") }
            out.append(l.serialized())
            first = false
        }
        return out
    }
}
