#!/bin/bash
# detect-project.sh - Detect the current project name
# Priority: git remote > .claude/project.json > directory name

set -e

# Find config file
if [[ -f "$HOME/.claude/skills/memory-notebook/config.json" ]]; then
    CONFIG_FILE="$HOME/.claude/skills/memory-notebook/config.json"
elif [[ -f "$HOME/.config/memory-notebook/config.json" ]]; then
    CONFIG_FILE="$HOME/.config/memory-notebook/config.json"
else
    echo "unknown"
    exit 0
fi

# Function to extract project name from git remote
get_git_project_name() {
    if git rev-parse --git-dir > /dev/null 2>&1; then
        local remote_url
        remote_url=$(git remote get-url origin 2>/dev/null || echo "")

        if [[ -n "$remote_url" ]]; then
            # Extract repo name from URL
            # Handles: https://github.com/user/repo.git, git@github.com:user/repo.git
            local repo_name
            repo_name=$(basename -s .git "$remote_url")
            echo "$repo_name"
            return 0
        fi
    fi
    return 1
}

# Function to get project name from .claude/project.json
get_claude_project_name() {
    local project_file=".claude/project.json"
    if [[ -f "$project_file" ]]; then
        local name
        name=$(jq -r '.name // empty' "$project_file" 2>/dev/null || echo "")
        if [[ -n "$name" ]]; then
            echo "$name"
            return 0
        fi
    fi
    return 1
}

# Function to get directory name
get_dir_name() {
    basename "$(pwd)"
}

# Function to check for alias in config
get_alias() {
    local name="$1"
    if [[ -f "$CONFIG_FILE" ]]; then
        local alias
        alias=$(jq -r ".project_aliases[\"$name\"] // empty" "$CONFIG_FILE" 2>/dev/null || echo "")
        if [[ -n "$alias" ]]; then
            echo "$alias"
            return 0
        fi
    fi
    echo "$name"
}

# Main detection logic
detect_project() {
    local project_name=""

    # Priority 1: Git remote URL
    project_name=$(get_git_project_name) && {
        project_name=$(get_alias "$project_name")
        echo "$project_name"
        return 0
    }

    # Priority 2: .claude/project.json
    project_name=$(get_claude_project_name) && {
        project_name=$(get_alias "$project_name")
        echo "$project_name"
        return 0
    }

    # Priority 3: Current directory name
    project_name=$(get_dir_name)
    project_name=$(get_alias "$project_name")
    echo "$project_name"
}

# Run detection
detect_project
