# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.1.0] — 2026-05-11

### Added
- RFC 8288 `Link:` header parser (`LinkHeader.parse(_:)`).
- Serializer for round-trips (`LinkHeader.serialize(_:)`).
- `Link` / `Parameter` / `Parameter.Value` value types — Sendable, Equatable, Hashable.
- Convenience accessors `Link.rel` and `Link.title` (RFC 8288 §3.4.1 extended-form preference).
- RFC 8187 extended values (`name*=charset'lang'pct-encoded`) parse + serialize.
- Typed `LinkHeader.Error` for header / target / quoted-string / extended-value malformedness.
- 32 tests across 6 suites; strict-concurrency clean.
