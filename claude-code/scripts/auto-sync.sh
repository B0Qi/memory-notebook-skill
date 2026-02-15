#!/bin/bash
# auto-sync.sh - Auto-sync memory repo on session end
# Called by Stop hook

set -e

# Ensure bun-installed tools (qmd) are in PATH
[[ -d "$HOME/.bun/bin" ]] && export PATH="$HOME/.bun/bin:$PATH"

# Find config file
if [[ -f "$HOME/.claude/skills/memory-notebook/config.json" ]]; then
    CONFIG_FILE="$HOME/.claude/skills/memory-notebook/config.json"
elif [[ -f "$HOME/.config/memory-notebook/config.json" ]]; then
    CONFIG_FILE="$HOME/.config/memory-notebook/config.json"
else
    echo "[Memory Notebook] Config not found, skipping sync"
    exit 0
fi

MEMORY_REPO=$(jq -r '.memory_repo' "$CONFIG_FILE" 2>/dev/null)
AUTO_SYNC=$(jq -r '.auto_sync // true' "$CONFIG_FILE" 2>/dev/null || echo "true")

# Validate memory repo path
if [[ -z "$MEMORY_REPO" || "$MEMORY_REPO" == "null" || "$MEMORY_REPO" == "/path/to/your/memory-notebook-repo" ]]; then
    echo "[Memory Notebook] Memory repo not configured"
    exit 0
fi

# Check if auto-sync is enabled
if [[ "$AUTO_SYNC" != "true" ]]; then
    exit 0
fi

# Check if memory repo exists
if [[ ! -d "$MEMORY_REPO/.git" ]]; then
    echo "[Memory Notebook] Memory repo not found at $MEMORY_REPO"
    exit 0
fi

cd "$MEMORY_REPO"

# Check for changes
if git diff --quiet && git diff --cached --quiet && [[ -z "$(git ls-files --others --exclude-standard)" ]]; then
    # No changes to sync
    exit 0
fi

# Get project name for commit message
SCRIPT_DIR="$(dirname "$0")"
PROJECT_NAME=$("$SCRIPT_DIR/detect-project.sh" 2>/dev/null || echo "unknown")
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M)

# Stage all changes
git add -A

# Create commit
git commit -m "Auto-sync: $PROJECT_NAME - $DATE $TIME" || {
    echo "[Memory Notebook] Nothing to commit"
    exit 0
}

# Push to remote
if git remote | grep -q origin; then
    git push origin HEAD 2>/dev/null || {
        echo "[Memory Notebook] Push failed - will sync on next session"
    }
fi

# Update qmd search index if available
if command -v qmd &>/dev/null; then
    qmd update 2>/dev/null || true
    qmd embed 2>/dev/null || true
fi

echo "[Memory Notebook] Synced successfully"
