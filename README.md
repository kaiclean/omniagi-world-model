# OmniAGI harness

[![CI](https://github.com/kaiclean/omniagi-world-model/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/kaiclean/omniagi-world-model/actions/workflows/ci.yml)
[![CodeQL](https://github.com/kaiclean/omniagi-world-model/actions/workflows/codeql.yml/badge.svg?branch=main)](https://github.com/kaiclean/omniagi-world-model/actions/workflows/codeql.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Python 3.10–3.13](https://img.shields.io/badge/python-3.10%E2%80%933.13-blue.svg)

A small, self-verifying harness for LLM agents: one JSON registry describes the
agents, tools and model seats; a Python CLI checks that the code, the docs and
the registry still agree, and fails CI when they don't.

**Why:** agent setups tend to live in prose (`AGENTS.md`, tool lists, routing
notes) that nobody checks, so they drift and quietly start lying. Here every
rule that matters is a named check function with a test that proves the check
fails when the rule is broken.

> **About the name.** "OmniAGI" is the name of the single coordinating agent
> persona the harness is built around. This project does **not** implement,
> approach or claim artificial general intelligence, and it does not train or
> host any model. It is configuration, validation and routing code.

## Status and limits

Version **0.1.0, alpha**. One author, no known users, not used in production.

| Works today (tested in CI) | Experimental | Not included |
|---|---|---|
| `omniagi check`: 19 read-only checks over the registry, constitution files, links, hashes, memory and generated docs | Reference adapter for OpenAI-compatible endpoints: tested only against a local stub server, never against a real provider in CI | Running or calling models by default: with no API key, nothing makes a network call |
| Generated markdown tables with a staleness check | The ranking of the ten engine seats: curated from a model catalog and third-party reports, **not benchmarked here** | An agent loop that plans and acts on its own. The workflows are written specs for an agent to follow, not code that runs one |
| Keyword-weighted routing with confidence and an escalation ladder | Watchdog service units for systemd and launchd: parsed by tests, not deployed anywhere by this repo | A sandbox. The shell allowlist reduces mistakes; it is not a security boundary |
| Self-extension: register a new tool, regenerate docs, verify by read-back | | |
| Allowlisted shell tool, path-traversal guard, SHA-256 hash manifest | | |

Known gaps:

- Routing is keyword scoring, not semantic understanding. `"fix the failing
  test"` routes to `coder` with confidence 0.33, below the threshold, so it
  starts at the cheapest seat (see the output below).
- Seat `engine` values are display names (e.g. `Qwen3.5-397B-A17B`), sent
  as-is as the `model` field. A real provider will probably need its own model
  IDs mapped in.
- The seat health check without `--probe-network` only looks for an API-key variable.
  It says so ("no endpoint contacted") and never claims a seat answered.
- Tested on Linux and macOS only. Windows is untested.

## Quick start

Requires Python 3.10+ and git. From a clean clone:

```bash
git clone https://github.com/kaiclean/omniagi-world-model.git
cd omniagi-world-model
python3 -m pip install -e ".[dev]"     # or: make install   (uses uv and uv.lock)

omniagi check                          # read-only; must print RESULT: PASS
omniagi route "fix the failing test" --explain
omniagi extend --demo                  # self-extension, run in a temporary copy
```

`omniagi check` must leave `git status` clean. If it ever dirties the tree,
that is a bug.

No configuration is required. Optional environment variables are listed in
[.env.example](.env.example).

### Example output

Real output on a machine with no API keys set (trimmed):

```text
$ omniagi check
OmniAGI harness verification
============================================================
[PASS] registry.load                          registry v1 loaded: 12 tools, 6 agents, 10 seats
[PASS] integrity.markdown_links               all relative references in 46 markdown files resolve
[PASS] integrity.hash_manifest                constitution hashes match memory/manifest.json
[PASS] constitution.single_master             exactly one master (OmniAGI); 6 subordinate specialists
[PASS] constitution.no_simulated_success      tools fail loudly; no error sentinels are returned as values
[PASS] memory.expiry_audit                    11 durable facts, none expired
...
[WARN] routing.health_probe                   no engine seat is currently reachable - model calls must report a blocker
============================================================
pass=18 warn=1 fail=0
RESULT: PASS

$ omniagi route "fix the failing test" --explain
task        : fix the failing test
specialist  : coder
seat        : qwen3.6-35b-a3b (Qwen3.6-35B-A3B)
confidence  : 0.3286
escalated   : True
rationale   : 'fix the failing test' scored 4 for coder (priority 20; signals: fix=4);
              confidence 0.3286 < 0.45 so starting at the cheapest ladder seat
candidates  :
  1. coder          score=4      priority=20   signals: fix=4
  2. critic         score=3      priority=10   signals: test=3
  3. reasoner       score=0      priority=30   signals: -
```

The warning is expected: without credentials, no seat can be called, and the
harness reports that rather than pretending.

## Commands

| Command | Purpose |
|---|---|
| `omniagi check` | Run every named check: registry, constitution, links, hashes, memory, docs. `--probe-network` also TCP-probes local endpoints; `--strict` treats warnings as failures. |
| `omniagi route <task>` | Score the task, pick a specialist and an engine seat. `--explain` shows why. |
| `omniagi hash <path>` | SHA-256 a harness file. `--write-manifest` / `--verify-manifest` for the constitution manifest. |
| `omniagi docs` | Regenerate every table derived from the registry. `--check` fails when stale. |
| `omniagi extend <tool_id>` | Run the six-step self-extension protocol. `--demo` runs it in a throwaway copy. |
| `omniagi memory` | Audit durable memory for expiry and hygiene. |
| `omniagi watch --once` | One watchdog health check; without `--once` it loops with backoff. See [deploy/](deploy/README.md). |
| `omniagi seats` | List engine seats with provenance and availability. |

The legacy `scripts/*.py` entry points still work as thin wrappers.

## How it works

```mermaid
flowchart TD
    R["registry/harness.json<br/>agents, tools, seats,<br/>routing rules, non-negotiables"]
    R --> D["docgen<br/>generated tables in TOOLS.md,<br/>WORLD_AGENTS.md, references/"]
    R --> RT["routing + health<br/>pick specialist and seat,<br/>check a seat is usable"]
    R --> I["integrity, constitution,<br/>hashing, memory<br/>checks over real files"]
    D --> S["selfcheck<br/>runs every named check, read-only"]
    RT --> S
    I --> S
    S --> C["omniagi check<br/>(CI and humans)"]
    S --> W["omniagi watch<br/>(periodic, with backoff)"]
    RT --> A["adapters (experimental)<br/>OpenAI-compatible call,<br/>raises if no seat is usable"]
```

`registry/harness.json` is the single source of truth. Every markdown table
describing that data is generated from it, and CI fails when a generated block
is stale, so the registry and the documentation cannot silently disagree.
Constitution files are hash-locked in `memory/manifest.json`; editing one
without an ADR and a manifest refresh fails `omniagi check`.

More detail: [docs/architecture.md](docs/architecture.md),
[docs/threat-model.md](docs/threat-model.md) and the
[decision records](docs/adr/README.md).

## Non-negotiables

Each is a named check function, so a CI failure names the rule that broke.

| Rule | Check |
|---|---|
| Never invent a second master. | `constitution.single_master` |
| Never simulate tool success: real read-back and exit codes only. | `constitution.no_simulated_success` |
| Missing tool → follow the tool-extension protocol. | `constitution.tool_extension_protocol` |
| Prefer the smallest patch that restores capability. | `constitution.smallest_patch` |
| Durable memory must stay current and machine-independent. | `memory.expiry_audit`, `memory.hygiene` |

## Development

```bash
make install     # uv sync --locked --extra dev
make lint        # ruff check + ruff format --check
make typecheck   # mypy
make test        # pytest with coverage (233 tests, ~92% line coverage)
make check       # omniagi check + omniagi docs --check
make build       # sdist + wheel
make all         # all of the above, in order
```

Without uv, the same tools run directly after `pip install -e ".[dev]"`:
`ruff check .`, `ruff format --check .`, `mypy`, `pytest`, `omniagi check`.

CI ([ci.yml](.github/workflows/ci.yml)) runs on every pull request and every
push to `main`:

- tests on Ubuntu and macOS across Python 3.10–3.13, installed from `uv.lock`;
- `ruff` lint and format check, `mypy`, and `pip-audit` on locked dependencies;
- a build of the sdist and wheel, then `omniagi check` from the installed wheel;
- `omniagi check`, `omniagi docs --check`, the hasher output asserted as 64 hex
  characters, the watchdog and the self-extension demo;
- a guarantee that verification did not modify the working tree;
- a `gitleaks` scan of the full git history.

CodeQL runs separately ([codeql.yml](.github/workflows/codeql.yml)) and
Dependabot keeps the lockfile, actions and pre-commit hooks current.

## Layout

```
registry/                  # harness.json (source of truth) + JSON Schema
omniagi/                   # the executable harness (zero runtime dependencies)
tests/                     # pytest: goldens, negative tests, round-trips
OmniAGI.md                 # coordinating agent identity + ownership (hash-locked)
WORLD_AGENTS.md            # constitution (named so to avoid a tool-reserved AGENTS.md)
MEMORY.md + memory/        # durable state, operational changelog, hash manifest
TOOLS.md + tools/          # tool registry (generated) + tool specs
workflows/                 # written agent procedures (hash-locked specs, not code)
harnesses/                 # the ten engine seats and their provenance
agents/                    # specialist role specs
docs/                      # architecture, threat model, ADRs, tutorial, history
deploy/                    # example systemd and launchd units for the watchdog
scripts/                   # thin wrappers over the omniagi CLI
references/                # generated evidence mirrors
```

## How this was built

The first version was generated from the prompt kept in
[docs/history/origin-prompt.md](docs/history/origin-prompt.md). Much of the
code since was written by AI coding agents working from the author's
instructions; the GitHub Copilot agent's commits are visible in the history.
The checks and tests are what make the claims in this README verifiable, so
you don't have to take them on trust.

## Contributing, security, changes

- [CONTRIBUTING.md](CONTRIBUTING.md), starting with
  [docs/tutorial-add-a-tool.md](docs/tutorial-add-a-tool.md).
  Constitutional changes require an [ADR](docs/adr/README.md).
- [SECURITY.md](SECURITY.md): report vulnerabilities privately, not as issues.
- [CHANGELOG.md](CHANGELOG.md): release notes, starting with 0.1.0.

## License

[MIT](LICENSE)
