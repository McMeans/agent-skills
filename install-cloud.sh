#!/usr/bin/env bash
# Cloud setup bootstrap for Codex Cloud, Claude Code Web, and devcontainers.
# Runs during the networked setup phase so skills and deterministic gates
# remain available even if the agent session later runs offline.
set -euo pipefail

REPO_URL="${AGENT_SKILLS_REPO:-https://github.com/McMeans/agent-skills.git}"
INSTALL_DIR="${AGENT_SKILLS_DIR:-${HOME}/.local/share/agent-skills}"
CACHE_DIR="${UI_UNSLOP_CACHE:-/tmp/ui-unslop-cache}"

mkdir -p "$(dirname "$INSTALL_DIR")" "$CACHE_DIR"

if [ -d "$INSTALL_DIR/.git" ]; then
  git -C "$INSTALL_DIR" pull --ff-only --quiet || true
else
  rm -rf "$INSTALL_DIR"
  git clone --depth 1 --quiet "$REPO_URL" "$INSTALL_DIR"
fi

bash "$INSTALL_DIR/install.sh"

# Pre-cache unslop-anything while setup has internet access
if [ ! -d "$CACHE_DIR/unslop-anything/.git" ]; then
  git clone --depth 1 --quiet https://github.com/erkamyaman/unslop-anything.git "$CACHE_DIR/unslop-anything" || true
fi

echo "Cloud skills bootstrap complete."
