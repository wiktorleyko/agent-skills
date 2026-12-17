#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for target in \
  "$HOME/.gemini/config/skills" \
  "$HOME/.claude/skills" \
  "$HOME/.codex/skills" \
  "$HOME/.agents/skills"; do
  mkdir -p "$target"
  cp -R "$SCRIPT_DIR/skills/"* "$target/"
done
echo "Synced $(ls -1 "$SCRIPT_DIR/skills" | wc -l | tr -d ' ') skills to Antigravity, Claude, Codex, and ~/.agents/skills."
