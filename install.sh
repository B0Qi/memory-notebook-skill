#!/bin/bash
# install.sh - Install memory-notebook skill for Claude Code

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$HOME/.claude/skills/memory-notebook"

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

echo ""
echo "Installation complete!"
echo ""
echo "Usage:"
echo "  /memory        - Show status"
echo "  /memory today  - Create/show today's log"
echo "  /memory search - Search notes"
echo "  /memory sync   - Sync to git"
echo "  /memory init   - Initialize current project"
echo ""
echo "Config location: $SKILL_DIR/config.json"
