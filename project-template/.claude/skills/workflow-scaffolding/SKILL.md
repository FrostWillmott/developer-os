---
name: workflow-scaffolding
description: Set up verification tooling for a new client-server project — linters,
  formatters, type checkers, tests with thresholds, pre-commit, Makefile, CI, containers,
  and the repository settings audits look for (branch protection, first green run).
when_to_use: starting a new project, scaffold tooling, add pre-commit hooks, new repository
  setup, project lacks linter or type checker, missing Makefile or CI configuration,
  enable branch protection, first push to GitHub
---

# Scaffold project verification tooling

When a repo lacks verification infrastructure, set it up before feature work. Ask before
adding anything heavy. Infer specifics from the stack — don't cargo-cult the template if
the project already has conventions: find the existing mechanism first (its Makefile,
its CI, its linter config) and extend it, never shadow it with a second one.

## Enforcement hierarchy (strongest first)

Branch protection > CI > pre-commit hooks > `make check` > rules in `.claude/rules/` > prose

Push every rule as high as it goes. A check that only exists in CLAUDE.md prose will
eventually be skipped; a CI check that isn't *required* on `main` is advisory.

## Steps

The template already ships the files; the steps are what to fill in and verify.

1. **Backend toolchain** — `ruff.toml` (standalone, `select` not `extend-select`,
   `target-version` explicit) and `pyproject.toml` with `mypy` strict and the test
   options are in the template. If the repo already configures ruff (`[tool.ruff]`
   in `pyproject.toml`, `.ruff.toml`), extend that instead — a new `ruff.toml`
   silently overrides it (see `inherited-codebases.md`):
   ```toml
   [tool.mypy]
   strict = true

   [tool.pytest.ini_options]
   asyncio_mode = "auto"
   addopts = "--cov=app --cov-fail-under=70"   # start where the first real suite lands
   ```
   Fill in `[project] name`, add runtime dependencies with `uv add`. The first
   `make install` creates `uv.lock` — commit it; CI installs with `uv sync --locked`.

   Every tool a Makefile target invokes through `uv run` goes in
   `[dependency-groups] dev` — ruff included. `uv run` falls back to PATH, so an
   undeclared tool works on the machine that has it globally and dies in CI with
   `Failed to spawn: <tool>`. Pin the linter to the exact version
   `.pre-commit-config.yaml` uses, so the hook and `make lint` cannot disagree.
   Pin uv once, as `[tool.uv] required-version`, and let CI read it
   (`version-file: pyproject.toml`) instead of restating the number.

2. **Frontend toolchain** — the template ships no `frontend/`; the Makefile, CI and
   pre-commit have the frontend half ready and dormant (no-ops without
   `frontend/package.json`, commented jobs and hooks). When the project needs one:
   `npm create vite@latest frontend -- --template vue-ts`, then add ESLint 9 with
   `eslint-plugin-vue`, Prettier, `vue-tsc`, Vitest + `@vue/test-utils` with a coverage
   threshold in `vite.config.ts`. The `package.json` scripts the Makefile calls are
   `lint`, `format`, `format:check`, `typecheck`, `test`, `test:coverage`, `build` —
   keep those names. Then uncomment the `frontend` CI job, the `frontend-lint`
   pre-commit hook and the npm/docker Dependabot entries, and copy `frontend-vue.md`
   into `.claude/rules/`. For React use `--template react-ts` and skip that module.

   Pin Node once: `.nvmrc` in the **repo root** (so `nvm install` works from
   where the user already is), the same floor in `engines`, and
   `engine-strict=true` in `frontend/.npmrc` so `npm ci` refuses an old Node up
   front instead of failing later inside eslint or vitest. Check the floor
   against the lockfile, not the latest major — a transitive dependency can
   require a specific patch, and `engine-strict` enforces dependencies' ranges
   too.

3. **Pre-commit** — `.pre-commit-config.yaml` ships ruff, mypy, gitleaks, private-key
   and large-file checks, and a commented frontend lint hook scoped to `frontend/`.
   Run `pre-commit autoupdate` (then re-align the `ruff==` pin in `pyproject.toml`),
   then `make install-hooks`. Tests stay in CI, not in pre-commit.

