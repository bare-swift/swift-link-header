// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension LinkHeader {
    /// Parses an RFC 8288 `Link` header field-value into an ordered list of
    /// ``LinkHeader/Link`` entries. Multiple comma-separated links and
    /// `;`-separated parameters are supported. Parameter names are preserved
    /// in their original case; whitespace around `=`, `;`, and `,` is folded
    /// per RFC 7230 BWS/OWS rules.
    public static func parse(_ input: String) throws(Error) -> [Link] {
        var s = Substring(input)
        skipOWS(&s)
        if s.isEmpty { return [] }

        var links: [Link] = []
        while true {
            let link = try parseOne(&s, source: input)
            links.append(link)
            skipOWS(&s)
            if s.isEmpty { break }
            guard s.first == "," else {
                throw .malformedHeader(input)
            }
            s = s.dropFirst()
            skipOWS(&s)
            if s.isEmpty {
                // Trailing comma is tolerated by RFC 7230 #rule but produces no entry.
                break
            }
        }
        return links
    }

    private static func parseOne(_ s: inout Substring, source: String) throws(Error) -> Link {
        guard s.first == "<" else { throw .missingTarget }
        s = s.dropFirst()
        guard let close = s.firstIndex(of: ">") else { throw .missingTarget }
        let target = String(s[s.startIndex..<close])
        s = s[s.index(after: close)...]

        var params: [Parameter] = []
        while true {
            skipOWS(&s)
            if s.isEmpty || s.first == "," { break }
            guard s.first == ";" else { throw .malformedHeader(source) }
            s = s.dropFirst()
            skipOWS(&s)
            if s.isEmpty || s.first == "," || s.first == ";" {
                // Empty parameter slot (";;" or trailing ";") is tolerated.
                continue
            }
            let p = try parseParameter(&s, source: source)
            params.append(p)
        }
        return Link(target: target, parameters: params)
    }

    private static func parseParameter(_ s: inout Substring, source: String) throws(Error) -> Parameter {
        // name: token, possibly suffixed by "*" for ext-value form.
        var name = ""
        while let c = s.first, isTokenChar(c) {
            name.append(c)
            s = s.dropFirst()
        }
        var isExtended = false
        if s.first == "*" {
            isExtended = true
            s = s.dropFirst()
        }
        guard !name.isEmpty else { throw .malformedHeader(source) }

        skipBWS(&s)
        if s.first != "=" {
            // Bare parameter (no value) — represent as empty token.
            return Parameter(name: name, value: .token(""))
        }
        s = s.dropFirst()
        skipBWS(&s)

        if isExtended {
            let v = try parseExtValue(&s, source: source)
            return Parameter(name: name, value: v)
        }
        if s.first == "\"" {
            let q = try parseQuotedString(&s)
            return Parameter(name: name, value: .quoted(q))
        }
        var tok = ""
        while let c = s.first, isTokenChar(c) {
            tok.append(c)
            s = s.dropFirst()
        }
        return Parameter(name: name, value: .token(tok))
    }

    private static func parseQuotedString(_ s: inout Substring) throws(Error) -> String {
        s = s.dropFirst()  // consume opening "
        var out = ""
        while let c = s.first {
            s = s.dropFirst()
            if c == "\"" { return out }
            if c == "\\" {
                guard let next = s.first else { throw .unterminatedQuotedString }
                out.append(next)
                s = s.dropFirst()
                continue
            }
            out.append(c)
        }
        throw .unterminatedQuotedString
    }

    // RFC 8187 ext-value = charset "'" [ language ] "'" value-chars
    private static func parseExtValue(_ s: inout Substring, source: String) throws(Error) -> Parameter.Value {
        guard let firstQuote = s.firstIndex(of: "'") else {
            throw .malformedExtendedValue(source)
        }
        let charset = String(s[s.startIndex..<firstQuote])
        s = s[s.index(after: firstQuote)...]
        guard let secondQuote = s.firstIndex(of: "'") else {
            throw .malformedExtendedValue(source)
        }
        let lang = String(s[s.startIndex..<secondQuote])
        s = s[s.index(after: secondQuote)...]

        var raw = ""
        while let c = s.first {
            if c == "," || c == ";" || c == " " || c == "\t" { break }
            raw.append(c)
            s = s.dropFirst()
        }
        let decoded = try percentDecode(raw, source: source)
        return .extended(charset: charset, language: lang.isEmpty ? nil : lang, value: decoded)
    }

    private static func percentDecode(_ s: String, source: String) throws(Error) -> String {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(s.utf8.count)
        var it = s.utf8.makeIterator()
        while let b = it.next() {
            if b == 0x25 {  // '%'
                guard let h = it.next(), let l = it.next(),
                      let hv = hexDigit(h), let lv = hexDigit(l) else {
                    throw .malformedExtendedValue(source)
                }
                bytes.append((hv << 4) | lv)
            } else {
                bytes.append(b)
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    private static func hexDigit(_ b: UInt8) -> UInt8? {
        switch b {
        case 0x30...0x39: return b &- 0x30
        case 0x41...0x46: return b &- 0x41 &+ 10
        case 0x61...0x66: return b &- 0x61 &+ 10
        default: return nil
        }
    }

    // MARK: - Whitespace helpers

    private static func skipOWS(_ s: inout Substring) {
        while let c = s.first, c == " " || c == "\t" {
            s = s.dropFirst()
        }
    }

    private static func skipBWS(_ s: inout Substring) {
        skipOWS(&s)
    }

    private static func isTokenChar(_ c: Character) -> Bool {
        guard let v = c.asciiValue else { return false }
        // RFC 7230 tchar — excluding "*" so callers can detect ext-value suffix.
        switch v {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A:
            return true
        case 0x21, 0x23, 0x24, 0x25, 0x26, 0x27,
             0x2B, 0x2D, 0x2E, 0x5E, 0x5F, 0x60, 0x7C, 0x7E:
            return true
        default:
            return false
        }
    }
}

