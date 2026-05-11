// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension LinkHeader {
    /// A single link parameter — `name=value`, `name="quoted"`, or the
    /// RFC 8187 extended form `name*=charset'lang'pct-encoded`.
    public struct Parameter: Sendable, Equatable, Hashable {
        public var name: String
        public var value: Value

        public init(name: String, value: Value) {
            self.name = name
            self.value = value
        }

        /// Parameter value variants. `token` and `quoted` differ only in
        /// serialization form; `extended` carries a charset and optional
        /// language tag per RFC 8187.
        public enum Value: Sendable, Equatable, Hashable {
            case token(String)
            case quoted(String)
            case extended(charset: String, language: String?, value: String)
        }

        /// Returns the parameter's string content for token and quoted values.
        /// Returns the raw (already-decoded) value for extended values without
        /// re-applying percent-encoding.
        public var stringValue: String {
            switch value {
            case .token(let s), .quoted(let s): return s
            case .extended(_, _, let v): return v
            }
        }

        public func serialized() -> String {
            switch value {
            case .token(let s):
                return "\(name)=\(s)"
            case .quoted(let s):
                return "\(name)=\"\(escapeQuoted(s))\""
            case .extended(let charset, let language, let v):
                let lang = language ?? ""
                return "\(name)*=\(charset)'\(lang)'\(percentEncodeExtended(v))"
            }
        }
    }
}

// Escape `\` and `"` inside a quoted-string per RFC 7230 §3.2.6.
@usableFromInline
func escapeQuoted(_ s: String) -> String {
    var out = ""
    out.reserveCapacity(s.utf8.count)
    for scalar in s.unicodeScalars {
        if scalar == "\\" || scalar == "\"" {
            out.unicodeScalars.append("\\")
        }
        out.unicodeScalars.append(scalar)
    }
    return out
}

// Percent-encode for RFC 8187 ext-value: keep attr-char (ALPHA / DIGIT /
// "!#$&+-.^_`|~"), percent-encode everything else byte-wise (UTF-8).
@usableFromInline
func percentEncodeExtended(_ s: String) -> String {
    var out = ""
    for byte in s.utf8 {
        if isAttrChar(byte) {
            out.unicodeScalars.append(Unicode.Scalar(byte))
        } else {
            out.append("%")
            out.append(hexNibble(byte >> 4))
            out.append(hexNibble(byte & 0x0F))
        }
    }
    return out
}

@usableFromInline
func isAttrChar(_ b: UInt8) -> Bool {
    switch b {
    case 0x30...0x39, 0x41...0x5A, 0x61...0x7A: return true
    case 0x21, 0x23, 0x24, 0x26, 0x2B, 0x2D, 0x2E, 0x5E, 0x5F, 0x60, 0x7C, 0x7E:
        return true
    default: return false
    }
}

@usableFromInline
func hexNibble(_ n: UInt8) -> Character {
    let v = n & 0x0F
    return Character(Unicode.Scalar(v < 10 ? 0x30 &+ v : 0x41 &+ (v &- 10)))
}
