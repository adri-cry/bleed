# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [0.1.1] - 2026-12-31

### Changed
- `bleed fix` and leak advice now recommend compacting at subtask boundaries or when context nears the model window (~60–70%), instead of a fixed 40K-token / 20–30-turn rule that is too early for large-window models.
- `-free` / `:free` models are priced at zero in the equivalent-API cost estimate.

## [0.1.0] - 2026-12-31

### Added
- Prebuilt release binaries for Linux (x86_64, arm64) and macOS Apple Silicon, with `SHA256SUMS`.
- One-line installer (`install.sh`) with checksum verification.
- `bleed --version` / `-V`.
- GitHub Actions CI (check, test, lint, build) and tag-driven release workflow.
- Tests for empty/malformed agent transcripts, `/api/rescan`, unknown routes, and version/help output.

### Fixed
- OpenCode turn counts now ignore assistant messages without token usage, matching the turn waterfall in `bleed inspect`.
- Malformed Antigravity `PLANNER_RESPONSE` lines without token fields are skipped instead of creating phantom turns.

### Changed
- Upgraded to Blood v0.0.28 (pinned in `package.blood`).

## [0.0.1] - 2026-12-25

- Initial release: OpenCode, Claude Code, Codex CLI, and Antigravity readers; `scan`, `leaks`, `inspect`, `fix`, `json`, and `serve` Studio UI.
