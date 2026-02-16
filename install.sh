#!/bin/bash
# install.sh - Install memory-notebook skill for Claude Code

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/claude-code"
SKILL_DIR="$HOME/.claude/skills/memory-notebook"
SETTINGS_FILE="$HOME/.claude/settings.json"

if [[ ! -f "$SOURCE_DIR/SKILL.md" ]]; then
    SOURCE_DIR="$SCRIPT_DIR"
fi

echo "Installing memory-notebook skill..."

# Create skill directory
mkdir -p "$SKILL_DIR"

# Copy all files
cp -r "$SOURCE_DIR/SKILL.md" "$SKILL_DIR/"
cp -r "$SOURCE_DIR/scripts" "$SKILL_DIR/"
cp -r "$SOURCE_DIR/templates" "$SKILL_DIR/"
cp -r "$SOURCE_DIR/agents" "$SKILL_DIR/"
cp -r "$SOURCE_DIR/references" "$SKILL_DIR/"

# Make scripts executable
chmod +x "$SKILL_DIR/scripts/"*.sh

# Create config if it doesn't exist
if [[ ! -f "$SKILL_DIR/config.json" ]]; then
    echo ""
    echo "Creating configuration file..."

    read -p "Enter path for memory notebook repository [~/memory-notebook]: " MEMORY_REPO
    MEMORY_REPO="${MEMORY_REPO:-$HOME/memory-notebook}"
    MEMORY_REPO="${MEMORY_REPO/#\~/$HOME}"

    cat > "$SKILL_DIR/config.json" << EOF
{
  "memory_repo": "$MEMORY_REPO",
  "auto_sync": true,
  "default_branch": "main",
  "sync_max_retries": 3,
  "sync_lock_timeout_sec": 15,
  "sync_conflict_mode": "branch-marker",
  "sync_on_start": true,
  "qmd_update_on_start": true,
  "qmd_embed_on_stop": true,
  "project_aliases": {},
  "excluded_projects": [
    "node_modules",
    ".git",
    "tmp"
  ]
}
EOF

    echo "Config created at $SKILL_DIR/config.json"

    read -p "Initialize memory repo at $MEMORY_REPO? [Y/n]: " INIT_REPO
    INIT_REPO="${INIT_REPO:-Y}"
    if [[ "$INIT_REPO" =~ ^[Yy] ]]; then
        bash "$SKILL_DIR/scripts/init-memory-repo.sh" "$MEMORY_REPO"
    fi
else
    echo "Config already exists at $SKILL_DIR/config.json"
fi

echo ""
echo "Configuring sync hooks..."

STOP_HOOK_COMMAND="$SKILL_DIR/scripts/auto-sync.sh"
START_HOOK_COMMAND="$SKILL_DIR/scripts/session-start.sh"

if [[ -f "$SETTINGS_FILE" ]]; then
    if command -v jq >/dev/null 2>&1; then
        cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"
        jq --arg stop_cmd "$STOP_HOOK_COMMAND" --arg start_cmd "$START_HOOK_COMMAND" '
            def ensure_hook($event; $cmd):
                .hooks = (.hooks // {}) |
                .hooks[$event] = ((.hooks[$event] // [{"hooks": []}]) | if length == 0 then [{"hooks": []}] else . end) |
                .hooks[$event][0].hooks = (
                    (.hooks[$event][0].hooks // [])
                    | if (map(select(.type == "command" and .command == $cmd)) | length) > 0
                      then .
                      else . + [{"type": "command", "command": $cmd}]
                      end
                );
            ensure_hook("Stop"; $stop_cmd)
            | ensure_hook("SessionStart"; $start_cmd)
        ' "$SETTINGS_FILE" > "$SETTINGS_FILE.tmp" && mv "$SETTINGS_FILE.tmp" "$SETTINGS_FILE"

        echo "Stop hook configured: $STOP_HOOK_COMMAND"
        echo "Start hook configured: $START_HOOK_COMMAND"
    else
        echo ""
        echo "WARNING: jq not found. Please manually add these hooks to $SETTINGS_FILE:"
        echo ""
        echo "Stop hook command:  $STOP_HOOK_COMMAND"
        echo "Start hook command: $START_HOOK_COMMAND"
        echo ""
    fi
else
    cat > "$SETTINGS_FILE" << EOF
{
  "\$schema": "https://json.schemastore.org/claude-code-settings.json",
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$START_HOOK_COMMAND"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$STOP_HOOK_COMMAND"
          }
        ]
      }
    ]
  }
}
EOF
    echo "Created $SETTINGS_FILE with Start and Stop hooks"
fi

echo ""
read -p "Set up qmd enhanced search (BM25 + semantic)? [Y/n]: " SETUP_QMD
SETUP_QMD="${SETUP_QMD:-Y}"
if [[ "$SETUP_QMD" =~ ^[Yy] ]]; then
    bash "$SKILL_DIR/scripts/setup-qmd.sh" || {
        echo "[Memory Notebook] qmd setup failed. You can retry later with:"
        echo "  bash $SKILL_DIR/scripts/setup-qmd.sh"
    }
fi

echo ""
echo "Installation complete!"
echo ""
echo "Usage:"
echo "  /memo               - Show status"
echo "  /memo today         - Create/show today's log"
echo "  /memo search        - Search notes"
echo "  /memo sync          - Sync to git"
echo "  /memo handoff list  - List open handoff packets"
echo "  /memo init          - Initialize current project"
echo ""
echo "Config location: $SKILL_DIR/config.json"
echo "Auto-sync: Enabled (runs on session end)"
