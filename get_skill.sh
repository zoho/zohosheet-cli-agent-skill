#!/usr/bin/env bash
set -euo pipefail

# Usage: ./get_skill.sh [claude|gemini|both]  (default: both)
if [[ $# -ge 1 && -z "$1" ]]; then
  echo "Error: target argument cannot be empty." >&2
  echo "Usage: $0 [claude|gemini|both]" >&2
  exit 1
fi

TARGET="${1:-both}"

REPO="https://github.com/zoho/zohosheet-cli-agent-skill.git"

if [[ "$TARGET" == "claude" || "$TARGET" == "both" ]]; then
  # ── Claude Code ──
  CLAUDE_TARGET="$HOME/.claude/skills/zs-cli"
  mkdir -p "$(dirname "$CLAUDE_TARGET")"
  rm -rf "$CLAUDE_TARGET"
  git clone "$REPO" "$CLAUDE_TARGET"
  echo "Claude:  installed to $CLAUDE_TARGET"
fi

if [[ "$TARGET" == "gemini" || "$TARGET" == "both" ]]; then
  # ── Gemini CLI ──
  GEMINI_TARGET="$HOME/.gemini/skills/zs-cli"
  mkdir -p "$(dirname "$GEMINI_TARGET")"
  rm -rf "$GEMINI_TARGET"
  git clone "$REPO" "$GEMINI_TARGET"
  echo "Gemini:  installed to $GEMINI_TARGET"
fi

if [[ "$TARGET" != "claude" && "$TARGET" != "gemini" && "$TARGET" != "both" ]]; then
  echo "Usage: $0 [claude|gemini|both]" >&2
  exit 1
fi

echo "Done."