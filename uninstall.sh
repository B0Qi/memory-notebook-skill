#!/bin/bash
# uninstall.sh - Uninstall memory-notebook skill

set -e

SKILL_DIR="$HOME/.claude/skills/memory-notebook"
SETTINGS_FILE="$HOME/.claude/settings.json"

echo "Uninstalling memory-notebook skill..."

if [[ ! -d "$SKILL_DIR" ]]; then
    echo "Skill not installed at $SKILL_DIR"
    exit 0
fi

# Check for config to warn about memory repo
if [[ -f "$SKILL_DIR/config.json" ]]; then
    MEMORY_REPO=$(jq -r '.memory_repo' "$SKILL_DIR/config.json" 2>/dev/null || echo "")
    if [[ -n "$MEMORY_REPO" && -d "$MEMORY_REPO" ]]; then
        echo ""
        echo "NOTE: Your memory repository at $MEMORY_REPO will NOT be deleted."
        echo "      Delete it manually if you no longer need it."
        echo ""
    fi
fi

# Ask for confirmation
read -p "Remove skill from $SKILL_DIR? [y/N]: " CONFIRM
CONFIRM="${CONFIRM:-N}"

if [[ ! "$CONFIRM" =~ ^[Yy] ]]; then
    echo "Uninstall cancelled."
    exit 0
fi

# Backup config if it exists
if [[ -f "$SKILL_DIR/config.json" ]]; then
    BACKUP_FILE="$HOME/.config/memory-notebook-config-backup.json"
    mkdir -p "$(dirname "$BACKUP_FILE")"
    cp "$SKILL_DIR/config.json" "$BACKUP_FILE"
    echo "Config backed up to $BACKUP_FILE"
fi

# Remove Stop hook from settings.json
if [[ -f "$SETTINGS_FILE" ]] && command -v jq &> /dev/null; then
    if grep -q "auto-sync.sh" "$SETTINGS_FILE" 2>/dev/null; then
        echo "Removing auto-sync hook from settings..."
        cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"
        jq 'del(.hooks.Stop)' "$SETTINGS_FILE" > "$SETTINGS_FILE.tmp" && mv "$SETTINGS_FILE.tmp" "$SETTINGS_FILE"
        echo "Hook removed"
    fi
fi

# Remove skill directory
rm -rf "$SKILL_DIR"

echo "Uninstall complete."
echo ""
echo "To reinstall, run: ./install.sh"
