#!/usr/bin/env bash
# Symlink every skill in ./skills/* into ~/.agents/skills and ~/.claude/skills
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="${HOME}/.agents/skills"
CLAUDE_DIR="${HOME}/.claude/skills"

mkdir -p "$AGENTS_DIR" "$CLAUDE_DIR"

for skill_path in "$REPO_ROOT"/skills/*; do
  [ -d "$skill_path" ] || continue
  skill_name="$(basename "$skill_path")"
  ln -sfn "$skill_path" "$AGENTS_DIR/$skill_name"
  ln -sfn "$AGENTS_DIR/$skill_name" "$CLAUDE_DIR/$skill_name"
  echo "Linked $skill_name -> $AGENTS_DIR/$skill_name (and $CLAUDE_DIR/$skill_name)"
done
