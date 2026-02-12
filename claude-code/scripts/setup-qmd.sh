#!/bin/bash
# setup-qmd.sh - Install qmd and configure search index for memory notebook
# Run during install or manually to set up qmd integration

set -e

SKILL_DIR="$HOME/.claude/skills/memory-notebook"
CONFIG_FILE="$SKILL_DIR/config.json"

# --- Step 1: Ensure bun is installed ---
if ! command -v bun &>/dev/null; then
    echo "[Memory Notebook] Installing bun..."
    curl -fsSL https://bun.sh/install | bash
    # Source bun into current shell
    if [[ -f "$HOME/.bun/bin/bun" ]]; then
        export BUN_INSTALL="$HOME/.bun"
        export PATH="$BUN_INSTALL/bin:$PATH"
    fi
    if ! command -v bun &>/dev/null; then
        echo "[Memory Notebook] Failed to install bun. Please install manually: https://bun.sh"
        exit 1
    fi
    echo "[Memory Notebook] bun installed successfully."
fi

# --- Step 2: Ensure qmd is installed ---
if ! command -v qmd &>/dev/null; then
    echo "[Memory Notebook] Installing qmd..."
    bun install -g github:tobi/qmd
    # Ensure bun global bin is in PATH
    if [[ -d "$HOME/.bun/bin" ]]; then
        export PATH="$HOME/.bun/bin:$PATH"
    fi
    if ! command -v qmd &>/dev/null; then
        echo "[Memory Notebook] Failed to install qmd. Please install manually:"
        echo "  bun install -g github:tobi/qmd"
        exit 1
    fi
    echo "[Memory Notebook] qmd installed successfully."
fi

# --- Step 3: Configure collection ---

# Read memory repo path from config
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "[Memory Notebook] Config not found at $CONFIG_FILE"
    exit 1
fi

MEMORY_REPO=$(jq -r '.memory_repo' "$CONFIG_FILE" 2>/dev/null)

if [[ -z "$MEMORY_REPO" || "$MEMORY_REPO" == "null" || "$MEMORY_REPO" == "/path/to/your/memory-notebook-repo" ]]; then
    echo "[Memory Notebook] Memory repo not configured in $CONFIG_FILE"
    exit 1
fi

if [[ ! -d "$MEMORY_REPO" ]]; then
    echo "[Memory Notebook] Memory repo not found at $MEMORY_REPO"
    exit 1
fi

echo "Setting up qmd search index for: $MEMORY_REPO"

# Register memory repo as a qmd collection (skip if already exists)
echo "Registering collection..."
if qmd collection list 2>/dev/null | grep -q "memory-notebook"; then
    echo "Collection 'memory-notebook' already exists, skipping."
else
    qmd collection add "$MEMORY_REPO" --name memory-notebook
fi

# Add context description (skip if already exists)
echo "Adding context description..."
if qmd context list 2>/dev/null | grep -q "memory-notebook"; then
    echo "Context already configured, skipping."
else
    qmd context add "qmd://memory-notebook" "Cross-project notes and daily logs"
fi

# Run initial indexing
echo "Building search index (this may take a moment)..."
qmd embed

# Write qmd_enabled flag to config
jq '.qmd_enabled = true' "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"

echo ""
echo "qmd search index configured successfully!"
echo "You can now use 'qmd search' and 'qmd query' for enhanced note searching."
