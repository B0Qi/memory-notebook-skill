# Memory Notebook Skill for Claude Code

A Claude Code skill for managing markdown notebooks across projects, with automatic sync to a git repository.

## Features

- **Cross-project notes** - Organize notes by project in a central repository
- **Auto-sync** - Automatically commit and push changes when Claude session ends
- **Templates** - Standardized templates for daily logs, research, plans, ADRs, and more
- **Project detection** - Automatically detect current project from git remote or directory
- **Semantic search** - Search across all notes using agentic sub-agent

## Installation

### Quick Install

```bash
git clone https://github.com/yourusername/memory-notebook-skill.git
cd memory-notebook-skill
./install.sh
```

The installer will:
1. Copy skill files to `~/.claude/skills/memory-notebook/`
2. Prompt you for your memory repository path
3. Optionally initialize the memory repository
4. Configure the Stop hook in `~/.claude/settings.json` for auto-sync

### Manual Install

1. Copy files to the skill directory:
   ```bash
   mkdir -p ~/.claude/skills/memory-notebook
   cp -r SKILL.md scripts templates agents references ~/.claude/skills/memory-notebook/
   chmod +x ~/.claude/skills/memory-notebook/scripts/*.sh
   ```

2. Create config file:
   ```bash
   cp config.example.json ~/.claude/skills/memory-notebook/config.json
   ```

3. Edit config with your memory repo path:
   ```json
   {
     "memory_repo": "/path/to/your/memory-notebook-repo",
     "auto_sync": true,
     "default_branch": "main"
   }
   ```

4. Initialize memory repository:
   ```bash
   bash ~/.claude/skills/memory-notebook/scripts/init-memory-repo.sh /path/to/repo
   ```

5. Configure the Stop hook in `~/.claude/settings.json`:
   ```json
   {
     "hooks": {
       "Stop": [
         {
           "hooks": [
             {
               "type": "command",
               "command": "/home/YOUR_USER/.claude/skills/memory-notebook/scripts/auto-sync.sh"
             }
           ]
         }
       ]
     }
   }
   ```

## Configuration

Edit `~/.claude/skills/memory-notebook/config.json`:

```json
{
  "memory_repo": "/home/user/memory-notebook",
  "auto_sync": true,
  "default_branch": "main",
  "project_aliases": {
    "my-long-project-name": "short-name"
  },
  "excluded_projects": [
    "node_modules",
    ".git",
    "tmp"
  ]
}
```

| Option | Description | Default |
|--------|-------------|---------|
| `memory_repo` | Path to your memory notebook git repository | Required |
| `auto_sync` | Auto commit/push on session end | `true` |
| `default_branch` | Git branch to use | `main` |
| `project_aliases` | Map directory names to preferred project names | `{}` |
| `excluded_projects` | Directories to ignore for project detection | `[]` |

## Usage

Invoke the skill with `/memo` or `/memo [subcommand]`:

```
/memo              # Show status
/memo today        # Create today's log
/memo search auth  # Search notes
```

### Commands

| Command | Description |
|---------|-------------|
| `/memo` | Show status and recent notes |
| `/memo today` | Create or show today's daily log |
| `/memo note daily` | Add entry to today's daily log |
| `/memo note research [topic]` | Create a research note |
| `/memo note plan [title]` | Create an implementation plan |
| `/memo note checklist [title]` | Create a checklist |
| `/memo note adr [title]` | Create an Architecture Decision Record |
| `/memo search [query]` | Search all notes |
| `/memo sync` | Manually sync to git |
| `/memo init` | Initialize directory for current project |
| `/memo summary` | Create weekly summary |

### Example Workflow

```
# Start working on a project
> /memo init
Project detected: my-awesome-project
Initialize? [Y/n]: Y

# Create today's log
> /memo today

# Add work entry
> /memo note daily
Added: Implemented user authentication feature

# End of day - search for something
> /memo search authentication

# Session ends - auto-sync happens automatically
```

## Memory Repository Structure

```
memory-notebook/
├── projects/
│   ├── project-1/
│   │   ├── index.md           # Project overview
│   │   ├── daily/             # Daily logs
│   │   │   ├── 2026-01-19.md
│   │   │   └── 2026-01-20.md
│   │   ├── research/          # Research notes
│   │   ├── planning/          # Plans and decisions
│   │   │   └── decisions/     # ADRs
│   │   ├── checklists/        # Task checklists
│   │   └── summaries/         # Weekly summaries
│   └── project-2/
├── global/                    # Cross-project notes
│   ├── learnings.md
│   └── patterns.md
└── index.md                   # Global index
```

## Templates

All notes use frontmatter with metadata:

```yaml
---
title: "Daily Log - 2026-01-19"
type: daily
date: "2026-01-19"
project: "my-project"
tags: [feature, api]
---
```

Available templates:
- `daily-log.md` - Daily work journal
- `research.md` - Technical research and exploration
- `implementation-plan.md` - Feature implementation plans
- `checklist.md` - Task checklists
- `adr.md` - Architecture Decision Records
- `weekly-summary.md` - Weekly summaries
- `project-index.md` - Project overview

## Enhanced Search with qmd

If [qmd](https://github.com/tobi/qmd) is installed, the skill uses it for BM25 full-text and semantic vector search instead of basic grep. When qmd is not available, it falls back to the built-in grep-based sub-agent.

### Setup

qmd integration is offered automatically during `./install.sh`. To set it up manually:

```bash
bash ~/.claude/skills/memory-notebook/scripts/setup-qmd.sh
```

### Search Commands

With qmd enabled, `/memo search [query]` uses fast BM25 keyword search. For semantic search, ask Claude to use "deep search" or "semantic search".

```bash
# BM25 keyword search (fast)
qmd search "authentication" -c memory-notebook --md -n 10

# Semantic vector search
qmd vsearch "how does auth work" -c memory-notebook --md -n 10

# Hybrid search (BM25 + vector + re-ranking, most accurate)
qmd query "how does auth work" -c memory-notebook --md -n 10
```

The search index is automatically updated when auto-sync runs at session end.

## Auto-Sync

When a Claude session ends, the skill automatically:
1. Checks for changes in the memory repo
2. Commits all changes with message: `Auto-sync: [project] - [date] [time]`
3. Pushes to remote if configured

To disable auto-sync, set `"auto_sync": false` in config.

## Project Detection

Projects are detected in this order:
1. Git remote URL (extracts repo name)
2. `.claude/project.json` name field
3. Current directory name
4. Manual alias from config

## Uninstall

```bash
./uninstall.sh
```

This removes the skill but keeps your memory repository intact.

## Troubleshooting

### Skill not loading

Ensure files are in the correct location:
```bash
ls ~/.claude/skills/memory-notebook/
# Should show: SKILL.md, config.json, scripts/, templates/, agents/, references/
```

### Config not found

Create config from example:
```bash
cp config.example.json ~/.claude/skills/memory-notebook/config.json
# Edit the file with your memory repo path
```

### Auto-sync not working

1. Check `auto_sync` is `true` in config
2. Ensure memory repo has a remote: `git remote -v`
3. Check script permissions: `chmod +x ~/.claude/skills/memory-notebook/scripts/*.sh`
4. Verify Stop hook is configured in `~/.claude/settings.json`:
   ```bash
   cat ~/.claude/settings.json | grep -A 10 "Stop"
   ```
5. Test the sync script manually:
   ```bash
   ~/.claude/skills/memory-notebook/scripts/auto-sync.sh
   ```

## License

MIT License - see [LICENSE](LICENSE) file.
