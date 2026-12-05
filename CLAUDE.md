# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

This repo is a "Developer OS" — a single source of truth for AI agent rules and project scaffolding for Python projects. It is not a runnable application and has no services. `make check` is the verify command (shellcheck, actionlint, and a smoke test of `new-project.sh`); CI runs it on every PR.

Two deliverables:
- **`rules-library/`** — canonical rule modules for Claude Code. Each `.md` file is a self-contained convention set for a specific concern (Python, FastAPI, testing, etc.). Rule levels (`[MUST]`, `[MUST-UNLESS]`, `[PREFER]`) are defined in `_LEVELS.md`.
- **`project-template/`** — a starter kit to copy into a new repo: `AGENTS.md` (primary agent file; `CLAUDE.md` includes it and adds Claude Code specifics), `.claude/` with rules scaffold, skills, subagents and hooks, `Makefile`, `pyproject.toml`, `ruff.toml`, `.pre-commit-config.yaml`, CI + Dependabot, `Dockerfile` + `docker-compose.yml`.

## How to use this repo

**Starting a new project:**
Run `./new-project.sh <dir>` from this repo. It copies the full rule catalog into
`.claude/rules/`; remove modules that don't apply, then fill in the generated
`AGENTS.md`: project description, architecture, commands, and verification matrix.
The starter `GET /health` endpoint and test give backend CI and Docker valid entry
points before feature implementation.

**Adding or editing a rule module:**
- Edit or add a file under `rules-library/`. Keep each file focused on one concern.
- Tag every rule with `[MUST]`, `[MUST-UNLESS]`, or `[PREFER]` as defined in `_LEVELS.md`.
- The `workflow-scaffolding.md` module is meta — it governs how to set up tooling on project start, not ongoing conventions.

## Rule module index

Canonical list lives in [`README.md`](README.md), "Rule modules" section — don't duplicate it here.

## Git

- Agent use is not hidden: session links and tool references in commit messages are fine when they help a reader. Skip co-author trailers.
- Personal tool files go in `.git/info/exclude`, not `.gitignore`.
