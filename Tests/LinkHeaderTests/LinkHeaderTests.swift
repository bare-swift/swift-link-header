// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import LinkHeader

@Suite("Parse — single link")
struct ParseSingleTests {
    @Test("bare target, no params")
    func bareTarget() throws {
        let links = try LinkHeader.parse("<https://example.com/>")
        #expect(links.count == 1)
        #expect(links[0].target == "https://example.com/")
        #expect(links[0].parameters.isEmpty)
    }

    @Test("rel=token")
    func relToken() throws {
        let links = try LinkHeader.parse("<https://example.com/page/2>; rel=next")
        #expect(links.count == 1)
        #expect(links[0].rel == "next")
        if case .token(let v) = links[0].parameters[0].value {
            #expect(v == "next")
        } else {
            Issue.record("expected token")
        }
    }

    @Test("rel=quoted")
    func relQuoted() throws {
        let links = try LinkHeader.parse("<https://example.com/>; rel=\"next\"")
        #expect(links[0].rel == "next")
        if case .quoted = links[0].parameters[0].value {} else {
            Issue.record("expected quoted")
        }
    }

    @Test("multiple parameters")
    func multipleParams() throws {
        let links = try LinkHeader.parse(
            "<https://example.com/>; rel=\"next\"; title=\"Next page\"; type=\"text/html\""
        )
        #expect(links[0].parameters.count == 3)
        #expect(links[0].rel == "next")
        #expect(links[0].title == "Next page")
        #expect(links[0].firstParameter(named: "type")?.stringValue == "text/html")
    }

    @Test("quoted value with backslash escape")
    func quotedEscapes() throws {
        let links = try LinkHeader.parse(#"<x>; title="a \"q\" b""#)
        #expect(links[0].title == #"a "q" b"#)
    }

    @Test("OWS around separators")
    func ows() throws {
        let links = try LinkHeader.parse("   <x>  ;  rel=\"next\"  ")
        #expect(links.count == 1)
        #expect(links[0].rel == "next")
    }

    @Test("bare parameter (no value)")
    func bareParam() throws {
        let links = try LinkHeader.parse("<x>; anchor")
        #expect(links[0].parameters[0].name == "anchor")
        if case .token(let v) = links[0].parameters[0].value {
            #expect(v == "")
        }
    }

    @Test("token chars (special)")
    func tokenSpecialChars() throws {
        let links = try LinkHeader.parse("<x>; hreflang=en-US")
        #expect(links[0].firstParameter(named: "hreflang")?.stringValue == "en-US")
    }
}

@Suite("Parse — multiple links")
struct ParseMultipleTests {
    @Test("two links")
    func twoLinks() throws {
        let links = try LinkHeader.parse(
            "<https://example.com/p/1>; rel=\"prev\", <https://example.com/p/3>; rel=\"next\""
        )
        #expect(links.count == 2)
        #expect(links[0].target == "https://example.com/p/1")
        #expect(links[0].rel == "prev")
        #expect(links[1].target == "https://example.com/p/3")
        #expect(links[1].rel == "next")
    }

    @Test("three links with mixed params")
    func threeLinks() throws {
        let s = "<a>; rel=\"first\", <b>; rel=\"prev\"; title=\"Back\", <c>; rel=\"next\""
        let links = try LinkHeader.parse(s)
        #expect(links.count == 3)
        #expect(links[0].rel == "first")
        #expect(links[1].rel == "prev")
        #expect(links[1].title == "Back")
        #expect(links[2].rel == "next")
    }

    @Test("trailing comma tolerated")
    func trailingComma() throws {
        let links = try LinkHeader.parse("<a>; rel=\"next\",")
        #expect(links.count == 1)
    }

    @Test("empty input")
    func emptyInput() throws {
        let links = try LinkHeader.parse("")
        #expect(links.isEmpty)
    }

    @Test("whitespace-only input")
    func whitespaceOnly() throws {
        let links = try LinkHeader.parse("   \t  ")
        #expect(links.isEmpty)
    }

    @Test("commas in quoted-string don't split links")
    func commaInsideQuoted() throws {
        let links = try LinkHeader.parse(#"<x>; title="hello, world"; rel="next""#)
        #expect(links.count == 1)
        #expect(links[0].title == "hello, world")
    }
}

@Suite("Parse — extended values (RFC 8187)")
struct ParseExtendedTests {
    @Test("title* with UTF-8 charset")
    func titleStar() throws {
        let links = try LinkHeader.parse(
            "<x>; title*=UTF-8'en'%c2%a3%20and%20%e2%82%ac%20rates"
        )
        let p = links[0].firstParameter(named: "title")
        #expect(p != nil)
        if case .extended(let charset, let lang, let v) = p!.value {
            #expect(charset == "UTF-8")
            #expect(lang == "en")
            #expect(v == "£ and € rates")
        } else {
            Issue.record("expected extended")
        }
    }

