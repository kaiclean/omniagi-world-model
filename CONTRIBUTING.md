# Contributing to the OmniAGI world model

The harness has exactly one rule that matters: **every claim must be
machine-checkable**. If you add a capability, add the check that proves it
works, and make CI fail when it stops working.

## Setup

With [uv](https://docs.astral.sh/uv/) (what CI uses, installs the exact
versions in `uv.lock`):

```bash
make install            # uv sync --locked --extra dev
uvx pre-commit install --hook-type pre-commit --hook-type pre-push   # optional, recommended
```

Without uv, plain pip works too (unpinned versions):

```bash
python3 -m pip install -e ".[dev]"
```

The harness itself has **no runtime dependencies** — it runs on the standard
library so a fresh checkout can be verified anywhere.

## The one command you need

```bash
omniagi check          # read-only verification of the whole harness
```

`omniagi check` is idempotent and never writes to your working tree. If it
leaves a dirty diff, that is a bug.

## Golden rules

1. **`registry/harness.json` is the single source of truth.** Tools, agents,
   engine seats and routing rules live there and nowhere else.
2. **Never hand-edit a generated markdown block.** Anything between
   `<!-- omniagi:generated:start ... -->` and the matching `end` marker is a
   build artifact. Edit the registry, then run `omniagi docs`.
3. **Never simulate success.** A tool that cannot do its job must raise or exit
   non-zero. Returning `"Error: ..."` as a value is how a broken tool passed CI
   for weeks.
4. **Never add a second master.** Specialists are subordinate subroutines.
   `omniagi check` enforces this structurally and there is a negative test that
   proves the enforcement actually fails.

## Adding a tool

Use the protocol rather than editing files by hand:

```bash
omniagi extend my_new_tool --purpose "what it does" --script omniagi/my_new_tool.py
```

That writes the spec, registers it, regenerates every derived table, verifies by
read-back and appends a deduplicated changelog line. The long-form walkthrough is
in `docs/tutorial-add-a-tool.md`.

## Changing the constitution

Constitutional changes need an ADR in `docs/adr/`. Record *why*, not just what —
a rule whose rationale is lost gets deleted by the next person who finds it
inconvenient. After changing any constitution file, refresh the hash manifest:

```bash
omniagi hash --write-manifest
```

## Changing engine seats

Every seat needs provenance: `source`, `benchmark`, `measured_on`, `verified_on`
and a `confidence` tier (`verified` = we ran it, `cited` = someone else measured
it, `estimated` = vendor claim or inference). `omniagi check` warns when the
evidence goes stale.

## Before you push

```bash
make lint                # ruff check + ruff format --check
make typecheck           # mypy
make test                # pytest with coverage
make check               # omniagi check + omniagi docs --check
make build               # sdist + wheel
git status --short       # must be empty
```

`make all` runs the first five in order. CI runs the same commands (tests on
Ubuntu and macOS across Python 3.10–3.13), plus a wheel smoke test, a
`gitleaks` history scan, `pip-audit` and CodeQL.

## Changelog and releases

User-visible changes get a line under *Unreleased* in
[CHANGELOG.md](CHANGELOG.md). To release: move those lines under a new version
heading, bump `version` in `pyproject.toml` and `omniagi/__init__.py`, merge,
then tag `vX.Y.Z` on `main` and publish a GitHub release with the same notes.

## Reporting bugs and security issues

Use the issue templates for bugs and feature requests. Security problems go
through private reporting; see [SECURITY.md](SECURITY.md).
