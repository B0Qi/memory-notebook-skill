#!/bin/bash
# install.sh - Install memory-notebook skill for Claude Code

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$HOME/.claude/skills/memory-notebook"
SETTINGS_FILE="$HOME/.claude/settings.json"

echo "Installing memory-notebook skill..."

# Create skill directory
mkdir -p "$SKILL_DIR"

# Copy all files
cp -r "$SCRIPT_DIR/SKILL.md" "$SKILL_DIR/"
cp -r "$SCRIPT_DIR/scripts" "$SKILL_DIR/"
cp -r "$SCRIPT_DIR/templates" "$SKILL_DIR/"
cp -r "$SCRIPT_DIR/agents" "$SKILL_DIR/"
cp -r "$SCRIPT_DIR/references" "$SKILL_DIR/"

# Make scripts executable
chmod +x "$SKILL_DIR/scripts/"*.sh

# Create config if it doesn't exist
if [[ ! -f "$SKILL_DIR/config.json" ]]; then
    echo ""
    echo "Creating configuration file..."

    # Ask for memory repo path
    read -p "Enter path for memory notebook repository [~/memory-notebook]: " MEMORY_REPO
    MEMORY_REPO="${MEMORY_REPO:-$HOME/memory-notebook}"

    # Expand ~ to $HOME
    MEMORY_REPO="${MEMORY_REPO/#\~/$HOME}"

    # Create config
    cat > "$SKILL_DIR/config.json" << EOF
{
  "memory_repo": "$MEMORY_REPO",
  "auto_sync": true,
  "default_branch": "main",
  "project_aliases": {},
  "excluded_projects": [
    "node_modules",
    ".git",
    "tmp"
  ]
}
EOF

    echo "Config created at $SKILL_DIR/config.json"

    # Ask if user wants to initialize memory repo
    read -p "Initialize memory repo at $MEMORY_REPO? [Y/n]: " INIT_REPO
    INIT_REPO="${INIT_REPO:-Y}"

    if [[ "$INIT_REPO" =~ ^[Yy] ]]; then
        bash "$SKILL_DIR/scripts/init-memory-repo.sh" "$MEMORY_REPO"
    fi
else
    echo "Config already exists at $SKILL_DIR/config.json"
fi

# Configure Stop hook for auto-sync
echo ""
echo "Configuring auto-sync hook..."

HOOK_COMMAND="$SKILL_DIR/scripts/auto-sync.sh"

if [[ -f "$SETTINGS_FILE" ]]; then
    # Check if hook already exists
    if grep -q "auto-sync.sh" "$SETTINGS_FILE" 2>/dev/null; then
        echo "Auto-sync hook already configured"
    else
        # Use jq to add the hook if jq is available
        if command -v jq &> /dev/null; then
            # Create backup
            cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"

            # Add or update Stop hook
            jq --arg cmd "$HOOK_COMMAND" '
                .hooks.Stop = [{"hooks": [{"type": "command", "command": $cmd}]}]
            ' "$SETTINGS_FILE" > "$SETTINGS_FILE.tmp" && mv "$SETTINGS_FILE.tmp" "$SETTINGS_FILE"

            echo "Auto-sync hook added to $SETTINGS_FILE"
        else
            echo ""
            echo "WARNING: jq not found. Please manually add the following to $SETTINGS_FILE:"
            echo ""
            echo '  "hooks": {'
            echo '    "Stop": [{'
            echo '      "hooks": [{'
            echo '        "type": "command",'
            echo "        \"command\": \"$HOOK_COMMAND\""
            echo '      }]'
            echo '    }]'
            echo '  }'
            echo ""
        fi
    fi
else
    # Create new settings file with hook
    cat > "$SETTINGS_FILE" << EOF
{
  "\$schema": "https://json.schemastore.org/claude-code-settings.json",
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$HOOK_COMMAND"
          }
        ]
      }
    ]
  }
}
EOF
    echo "Created $SETTINGS_FILE with auto-sync hook"
fi

# Set up qmd enhanced search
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
echo "  /memo        - Show status"
echo "  /memo today  - Create/show today's log"
echo "  /memo search - Search notes"
echo "  /memo sync   - Sync to git"
echo "  /memo init   - Initialize current project"
echo ""
echo "Config location: $SKILL_DIR/config.json"
echo "Auto-sync: Enabled (runs on session end)"
