# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/). Before 1.0, minor versions may
contain breaking changes.

This file covers releases of the project. The harness also keeps its own
append-only operational log in [`memory/CHANGELOG.md`](memory/CHANGELOG.md),
which `omniagi check` audits; that one records changes to the harness state,
not releases.

## [Unreleased]

## [0.1.0] - not yet tagged

First versioned release. Everything below exists on `main` and is exercised by
CI; nothing here has been used in production or by anyone other than the
author.

### What works

- `omniagi` CLI (Python 3.10–3.13, standard library only at runtime) with
  `check`, `route`, `hash`, `docs`, `extend`, `memory`, `watch` and `seats`.
- `registry/harness.json` as the single source of truth for agents, tools,
  engine seats and routing rules, validated by a JSON Schema and by
  referential-integrity checks.
- `omniagi check`: 19 named, read-only checks (registry, constitution, links,
  hash manifest, memory expiry and hygiene, generated docs, seat evidence age,
  seat credential probe). CI fails if it modifies the working tree.
- Generated markdown tables, with `omniagi docs --check` failing when they are
  stale.
- Keyword-weighted task routing with a confidence score and an escalation
  ladder (`omniagi route --explain`).
- Self-extension protocol (`omniagi extend`) that writes a tool spec, registers
  it, regenerates docs and verifies by read-back; `--demo` runs it in a
  temporary copy.
- Allowlisted, timeout-bounded shell tool with no shell interpolation, and a
  path-traversal guard for file arguments.
- Watchdog (`omniagi watch`) with example systemd and launchd units.
- 233 tests passing (1 opt-in live test skipped), about 92% line coverage.

### Experimental

- Reference adapter for OpenAI-compatible chat endpoints
  (`omniagi/adapters.py`). It is tested only against a local stub server; it
  has not been run against a real provider in CI, and seat engine names are
  display names that may not match a provider's model IDs.
- The engine-seat ranking in `harnesses/TOP10_AGENTIC_MOE.md` is a curated list
  taken from a model catalog and third-party reports. This project has not
  benchmarked any of the models.

### Added in this release cycle (repository hygiene)

- `SECURITY.md`, `.env.example`, `CHANGELOG.md`, issue and pull request
  templates, `Makefile`, `.editorconfig`.
- CI: locked installs from `uv.lock`, `ruff format --check`, a build job that
  smoke-tests the installed wheel, a full-history `gitleaks` scan, CodeQL, and
  Dependabot for uv, GitHub Actions and pre-commit.
- gitleaks pre-commit hook; pre-commit hook versions aligned with the lockfile.

### Changed

- Version set to 0.1.0 and classifier to Alpha (was 1.0.0 / Beta, which
  overstated maturity).
- `omniagi check` no longer reports cloud seats as "reachable" when it only saw
  an API-key variable; it now says a credential is configured and that no
  endpoint was contacted.
- Package metadata uses an SPDX license expression.
- `ENHANCED_PROMPT.md` moved to `docs/history/origin-prompt.md`, labelled as a
  historical record.
- Ran `ruff format` across the codebase (no behaviour change).

### Removed

- `requirements.txt` and `requirements-dev.txt` (`pyproject.toml` and
  `uv.lock` replace them).
- `.github/workflows/hello.yml`, a one-off CI debugging probe.

[Unreleased]: https://github.com/kaiclean/omniagi-world-model/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/kaiclean/omniagi-world-model/releases/tag/v0.1.0
