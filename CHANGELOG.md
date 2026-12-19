# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-19

First stable release under the bare-swift stability policy (docs/stability.md). The public API is unchanged from 0.1.0.

### Changed
- `LinkHeader.Error` is documented as non-frozen: later minor releases may add cases, so `switch` statements over it should include a `default:` case.
- CI now checks API stability against the latest tag on every pull request.
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.1.0] — 2026-05-11

### Added
- RFC 8288 `Link:` header parser (`LinkHeader.parse(_:)`).
- Serializer for round-trips (`LinkHeader.serialize(_:)`).
- `Link` / `Parameter` / `Parameter.Value` value types — Sendable, Equatable, Hashable.
- Convenience accessors `Link.rel` and `Link.title` (RFC 8288 §3.4.1 extended-form preference).
- RFC 8187 extended values (`name*=charset'lang'pct-encoded`) parse + serialize.
- Typed `LinkHeader.Error` for header / target / quoted-string / extended-value malformedness.
- 32 tests across 6 suites; strict-concurrency clean.
