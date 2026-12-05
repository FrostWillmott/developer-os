# Developer OS

**A modular rule library and project template for agentic development.**

A single source of truth for AI agent rules and project scaffolding: canonical
rule modules tagged by enforcement level, plus a starter kit that wires them
into a new repo's `.claude/` config, CI, and pre-commit.

---

## The rule-level model

Every convention in this system is tagged with one of three levels. The level tells
the AI agent how much latitude it has — no guessing from tone:

| Level | Meaning | Example |
|---|---|---|
| `[MUST]` | Non-negotiable. Never relaxed for convenience. | "No blocking call inside `async def` without offloading." |
| `[MUST-UNLESS]` | The default is mandatory, but a documented technical reason permits a local deviation. | Strict typing — default on, `# type: ignore[arg-type] # reason` allowed. |
| `[PREFER]` | The agent follows by default; project context may override. | "Prefer `pathlib` over `os.path`." |

**When project `CLAUDE.md` conflicts with a `[PREFER]` rule, the project wins.**
When it conflicts with a `[MUST]`, the agent surfaces the conflict rather than
quietly following either.

See [`rules-library/_LEVELS.md`](rules-library/_LEVELS.md) for the full definition.

---

## Quick start

```bash
./new-project.sh <target-dir>
```

Copies the project skeleton (`project-template/`), including the full rule
catalog under `.claude/rules/`, into a new or existing repo. It does not accept a
module list; remove the rule files that don't apply. Existing files are never
overwritten, so it is safe to re-run.

```bash
./new-project.sh my-project
```

The starter includes a `GET /health` endpoint and test, giving backend CI and the
Dockerfile valid entry points before feature implementation. Fill in the TODOs in
the generated `AGENTS.md`, remove unused `.claude/rules/*.md` files, then run
`make install` to create `uv.lock` before pushing the scaffold.

---

## Structure

```
developer-os/
├── new-project.sh           ← roll the template + full rule catalog into a repo
├── Makefile                 ← make check: this repo's own lint + smoke test (CI runs it)
├── scripts/smoke-test.sh    ← exercises new-project.sh against throwaway targets
├── docs/
│   └── harness-guide.md     ← how to build an effective AI harness
├── project-template/        ← starter kit copied into new repos
│   ├── AGENTS.md            ← project-level agent guidance for any agent (TODOs to fill)
│   ├── CLAUDE.md            ← @AGENTS.md + Claude Code specifics (rules, subagents, hooks)
│   ├── .claude/             ← rules/, skills/ (scaffolding, audit-diff, verify),
│   │                           agents/ (scout, test-runner, doc-updater), hooks/, settings.json
│   ├── .agents/skills       ← symlink to .claude/skills for other agents
│   ├── .github/             ← CI (backend / audit / docker jobs, SHA-pinned, least privilege) + Dependabot
│   ├── Makefile             ← make install / check / fix / audit / up / ci
│   ├── pyproject.toml       ← mypy strict, pytest + coverage threshold, uv floor, dev tools
│   ├── ruff.toml            ← standalone linter config
│   ├── .pre-commit-config.yaml  ← ruff, mypy, gitleaks, private-key / large-file checks
│   ├── Dockerfile, docker-compose.yml  ← digest-pinned images, secrets from .env only
│   ├── .env.example         ← configuration contract; `make env` fills the secrets
│   └── DECISIONS.md         ← append-only decision log
└── rules-library/           ← canonical rule modules
    ├── _LEVELS.md           ← the rule-level model
    └── *.md                 ← one module per concern
```

---

## Rule modules

The template ships every module. Keep only the modules the project needs by
deleting the rest from its `.claude/rules/` directory; absent file = rule not applied.

| Module | When to apply |
|---|---|
| `python-core.md` | Every Python project |
| `backend-fastapi.md` | FastAPI + async SQLAlchemy services |
| `testing.md` | Any project with pytest |
| `ai-engineering.md` | Projects integrating LLMs |
| `postgresql-pgvector.md` | Projects using pgvector |
| `data-engineering.md` | Pipeline / ETL projects |
| `clean-architecture.md` | Full layered architecture (opt-in only) |
| `documentation.md` | Every project — keep `README.md` and `DECISIONS.md` current |
| `config-hygiene.md` | Services that read configuration from the environment |
| `ci-pipeline.md` | Any repo with a CI workflow — a pushed commit is confirmed green by command |
| `transactional-web.md` | Multi-user apps on shared state: concurrency, idempotency, outbox, live updates |
| `frontend-vue.md` | A Vue 3 + TypeScript frontend |
| `inherited-codebases.md` | Forks, vendored or legacy code — conventions set by someone else |
| `workflow-scaffolding.md` | Pointer to the `workflow-scaffolding` Skill in the template |

Modules support `paths:` YAML frontmatter to load only when the agent works with
matching files. See [`docs/harness-guide.md`](docs/harness-guide.md) for details.

---

## Philosophy and deeper dive

The [`docs/harness-guide.md`](docs/harness-guide.md) covers:

- **Enforcement hierarchy** — CI > pre-commit > Claude Code hooks > rules > prose
- **Context layers** — static context, path-scoped rules, on-demand Skills
- **Dual-review protocol** — why a second, independent pass catches what a single pass misses
- **Provider-agnostic design** — rules work regardless of which model generates the code
- **Token economics** — where to put each kind of content so you don't pay for it every session

---

## Stack (what the rules assume)

- **Language:** Python 3.12+
- **Framework:** FastAPI; Vue 3 + TypeScript for a frontend (`frontend-vue.md`)
- **DB:** PostgreSQL + pgvector
- **Tooling:** uv, ruff, mypy, pytest, Docker

---

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License

MIT — see [`LICENSE`](LICENSE).
