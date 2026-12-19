#!/usr/bin/env bash
# ui-unslop deterministic gate runner (Antigravity / Claude Code / Codex / Cloud)
# Usage: bash run-gates.sh <changed-file-1> [changed-file-2 ...]
set -u

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 <file1> [file2 ...]" >&2
  exit 2
fi

FILES=("$@")
CACHE_DIR="${UI_UNSLOP_CACHE:-/tmp/ui-unslop-cache}"
UNSLOP_DIR="$CACHE_DIR/unslop-anything"
UNSLOP_BIN="$UNSLOP_DIR/skills/unslop-anything/scripts/detect.js"
EXIT_CODE=0

echo "=== ui-unslop: Deterministic Gate Run ==="
echo "Targets: ${FILES[*]}"
echo ""

# ---------------------------------------------------------------------------
# 1. unslop-anything (with offline/cloud fallback)
# ---------------------------------------------------------------------------
echo "--- [1/3] unslop-anything ---"
if [ ! -f "$UNSLOP_BIN" ]; then
  mkdir -p "$CACHE_DIR"
  if command -v git >/dev/null 2>&1; then
    if git clone --depth 1 --quiet https://github.com/erkamyaman/unslop-anything.git "$UNSLOP_DIR" 2>/dev/null; then
      echo "Cached unslop-anything in $UNSLOP_DIR"
    fi
  fi
fi

if [ -f "$UNSLOP_BIN" ] && command -v node >/dev/null 2>&1; then
  if node "$UNSLOP_BIN" --platform web --json "${FILES[@]}"; then
    echo "PASS: unslop-anything (0 findings)"
  else
    echo "FAIL: unslop-anything reported findings"
    EXIT_CODE=1
  fi
else
  echo "SKIPPED: unslop-anything unavailable (offline or missing node/git); running lightweight fallback check..."
  BACKDROP_COUNT=$(grep -E -c "backdrop-filter:" "${FILES[@]}" 2>/dev/null | awk -F: '{s+=$NF} END {print s+0}')
  echo "Fallback metric: backdrop-filter declarations across targets = $BACKDROP_COUNT"
fi
echo ""

# ---------------------------------------------------------------------------
# 2. OpenDesigner preflight (auto-discovered across global & project paths)
# ---------------------------------------------------------------------------
echo "--- [2/3] OpenDesigner preflight ---"
PREFLIGHT_BIN=""
for candidate in \
  "${OPENDESIGNER_PREFLIGHT:-}" \
  "$HOME/.agents/skills/opendesigner-preflight/scripts/preflight.py" \
  "$HOME/.claude/skills/opendesigner-preflight/scripts/preflight.py" \
  ".agents/skills/opendesigner-preflight/scripts/preflight.py" \
  ".claude/skills/opendesigner-preflight/scripts/preflight.py"; do
  if [ -n "$candidate" ] && [ -f "$candidate" ]; then
    PREFLIGHT_BIN="$candidate"
    break
  fi
done

if [ -n "$PREFLIGHT_BIN" ] && command -v python3 >/dev/null 2>&1; then
  for f in "${FILES[@]}"; do
    case "$f" in
      *.html|*.htm|*.css)
        echo "Checking $f..."
        if ! python3 "$PREFLIGHT_BIN" "$f"; then
          EXIT_CODE=1
        fi
        ;;
    esac
  done
else
  echo "SKIPPED: opendesigner-preflight not installed (or python3 unavailable)"
fi
echo ""

# ---------------------------------------------------------------------------
# 3. Impeccable (repo-local if present)
# ---------------------------------------------------------------------------
echo "--- [3/3] Impeccable ---"
IMPECCABLE_BIN=""
for candidate in \
  ".claude/skills/impeccable/scripts/impeccable" \
  ".agents/skills/impeccable/scripts/impeccable"; do
  if [ -x "$candidate" ]; then
    IMPECCABLE_BIN="$candidate"
    break
  fi
done

if [ -n "$IMPECCABLE_BIN" ]; then
  if "$IMPECCABLE_BIN" detect --json "${FILES[@]}"; then
    echo "PASS: Impeccable"
  else
    echo "FAIL: Impeccable reported findings"
    EXIT_CODE=1
  fi
else
  echo "SKIPPED: Impeccable not present in repo"
fi

echo ""
echo "=== Gate Run Complete (exit=$EXIT_CODE) ==="
exit "$EXIT_CODE"
