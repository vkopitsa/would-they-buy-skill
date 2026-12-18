#!/bin/sh
# Install the would-they-buy skill for AI coding agents, without Node.js.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/vkopitsa/would-they-buy-skill/main/install.sh | sh
#
# Options (pass after "sh -s --"):
#   --all        Install for all supported agents, also if they are not installed yet.
#   --project    Install into the current folder (./.agents/skills and ./.claude/skills),
#                not into your home folder.
#   --uninstall  Remove the skill from all locations that this script uses.
#
# Example:
#   curl -fsSL https://raw.githubusercontent.com/vkopitsa/would-they-buy-skill/main/install.sh | sh -s -- --all

set -eu

REPO="vkopitsa/would-they-buy-skill"
BRANCH="${WTB_BRANCH:-main}"
SKILL="would-they-buy"

MODE="detect"
UNINSTALL=0
for arg in "$@"; do
  case "$arg" in
    --all) MODE="all" ;;
    --project) MODE="project" ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help) sed -n '2,15p' "$0" 2>/dev/null || true; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

# Each line: <agent name>|<folder that shows the agent is installed>|<skills folder>
AGENTS="Claude Code|$HOME/.claude|$HOME/.claude/skills
Codex|$HOME/.codex|$HOME/.codex/skills
Gemini CLI|$HOME/.gemini|$HOME/.gemini/skills
GitHub Copilot|$HOME/.copilot|$HOME/.copilot/skills
Cursor|$HOME/.cursor|$HOME/.cursor/skills
Shared (.agents)|$HOME|$HOME/.agents/skills"

if [ "$MODE" = "project" ]; then
  AGENTS="Shared (.agents)|.|./.agents/skills
Claude Code|.|./.claude/skills"
fi

# Remove mode.
if [ "$UNINSTALL" -eq 1 ]; then
  echo "$AGENTS" | while IFS='|' read -r name marker dir; do
    if [ -d "$dir/$SKILL" ]; then
      rm -rf "$dir/$SKILL"
      echo "Removed: $name ($dir/$SKILL)"
    fi
  done
  exit 0
fi

# Get the skill files. WTB_SOURCE can point to a local copy of the repo (for tests).
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ -n "${WTB_SOURCE:-}" ]; then
  SRC="$WTB_SOURCE/skills/$SKILL"
else
  URL="https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$URL" -o "$TMP/repo.tar.gz"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$URL" -O "$TMP/repo.tar.gz"
  else
    echo "Error: curl or wget is necessary." >&2
    exit 1
  fi
  tar -xzf "$TMP/repo.tar.gz" -C "$TMP"
  SRC="$(find "$TMP" -type d -path "*/skills/$SKILL" | head -n 1)"
fi

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "Error: cannot find skills/$SKILL/SKILL.md in the download." >&2
  exit 1
fi

# Copy the skill into each target folder.
COUNT=0
echo "$AGENTS" > "$TMP/agents.txt"
while IFS='|' read -r name marker dir; do
  if [ "$MODE" = "detect" ] && [ ! -d "$marker" ]; then
    continue
  fi
  mkdir -p "$dir"
  rm -rf "$dir/$SKILL"
  cp -R "$SRC" "$dir/$SKILL"
  echo "Installed: $name -> $dir/$SKILL"
  COUNT=$((COUNT + 1))
done < "$TMP/agents.txt"

echo ""
echo "Done. Installed in $COUNT location(s)."
echo "Restart your agent, then ask: \"Would people buy this? <your product idea>\""
