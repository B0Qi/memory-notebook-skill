# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Claude Code skill** for managing markdown notebooks across projects with automatic git sync. It's not a traditional application but a skill package that gets installed to `~/.claude/skills/memory-notebook/`.

## Repository Structure

```
├── SKILL.md          # Skill definition with frontmatter (name, allowed-tools, etc.)
├── install.sh        # Interactive installer
├── uninstall.sh      # Uninstaller (preserves memory repo)
├── scripts/          # Shell utilities
│   ├── detect-project.sh    # Project detection (git remote > .claude/project.json > dir name)
│   ├── auto-sync.sh         # Stop hook for git sync
│   ├── init-memory-repo.sh  # Initialize memory repo structure
│   └── session-start.sh
├── templates/        # Markdown templates for notes
├── agents/           # Sub-agent definitions
│   └── notebook-searcher.md
└── references/
    └── tag-registry.md
```

## Key Concepts

- **Skill files** install to `~/.claude/skills/memory-notebook/`
- **Config** lives at `~/.claude/skills/memory-notebook/config.json`
- **Stop hook** in `~/.claude/settings.json` triggers auto-sync when Claude sessions end
- **Memory repo** is a separate git repository where notes are stored (configured by user)

## Testing Changes

Test installation locally:
```bash
./install.sh
```

Test auto-sync manually:
```bash
~/.claude/skills/memory-notebook/scripts/auto-sync.sh
```

Test project detection:
```bash
bash scripts/detect-project.sh
```

## Note Path Conventions

Notes are stored in the memory repo at:
- Daily logs: `projects/[project]/daily/YYYY-MM-DD.md`
- Research: `projects/[project]/research/[topic].md`
- Plans: `projects/[project]/planning/[title].md`
- ADRs: `projects/[project]/planning/decisions/adr-NNN-[title].md`
- Checklists: `projects/[project]/checklists/[title].md`
- Weekly summaries: `projects/[project]/summaries/YYYY-WNN.md`

## Template Variables

Templates use these placeholders:
- `{{DATE}}` - Current date (YYYY-MM-DD)
- `{{TIME}}` - Current time (HH:MM)
- `{{PROJECT}}` - Detected project name
- `{{TITLE}}` - User-provided title
- `{{TOPIC}}` - User-provided topic
