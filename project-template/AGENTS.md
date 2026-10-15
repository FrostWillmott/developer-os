# AGENTS.md
Guidance for any coding agent working in this repository. `CLAUDE.md` includes
this file and adds Claude Code specifics; other agents read this file directly.

<!--
  Keep this file under ~200 lines. It holds what THIS repo needs every session:
  stack, commands, key decisions. Reusable conventions live in .claude/rules/*.md.
  Fill every TODO; delete the HTML comments as you go.
-->

## Where the rest lives
- Conventions: `.claude/rules/*.md`. Claude Code loads them automatically; every
  other agent reads them explicitly. `_LEVELS.md` defines the MUST / MUST-UNLESS /
  PREFER tags used in each module.
  They are exact copies of [developer-os](https://github.com/FrostWillmott/developer-os)
  `rules-library/` at `TODO-commit`: change a rule there and copy it back, never
  edit a copy here.
- Skills: `.claude/skills/` (also reachable as `.agents/skills`, a symlink):
  `workflow-scaffolding` (project start), `audit-diff` (second-pass review),
  `verify` (runtime verification recipe — fill its TODOs once the stack runs).
- Decision log: `DECISIONS.md`. Spec: TODO (`docs/acceptance.md` or the issue).

## Project
<!-- One paragraph: what this is, the stack, and its purpose/status. -->
TODO: e.g. REST API for X. Backend: FastAPI on Python 3.12 (uv). Frontend: none /
Vue 3 + TypeScript (Vite, npm). Storage: PostgreSQL 17 via docker-compose.

Language: TODO — everything in the repository is English (code, commits, docs)
unless `DECISIONS.md` says otherwise.

Status: TODO — what is implemented, what `make check` covers, what is next.

## Active rule modules
<!-- The template ships the full rules-library; delete the modules that don't
     apply so only the ones you use load. documentation.md is on by default. -->
TODO: e.g. delete frontend-vue (no frontend), data-engineering,
transactional-web (no shared state). Every file left in `.claude/rules/` applies.

## Architecture
<!--
  If this project deliberately differs from an applied module, say so here in
  one line so the agent doesn't "correct" you. Project AGENTS.md overrides modules.
-->
TODO: e.g. 3-layer split (`routers/` → `services/` → DB session), NOT full Clean
Architecture. No repository layer: services call SQLAlchemy directly.

## Commands
```bash
make install   # make env + uv sync (+ npm ci when frontend/ exists)
make up        # docker compose: db + backend (+ frontend)
make check     # backend lint+format+types+tests, then frontend-check — run before finishing any task
make fix       # ruff --fix + format (+ prettier --write)
make audit     # uv audit (+ npm audit)
make ci        # check + frontend-build + audit + docker-build — exactly what GitHub Actions runs

# single test
uv run pytest tests/unit/test_example.py::test_name -v
```

## Verification matrix
`make check` covers all rows; this is for knowing which failure is yours.

| Changed | Required | Also run when |
|---|---|---|
| `app/**` | `make lint typecheck test` | migrations touched → `make test` against real DB (`make up`) |
| `frontend/**` | `make frontend-check` | build output matters → `make frontend-build` |
| `pyproject.toml`, `uv.lock`, `frontend/package*.json` | `make audit` | — |
| `Dockerfile*`, `docker-compose.yml` | `make docker-build` | — |
| `.env.example` or the Settings class | `make test` (the env-contract test) | — |
| TODO: project-specific rows | | |

## Key design decisions
<!-- Full log lives in DECISIONS.md (see documentation.md); keep this as a short pointer, not a duplicate. -->
See [`DECISIONS.md`](DECISIONS.md) for the full, dated log.

## Git
- Agent use is not hidden: session links and tool references in commit messages
  are fine when they help a reader. Skip co-author trailers.
- Small, frequent commits with real timestamps, not a day of work in one commit.
- A push is not done until the pushed commit has a green run confirmed by
  command, and a job missing from the run counts as failed. Commands, the
  failure modes and why local checks prove nothing: `.claude/rules/ci-pipeline.md`.
