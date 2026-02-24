---
name: memo
version: "1.4.0"
description: This skill should be used when the user asks to "write a note", "log my work", "search my notes", "sync memory", "add to notebook", "create a daily log", "track what I did", mentions "memory notebook", discusses cross-project documentation, manages paper notes ("add a paper", "paper list", "reading list", "literature notes"), or manages focus/attention ("show my focus", "what am I working on", "focus board", "add focus item", "current priorities").
user-invocable: true
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - Grep
  - Task
  - WebSearch
  - WebFetch
---

# Memory Notebook Skill

A skill for managing markdown notebooks across projects, with automatic sync to a git repository.

## Configuration

Read the config to get the memory repo path before any operation:

```bash
cat ~/.claude/skills/memory-notebook/config.json
```

Store the `memory_repo` value. Then detect the project name:

```bash
bash ~/.claude/skills/memory-notebook/scripts/detect-project.sh
```

Or manually: git remote name → `.claude/project.json` name → directory name.

## User Commands

| Command | Description |
|---------|-------------|
| `/memo` | Show status and recent notes |
| `/memo today` | Create or show today's daily log |
| `/memo note daily` | Add entry to today's daily log |
| `/memo note research [topic]` | Create a research note |
| `/memo note plan [title]` | Create an implementation plan |
| `/memo note checklist [title]` | Create a checklist |
| `/memo note adr [title]` | Create an Architecture Decision Record |
| `/memo note doc [title]` | Create a cross-project document |
| `/memo search [query]` | Search all notes using sub-agent |
| `/memo sync` | Manually sync to git |
| `/memo init` | Initialize directory for current project |
| `/memo summary` | Create weekly summary |
| `/memo handoff create <title>` | Create a lightweight context handoff packet |
| `/memo handoff list` | List handoff packets for current project |
| `/memo handoff show <id>` | Show one handoff packet by ID |
| `/memo paper add <doi\|arxiv\|title>` | Add a paper note (metadata auto-fetched) |
| `/memo paper list [filters]` | List papers by stage, topic, project, year |
| `/memo paper show <citation-key>` | Show a paper note |
| `/memo paper update <citation-key>` | Update paper metadata or content |
| `/memo focus` | Show the focus board |
| `/memo focus add <title>` | Add a focus item |
| `/memo focus done <title>` | Mark a focus item as done |
| `/memo focus move <title> <stage>` | Move item between stages |
| `/memo focus edit <title>` | Edit a focus item |
| `/memo focus clear-done` | Clear completed items |

## Dispatch — Read references before proceeding

After reading config and detecting the project, **Read the reference files listed below** for the matched command before doing any work.

| Command | References to Read |
|---------|-------------------|
| `/memo` (status) | _(none)_ |
| `/memo today` | `references/note-workflows.md`, `references/note-conventions.md` |
| `/memo note <type>` | `references/note-workflows.md`, `references/note-conventions.md` |
| `/memo search` | `references/search-strategy.md` |
| `/memo sync` | `references/operations.md` |
| `/memo init` | `references/operations.md` |
| `/memo summary` | `references/note-workflows.md`, `references/note-conventions.md` |
| `/memo handoff ...` | `references/operations.md` |
| `/memo paper ...` | `references/paper-workflows.md`, `references/note-conventions.md` |
| `/memo focus ...` | `references/focus-workflows.md`, `references/note-conventions.md` |

All reference paths are relative to `~/.claude/skills/memory-notebook/`.

## Memory Repo Structure

```
[memory_repo]/
├── home.md
├── projects/[project]/
│   ├── [project-slug].md          # project hub
│   ├── daily/                     # daily logs + daily hub
│   ├── research/                  # research notes + research hub
│   ├── planning/decisions/        # plans + ADRs
│   ├── checklists/
│   ├── summaries/
│   └── handoffs/                  # handoff packets + index.md
├── papers/
│   ├── papers-hub.md              # global papers index
│   └── notes/                     # individual paper notes
│       └── <collection>/          # grouped by topic (maps to Zotero collection)
├── docs/                          # cross-project docs + global-docs.md
└── global/                        # learnings.md, patterns.md, focus.md
```

## Templates

Located at `~/.claude/skills/memory-notebook/templates/`:

`daily-log.md` · `daily-hub.md` · `research.md` · `doc.md` · `docs-hub.md` · `implementation-plan.md` · `checklist.md` · `adr.md` · `weekly-summary.md` · `project-index.md` · `handoff.md` · `paper.md` · `papers-hub.md` · `project-papers-index.md` · `focus.md`