4. **Makefile** — `make check` must cover every surface (backend + frontend);
   `make audit` runs `uv audit` + `npm audit` (needs uv >= 0.12); `make up` starts the
   compose stack; `make ci` is exactly what GitHub Actions runs. Frontend and compose
   targets are no-ops until those files exist, so the Makefile never needs editing
   for a backend-only project. Tell the user to run `make install && make install-hooks`
   once.

5. **Containers** — `Dockerfile` and `docker-compose.yml` are in the template with base
   images pinned by digest. Refresh digests when bumping a tag (command in the
   Dockerfile's header). The Python minor lives in `.python-version`; the image tag
   follows it. `make docker-build` must pass before the first push; CI runs it. A
   frontend image (`frontend/Dockerfile`, nginx serving the Vite build and proxying
   `/api`) is added with step 2.

6. **Configuration contract** — `.env.example` is the template; make the Settings class
   match it field for field, and add the env-contract test (`config-hygiene.md`). Do
   this before the first feature: retrofitting it is what config audits penalise.
   `make env` turns `.env.example` into `.env` with generated secrets — never a
   shared default password.

7. **CI** — `.github/workflows/ci.yml` runs `backend`, `audit` and `docker` jobs
   (`frontend` commented until step 2) with `permissions: contents: read`,
   `concurrency` keyed on the ref with `cancel-in-progress: true`, `timeout-minutes`
   on every job (the default is six hours), and actions pinned by SHA. When bumping an
   action, pin the new SHA and keep the version in the trailing comment:
   `git ls-remote --tags https://github.com/<owner>/<action> | grep 'v<X.Y.Z>'`.
   If tests need Postgres, uncomment the `services:` block. `.github/dependabot.yml`
   refreshes those SHA pins, image digests and the lockfiles weekly, grouped — it
   maintains the pins, the `audit` job is still the gate.

   `ci-pipeline.md` is the binding module; the four mistakes worth naming here,
   because each shipped from a real project and each survived a local `make check`:
   - **No `hashFiles()` in a job-level `if`.** It reads the workspace, which does
     not exist when job-level expressions are evaluated, so GitHub rejects the
     whole file: the run ends in 0s with no jobs, no logs, and a plain `failure`
     in `gh run list`. Do not guard a job on a file the repo contains anyway.
   - **Each job calls a target its own setup satisfies.** A Python-only job must
     not call `make check` when that target also runs `frontend-check`; give it
     `make lint format typecheck test`, or add Node and `npm ci`.
   - **Steps call project commands** (`make audit`, `make frontend-check`), not
     hand-copied command lists that drift as the Makefile grows.
   - **One source per version**: `node-version-file: .nvmrc` in every job,
     `version-file: pyproject.toml` for uv. Never a literal version beside a
     file that already states it.

   Lint before pushing — YAML parsing does not catch any of the above:
   ```bash
   actionlint .github/workflows/*.yml     # brew install actionlint
   ```

8. **Repository settings (GitHub)** — files can't do these; do them right after the
   first push, they are what a CI/CD audit scores first:
   - Push the scaffold *before* feature code, then **confirm the run is green by
     command** — `gh run watch "$(gh run list -L1 --json databaseId --jq
     '.[0].databaseId')" --exit-status` — and check that every expected job name
     appears in `gh run view --json jobs --jq '.jobs[].name'`. A job missing from
     the run counts as failed, not passed; an unobserved pipeline counts as no
     pipeline. Do not record a green run as a deliverable without this output:
     that claim went unchecked in one project for 33 consecutive failed runs.
   - Branch protection cannot require a status check that has never reported, so
     the confirmed run above has to come first.
   - A ruleset on `main` (Settings → Rules → Rulesets, or `gh api`): require the
     status checks `backend`, `audit`, `docker` (and `frontend` once it exists);
     require PRs (self-merge is fine for a solo repo); block force-push; restrict
     deletions. Turn on Dependabot alerts, secret scanning with push protection
     and CodeQL default setup under Settings → Advanced Security.
   - Leave Issues enabled (auditors read them for intent); add `SECURITY.md`
     contact.

9. **Documentation files** — fill the TODOs in `AGENTS.md` and `README.md` (the
   required sections from `documentation.md`), start `DECISIONS.md` with the stack
   choice, and commit.

## Path-scoped rules

After copying rule modules into `.claude/rules/`, add `paths:` frontmatter to modules
that only apply to part of the codebase — e.g. `frontend-vue.md` scoped to
`frontend/**`, `transactional-web.md` left global (it covers the whole request path).
