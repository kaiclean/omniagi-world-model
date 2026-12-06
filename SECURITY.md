# Security policy

## Supported versions

This is an early-stage, single-maintainer project. Only the latest commit on
`main` (and the most recent tagged release, once one exists) receives fixes.

| Version | Supported |
|---|---|
| `main` / 0.1.x | yes |
| anything older | no |

## Reporting a vulnerability

Please **do not open a public issue** for a security problem.

Use GitHub's private vulnerability reporting instead:
**Security** tab → **Report a vulnerability**
(<https://github.com/kaiclean/omniagi-world-model/security/advisories/new>).

Include what you found, how to reproduce it, and what an attacker could do
with it. This is a hobby-scale project maintained by one person, so there is no
guaranteed response time; the aim is to acknowledge a report within 14 days and
to say plainly if a fix is not planned.

## What is in scope

The harness is meant to be driven by an autonomous agent that can edit this
repository and run commands, so these are treated as security bugs:

- running an executable outside the shell allowlist, or any shell
  metacharacter interpretation (`omniagi/shell.py`);
- reading or writing outside the harness root through a tool path argument;
- a check that reports `PASS` while the thing it checks is broken
  (fabricated success);
- credentials from the environment ending up in traces, logs or tracked files;
- changing a constitution file without `omniagi check` reporting hash drift.

The full threat model, including what the harness deliberately does **not**
defend against, is in [docs/threat-model.md](docs/threat-model.md).

## Out of scope

- The harness is not a sandbox. Anyone with write access to the repository, or
  a compromised CI runner, can do anything the host user can.
- Prompt injection through web content fetched by `web_search` or
  `summarize_url`. Treat that output as untrusted.
- Behaviour of third-party model providers reached through the reference
  adapter (`omniagi/adapters.py`).

## What the repository does automatically

- `gitleaks` scans the full git history on every push and pull request
  (`.github/workflows/ci.yml`, job `secrets`), and is available as a
  pre-commit hook.
- CodeQL analyses the Python code on every push, pull request and weekly
  (`.github/workflows/codeql.yml`).
- Dependabot proposes updates for the locked dev toolchain, GitHub Actions and
  pre-commit hooks (`.github/dependabot.yml`).
- `pip-audit` checks the locked dependencies in CI.
- All GitHub Actions are pinned to full commit SHAs and run with
  `contents: read` unless a job needs more.

The harness has no runtime dependencies; everything in `uv.lock` is
development tooling.
