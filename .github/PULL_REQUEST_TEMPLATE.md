## What and why

<!-- One or two sentences. Link the issue if there is one. -->

## How it was verified

<!-- Paste the commands you ran and their result. "Should work" is not evidence. -->

- [ ] `make lint` (ruff check + ruff format --check)
- [ ] `make typecheck` (mypy)
- [ ] `make test` (pytest)
- [ ] `make check` (`omniagi check` and `omniagi docs --check`)
- [ ] `make build`
- [ ] `git status --short` is empty after the checks

## Checklist

- [ ] New behaviour has a test, and the test fails without the change.
- [ ] Registry changes were made in `registry/harness.json`, not in generated markdown.
- [ ] Constitution changes have an ADR in `docs/adr/` and a refreshed `memory/manifest.json`.
- [ ] `CHANGELOG.md` has an entry under *Unreleased* if users would notice the change.
