---
name: verify
description: Build, launch and drive the running stack end to end to observe a change at its
  real surface (browser, HTTP, logs, database rows). Use before committing a change to
  application code; not for docs- or tests-only diffs. TODO — fill in this project's
  ports, seed data, flows and gotchas; the structure below is the recipe.
---

Verification is runtime observation: run the stack, drive the affected flow,
capture what you see. Do not run `make check` here; CI proves that. Record each
full run as `docs/verification-<date>.md` in the report format below, so the
next run starts from a known-good recipe instead of rediscovering it.

<!--
  This file is a skeleton. Fill every TODO the first time the stack runs end to
  end, and keep it current: the moment a port, a seed account or a flow changes,
  this file changes in the same commit. A verify skill that lies is worse than
  none — the agent will trust it.
-->

## Launch

TODO: the exact commands from clean checkout to a healthy stack, and how long
"healthy" takes. Remap host ports with a compose override kept outside the tree
(`mktemp -d`) when the defaults collide with other projects on the machine.

```bash
make env                                   # .env with generated secrets, no-op if present
make up                                    # or docker compose with a ports override
for i in $(seq 90); do curl -sf localhost:8000/api/health >/dev/null && break; sleep 1; done  # macOS has no `timeout`
```

TODO: what exists once the health check answers (migrations applied? seed
users? demo data?), the URLs of every surface (app, API, admin, stubs), the
seed credentials by variable name (`SEED_*` in `.env`, never the values), and
how to tear down to an empty state (`docker compose down -v`).

## Handles

How to reach each surface and manipulate state without waiting:

- **Browser**: TODO — which tabs, which origins, what "in sync" means and how
  to prove no reload happened (`performance.getEntriesByType("navigation").length === 1`).
- **HTTP**: TODO — a cookie-jar login and the endpoints worth calling by hand,
  with the status codes that distinguish success from each expected failure.
- **Database / time**: TODO — the `psql` one-liner through the db container,
  and which rows to edit to simulate "later" instead of waiting (expiries,
  deadlines, scheduled jobs).
- **External stubs**: TODO — how to make a payment / email / webhook stub
  approve, decline or hang, and how to resolve a hung one.

## Flows worth driving

TODO: one numbered flow per README "State" row that has a runtime surface.
Each names the surface to observe and the exact expected outcome (a status
code, a row count, a UI state), so PASS/FAIL is not a judgment call.

1. TODO
2. TODO

Finish with the logs (`docker compose logs <services>`) and look for tracebacks.

## Gotchas

TODO: everything that cost time on a previous run and is not a bug in the app —
tool throttling in background tabs, a shell with the wrong Node on PATH, browser
automation dropping key events, a `wait` that hangs on a background listener.
Check the gotcha before recording a finding.

## Report

Verdict is one of **PASS** (ran it, works at its surface), **FAIL** (ran it,
does not, or claim and diff disagree), **BLOCKED** (could not reach an
observable state; say where), **SKIP** (no runtime surface). Steps are things
done to the running app with the captured output; at least one step is a probe
off the happy path (wrong method, double submit, stale state, two sessions at
once). Findings list everything that made you pause, not only bugs. When in
doubt, FAIL.
