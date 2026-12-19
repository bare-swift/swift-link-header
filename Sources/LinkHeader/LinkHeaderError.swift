// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension LinkHeader {
    /// Errors raised by ``LinkHeader/parse(_:)``.
    ///
    /// This enum is not frozen: a later minor release may add cases. Include a
    /// `default:` case when you `switch` over it.
    public enum Error: Swift.Error, Equatable, Sendable {
        /// The header value did not match the RFC 8288 grammar.
        case malformedHeader(String)
        /// A link entry was missing its angle-bracketed target URI.
        case missingTarget
        /// A quoted-string parameter value was not terminated with `"`.
        case unterminatedQuotedString
        /// An extended-value parameter (`name*=charset'lang'value`) was malformed.
        case malformedExtendedValue(String)
    }
}

public typealias LinkHeaderError = LinkHeader.Error
