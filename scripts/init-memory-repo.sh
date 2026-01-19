#!/bin/bash
# init-memory-repo.sh - Initialize the memory repository structure

set -e

MEMORY_REPO="$1"

if [[ -z "$MEMORY_REPO" ]]; then
    echo "Usage: init-memory-repo.sh <path>"
    exit 1
fi

# Create directory if it doesn't exist
mkdir -p "$MEMORY_REPO"

# Initialize git if not already a repo
if [[ ! -d "$MEMORY_REPO/.git" ]]; then
    cd "$MEMORY_REPO"
    git init
    git branch -m main 2>/dev/null || true
fi

# Create directory structure
mkdir -p "$MEMORY_REPO/projects"
mkdir -p "$MEMORY_REPO/global"

# Create .gitkeep for empty directories
touch "$MEMORY_REPO/projects/.gitkeep"

# Create index.md if it doesn't exist
if [[ ! -f "$MEMORY_REPO/index.md" ]]; then
    cat > "$MEMORY_REPO/index.md" << 'EOF'
---
title: "Memory Notebook"
type: index
created: "$(date +%Y-%m-%d)"
---

# Memory Notebook

Central memory notebook for cross-project knowledge and documentation.

## Structure

```
memory-notebook/
├── projects/           # Per-project notes
│   └── [project-name]/
│       ├── index.md
│       ├── daily/
│       ├── research/
│       ├── planning/
│       ├── checklists/
│       └── summaries/
├── global/             # Cross-project notes
│   ├── learnings.md
│   └── patterns.md
└── index.md            # This file
```

## Projects

<!-- Project list will be added here -->

## Quick Commands

| Command | Description |
|---------|-------------|
| `/memory` | Show status |
| `/memory today` | Today's log |
| `/memory search [query]` | Search notes |
| `/memory sync` | Sync to git |
EOF
fi

# Create global/learnings.md if it doesn't exist
if [[ ! -f "$MEMORY_REPO/global/learnings.md" ]]; then
    cat > "$MEMORY_REPO/global/learnings.md" << 'EOF'
---
title: "Global Learnings"
type: learnings
tags: [learning, global]
---

# Global Learnings

Cross-project insights and lessons learned.

## Entries

<!-- Add learnings here -->
EOF
fi

# Create global/patterns.md if it doesn't exist
if [[ ! -f "$MEMORY_REPO/global/patterns.md" ]]; then
    cat > "$MEMORY_REPO/global/patterns.md" << 'EOF'
---
title: "Global Patterns"
type: patterns
tags: [patterns, global]
---

# Global Patterns

Reusable patterns and solutions discovered across projects.

## Patterns

<!-- Add patterns here -->
EOF
fi

echo "Memory repo initialized at $MEMORY_REPO"
