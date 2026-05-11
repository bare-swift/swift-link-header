// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension LinkHeader {
    /// A single parsed `Link:` entry — target URI plus an ordered list of
    /// parameters. Order is preserved so round-trips through
    /// ``LinkHeader/serialize(_:)`` are stable.
    public struct Link: Sendable, Equatable, Hashable {
        public var target: String
        public var parameters: [Parameter]

        public init(target: String, parameters: [Parameter] = []) {
            self.target = target
            self.parameters = parameters
        }

        /// Returns the first parameter whose name is a case-insensitive match.
        public func firstParameter(named name: String) -> Parameter? {
            for p in parameters where p.name.lowercased() == name.lowercased() {
                return p
            }
            return nil
        }

        /// Convenience: the `rel` parameter's string value, if present.
        public var rel: String? {
            firstParameter(named: "rel")?.stringValue
        }

        /// Convenience: the `title` parameter's string value, if present.
        /// When both `title` and `title*` are supplied, the extended-value
        /// form wins (per RFC 8288 §3.4.1).
        public var title: String? {
            var fallback: String? = nil
            for p in parameters where p.name.lowercased() == "title" {
                if case .extended = p.value { return p.stringValue }
                if fallback == nil { fallback = p.stringValue }
            }
            return fallback
        }

        public func serialized() -> String {
            var out = "<\(target)>"
            for p in parameters {
                out.append("; ")
                out.append(p.serialized())
            }
            return out
        }
    }
}
