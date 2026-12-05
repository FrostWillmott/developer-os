#!/usr/bin/env bash
# Smoke-test new-project.sh against throwaway targets.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# The template ships exactly the modules in rules-library/ (including _LEVELS).
lib="$(find "$ROOT/rules-library" -maxdepth 1 -name '*.md' -exec basename {} \; | sort)"
template="$(find "$ROOT/project-template/.claude/rules" -maxdepth 1 -name '*.md' -exec basename {} \; | sort)"
[[ "$lib" == "$template" ]] || fail "template .claude/rules differs from rules-library/"

# Every catalog module (all but _LEVELS) is listed in the README module table.
while IFS= read -r module; do
  grep -q "^| \`$module.md\` |" "$ROOT/README.md" || fail "$module.md missing from README module table"
done <<<"$(find "$ROOT/rules-library" -maxdepth 1 -name '*.md' ! -name '_LEVELS.md' -exec basename {} .md \; | sort)"

# Fresh target: template copied wholesale, no placeholder.
fresh="$WORK/fresh"
"$ROOT/new-project.sh" "$fresh" >/dev/null
[[ -f "$fresh/ruff.toml" ]] || fail "fresh target has no ruff.toml"
[[ -f "$fresh/Makefile" ]] || fail "fresh target has no Makefile"
[[ -d "$fresh/.git" ]] || fail "fresh target is not a git repo"
[[ ! -e "$fresh/.claude/rules/_PUT_MODULES_HERE.txt" ]] || fail "placeholder still present"
rules="$(find "$fresh/.claude/rules" -type f -exec basename {} \; | sort | tr '\n' ' ')"
[[ "$rules" == "$(echo "$lib" | tr '\n' ' ')" ]] || fail "unexpected rules: $rules"

# Target that already configures ruff in pyproject.toml gets no ruff.toml.
inherited="$WORK/inherited"
mkdir -p "$inherited"
printf '[tool.ruff]\nline-length = 100\n' >"$inherited/pyproject.toml"
"$ROOT/new-project.sh" "$inherited" >/dev/null 2>&1
[[ ! -e "$inherited/ruff.toml" ]] || fail "ruff.toml added next to [tool.ruff]"

# Re-running never overwrites an existing file.
echo "local edit" >"$fresh/CLAUDE.md"
"$ROOT/new-project.sh" "$fresh" >/dev/null 2>&1
[[ "$(cat "$fresh/CLAUDE.md")" == "local edit" ]] || fail "re-run overwrote CLAUDE.md"

# A user-owned placeholder is preserved on both the first and later runs.
protected="$WORK/protected"
placeholder="$protected/.claude/rules/_PUT_MODULES_HERE.txt"
mkdir -p "$(dirname "$placeholder")"
printf 'user-owned placeholder\n' >"$placeholder"
"$ROOT/new-project.sh" "$protected" >/dev/null 2>&1
[[ "$(cat "$placeholder")" == "user-owned placeholder" ]] || fail "first run removed user-owned placeholder"
"$ROOT/new-project.sh" "$protected" >/dev/null 2>&1
[[ "$(cat "$placeholder")" == "user-owned placeholder" ]] || fail "re-run removed user-owned placeholder"

echo "smoke test passed"
