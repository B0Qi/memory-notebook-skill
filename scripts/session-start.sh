#!/bin/bash
# session-start.sh - Display memory notebook status on session start

set -e

# Find config file
if [[ -f "$HOME/.claude/skills/memory-notebook/config.json" ]]; then
    CONFIG_FILE="$HOME/.claude/skills/memory-notebook/config.json"
elif [[ -f "$HOME/.config/memory-notebook/config.json" ]]; then
    CONFIG_FILE="$HOME/.config/memory-notebook/config.json"
else
    exit 0
fi

MEMORY_REPO=$(jq -r '.memory_repo' "$CONFIG_FILE" 2>/dev/null)
SCRIPT_DIR="$(dirname "$0")"

# Validate memory repo path
if [[ -z "$MEMORY_REPO" || "$MEMORY_REPO" == "null" || "$MEMORY_REPO" == "/path/to/your/memory-notebook-repo" ]]; then
    echo "[Memory Notebook] Memory repo not configured - run 'memory-notebook config' to set up"
    exit 0
fi

# Detect current project
PROJECT_NAME=$("$SCRIPT_DIR/detect-project.sh" 2>/dev/null || echo "unknown")
DATE=$(date +%Y-%m-%d)

# Check if memory repo exists
if [[ ! -d "$MEMORY_REPO" ]]; then
    echo "[Memory Notebook] Memory repo not found at $MEMORY_REPO"
    exit 0
fi

# Check if project directory exists
PROJECT_DIR="$MEMORY_REPO/projects/$PROJECT_NAME"
if [[ ! -d "$PROJECT_DIR" ]]; then
    echo "[Memory Notebook] Project '$PROJECT_NAME' not initialized. Use /memo init"
    exit 0
fi

# Check for today's daily log
DAILY_LOG="$PROJECT_DIR/daily/$DATE.md"
if [[ -f "$DAILY_LOG" ]]; then
    echo "[Memory Notebook] Today's log exists for $PROJECT_NAME"
else
    echo "[Memory Notebook] No daily log yet - use /memo today"
fi

# Check for uncommitted changes
cd "$MEMORY_REPO"
if ! git diff --quiet || ! git diff --cached --quiet || [[ -n "$(git ls-files --others --exclude-standard)" ]]; then
    echo "[Memory Notebook] Uncommitted changes pending"
fi

# Show workbench active session count if available
WORKBENCH="$MEMORY_REPO/workbench.json"
if [[ -f "$WORKBENCH" ]] && command -v jq >/dev/null 2>&1; then
    ACTIVE=$(jq -r '[.projects[].sessions[]? | select(.status=="active")] | length' "$WORKBENCH" 2>/dev/null || echo "0")
    if [[ "$ACTIVE" -gt 0 ]] 2>/dev/null; then
        echo "[Workbench] $ACTIVE active session(s)"
    fi
fi
