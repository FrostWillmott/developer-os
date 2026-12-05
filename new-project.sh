#!/usr/bin/env bash
# Roll out project-template/ into a new (or existing) repo. Safe to re-run:
# never overwrites files already in the target.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/project-template"

usage() {
  cat <<'EOF'
Usage: ./new-project.sh <target-dir>

  <target-dir>   Directory to roll the template into (created if missing).
                 The template ships the full .claude/rules/ catalog; delete
                 the rule modules that don't apply to the new project.
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

if [[ "$1" == "-h" || "$1" == "--help" ]]; then
  if [[ $# -ne 1 ]]; then
    usage
    exit 2
  fi
  usage
  exit 0
fi

if [[ $# -ne 1 ]]; then
  usage
  exit 2
fi

if [[ "$1" == -* ]]; then
  usage
  exit 2
fi

TARGET_DIR="$1"
mkdir -p "$TARGET_DIR"

# Copy project-template/. into TARGET_DIR without clobbering existing files.
# Skip editor/tool junk that isn't part of the template proper.
while IFS= read -r -d '' src; do
  rel="${src#"$TEMPLATE_DIR"/}"
  dest="$TARGET_DIR/$rel"
  if [[ -e "$dest" || -L "$dest" ]]; then
    echo "warning: $rel already exists in target — skipping" >&2
    continue
  fi
  # A new ruff.toml would silently override an existing ruff config rather
  # than add to it — see rules-library/inherited-codebases.md.
  if [[ "$rel" == "ruff.toml" ]] && { [[ -e "$TARGET_DIR/.ruff.toml" || -L "$TARGET_DIR/.ruff.toml" ]] ||
      grep -qs '^\[tool\.ruff' "$TARGET_DIR/pyproject.toml"; }; then
    echo "warning: target already configures ruff — skipping ruff.toml" >&2
    continue
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
done < <(find "$TEMPLATE_DIR" -type f \
  -not -name ".DS_Store" \
  -not -path "*/.ruff_cache/*" \
  -not -path "*/.mypy_cache/*" \
  -not -path "*/__pycache__/*" \
  -print0)

# .agents/skills is a symlink in the template (find -type f skips it): recreate
# it so agents other than Claude Code find the skills at the conventional path.
if [[ ! -e "$TARGET_DIR/.agents/skills" && ! -L "$TARGET_DIR/.agents/skills" ]]; then
  mkdir -p "$TARGET_DIR/.agents"
  ln -s ../.claude/skills "$TARGET_DIR/.agents/skills"
fi

if [[ ! -d "$TARGET_DIR/.git" ]]; then
  git -C "$TARGET_DIR" init -q
fi

cat <<EOF

Done. Next steps in $TARGET_DIR:
  1. Fill in the TODOs in AGENTS.md (project, architecture, commands) and
     pyproject.toml ([project] name, dependencies via \`uv add\`); delete the
     .claude/rules/*.md modules that don't apply. The starter GET /health route
     and test make backend CI and Docker runnable before feature implementation.
  2. cd $TARGET_DIR && make install && make install-hooks   # creates uv.lock — commit it
  3. Review .github/workflows/ci.yml (Postgres service block, frontend job) and
     .claude/settings.json (permissions.allow/deny) for this project.
  4. Push the scaffold before feature code and confirm the run is green by command;
     then the ruleset on main — /workflow-scaffolding, step 8.
EOF