    @Test("ext-value with empty language")
    func extEmptyLang() throws {
        let links = try LinkHeader.parse("<x>; foo*=UTF-8''bar")
        if case .extended(_, let lang, let v) = links[0].parameters[0].value {
            #expect(lang == nil)
            #expect(v == "bar")
        } else {
            Issue.record("expected extended")
        }
    }

    @Test("title* convenience prefers extended form")
    func titlePrefersExtended() throws {
        let links = try LinkHeader.parse(
            #"<x>; title="fallback"; title*=UTF-8''real"#
        )
        #expect(links[0].title == "real")
    }

    @Test("ext-value malformed (missing both quotes)")
    func extMalformed() {
        #expect(throws: LinkHeaderError.self) {
            _ = try LinkHeader.parse("<x>; foo*=garbage")
        }
    }

    @Test("ext-value percent-decode malformed")
    func extBadPercent() {
        #expect(throws: LinkHeaderError.self) {
            _ = try LinkHeader.parse("<x>; foo*=UTF-8''ab%zz")
        }
    }
}

@Suite("Parse — errors")
struct ParseErrorTests {
    @Test("missing target angle brackets")
    func missingTarget() {
        #expect(throws: LinkHeaderError.self) {
            _ = try LinkHeader.parse("https://example.com/; rel=next")
        }
    }

    @Test("unterminated target")
    func unterminatedTarget() {
        #expect(throws: LinkHeaderError.self) {
            _ = try LinkHeader.parse("<https://example.com/; rel=next")
        }
    }

    @Test("unterminated quoted-string")
    func unterminatedQuoted() {
        #expect(throws: LinkHeaderError.self) {
            _ = try LinkHeader.parse(#"<x>; title="oops"#)
        }
    }

    @Test("garbage between links")
    func garbageBetween() {
        #expect(throws: LinkHeaderError.self) {
            _ = try LinkHeader.parse("<x> garbage <y>")
        }
    }
}

@Suite("Serialize")
struct SerializeTests {
    @Test("single link round-trip")
    func singleRoundTrip() throws {
        let original = "<https://example.com/>; rel=\"next\""
        let parsed = try LinkHeader.parse(original)
        let out = LinkHeader.serialize(parsed)
        #expect(out == "<https://example.com/>; rel=\"next\"")
    }

    @Test("multi-link round-trip")
    func multiRoundTrip() throws {
        let original = "<a>; rel=\"prev\", <b>; rel=\"next\""
        let parsed = try LinkHeader.parse(original)
        let out = LinkHeader.serialize(parsed)
        #expect(out == "<a>; rel=\"prev\", <b>; rel=\"next\"")
    }

    @Test("escaping backslash and quote")
    func escaping() {
        let link = LinkHeader.Link(target: "x", parameters: [
            .init(name: "title", value: .quoted(#"a "b" \c"#))
        ])
        #expect(link.serialized() == #"<x>; title="a \"b\" \\c""#)
    }

    @Test("ext-value serialization with percent-encoding")
    func extSerialization() {
        let link = LinkHeader.Link(target: "x", parameters: [
            .init(name: "title", value: .extended(charset: "UTF-8", language: "en", value: "€"))
        ])
        #expect(link.serialized() == "<x>; title*=UTF-8'en'%E2%82%AC")
    }

    @Test("ext-value serialization without language")
    func extNoLang() {
        let link = LinkHeader.Link(target: "x", parameters: [
            .init(name: "v", value: .extended(charset: "UTF-8", language: nil, value: "ok"))
        ])
        #expect(link.serialized() == "<x>; v*=UTF-8''ok")
    }

    @Test("empty links list")
    func emptyList() {
        #expect(LinkHeader.serialize([]) == "")
    }

    @Test("token preserved as token")
    func tokenPreserved() {
        let link = LinkHeader.Link(target: "x", parameters: [
            .init(name: "rel", value: .token("next"))
        ])
        #expect(link.serialized() == "<x>; rel=next")
    }
}

@Suite("Real-world fixtures")
struct FixtureTests {
    @Test("GitHub pagination header")
    func githubPagination() throws {
        let s = #"<https://api.github.com/repositories/1/issues?page=2>; rel="next", <https://api.github.com/repositories/1/issues?page=10>; rel="last""#
        let links = try LinkHeader.parse(s)
        #expect(links.count == 2)
        #expect(links[0].rel == "next")
        #expect(links[1].rel == "last")
    }

    @Test("preload with type and as")
    func preload() throws {
        let s = #"</style.css>; rel="preload"; as="style", </app.js>; rel="preload"; as="script""#
        let links = try LinkHeader.parse(s)
        #expect(links[0].firstParameter(named: "as")?.stringValue == "style")
        #expect(links[1].firstParameter(named: "as")?.stringValue == "script")
    }
}
