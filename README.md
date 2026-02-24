# Memory Notebook Skill for Claude Code

A Claude Code skill for managing structured markdown notebooks across projects, with automatic git sync, Obsidian compatibility, and hybrid search (BM25 + semantic vectors).

## Features

- **Multi-project notes** — Organize daily logs, research, plans, ADRs, docs, handoffs by project
- **Cross-project docs** — How-tos, runbooks, references, architecture notes shared across projects
- **Auto-sync** — Commits and pushes on session end (Stop hook); pulls on session start (SessionStart hook)
- **Conflict-tolerant sync** — Rebase with branch-marker recovery on conflicts; PID-based lock management
- **Hybrid search** — qmd (BM25 + semantic vectors + re-ranking) with DAG-based graph traversal fallback
- **Obsidian-native** — Wiki-links, Dataview queries, callout blocks, Mermaid diagrams
- **Hub-first navigation** — Project, daily, research, and docs hubs as curated entry points
- **Handoff packets** — Lightweight context transfer between agent sessions
- **Paper management** — Academic paper notes with metadata auto-fetch (DOI/arXiv), reading pipeline, dedup, and project projections
- **Focus board** — Global cross-project kanban for attention management (Active/Next Up/Blocked/Done)
- **16 templates** — Standardized note types with YAML frontmatter
- **Project detection** — Auto-detect from git remote, `.claude/project.json`, or directory name

## Installation

### Quick Install

```bash
git clone https://github.com/B0Qi/memory-notebook-skill.git
cd memory-notebook-skill
./install.sh
```

The installer will:
1. Copy skill files to `~/.claude/skills/memory-notebook/`
2. Prompt for your memory repository path (or create one)
3. Initialize the memory repo with directory structure and templates
4. Configure Stop hook (auto-sync) and SessionStart hook (pull + status)
5. Optionally set up qmd for enhanced search

### Manual Install

1. Copy files to the skill directory:
   ```bash
   mkdir -p ~/.claude/skills/memory-notebook
   cp -r claude-code/* ~/.claude/skills/memory-notebook/
   chmod +x ~/.claude/skills/memory-notebook/scripts/*.sh
   ```

2. Create config file:
   ```bash
   cp config.example.json ~/.claude/skills/memory-notebook/config.json
   # Edit with your memory repo path
   ```

3. Initialize memory repository:
   ```bash
   bash ~/.claude/skills/memory-notebook/scripts/init-memory-repo.sh /path/to/repo
   ```

4. Configure hooks in `~/.claude/settings.json`:
   ```json
   {
     "hooks": {
       "Stop": [{
         "hooks": [{
           "type": "command",
           "command": "~/.claude/skills/memory-notebook/scripts/auto-sync.sh"
         }]
       }],
       "SessionStart": [{
         "hooks": [{
           "type": "command",
           "command": "~/.claude/skills/memory-notebook/scripts/session-start.sh"
         }]
       }]
     }
   }
   ```

## Configuration

Edit `~/.claude/skills/memory-notebook/config.json`:

```json
{
  "memory_repo": "/path/to/your/memory-repo",
  "auto_sync": true,
  "default_branch": "main",
  "sync_max_retries": 3,
  "sync_lock_timeout_sec": 15,
  "sync_conflict_mode": "branch-marker",
  "sync_on_start": true,
  "qmd_update_on_start": true,
  "qmd_embed_on_stop": true,
  "project_aliases": {},
  "excluded_projects": ["node_modules", ".git", "tmp"],
  "qmd_enabled": true
}
```

| Option | Description | Default |
|--------|-------------|---------|
| `memory_repo` | Path to your memory notebook git repository | **Required** |
| `auto_sync` | Auto commit/push on session end | `true` |
| `default_branch` | Git branch to use | `"main"` |
| `sync_max_retries` | Max retry attempts for push/pull | `3` |
| `sync_lock_timeout_sec` | Lock acquisition timeout | `15` |
| `sync_conflict_mode` | Conflict handling strategy | `"branch-marker"` |
| `sync_on_start` | Pull on SessionStart | `true` |
| `qmd_update_on_start` | Update qmd index on SessionStart | `true` |
| `qmd_embed_on_stop` | Update vectors on Stop | `true` |
| `project_aliases` | Map directory names to preferred project names | `{}` |
| `excluded_projects` | Directories to ignore for project detection | `[]` |
| `qmd_enabled` | Whether qmd search is available | `false` |

## Usage

Invoke with `/memo` or `/memo [subcommand]`:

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
| `/memo note doc [title]` | Create a cross-project document (howto/runbook/ref/arch/conv) |
| `/memo search [query]` | Search all notes (hybrid: qmd + DAG traversal) |
| `/memo sync` | Manually sync to git |
| `/memo init` | Initialize directory for current project |
| `/memo summary` | Create weekly summary |
| `/memo handoff create <title>` | Create a context handoff packet |
| `/memo handoff list` | List handoff packets for current project |
| `/memo handoff show <id>` | Show a handoff packet |
| `/memo paper add <input>` | Add a paper note (DOI, arXiv ID, or title) |
| `/memo paper list [filters]` | List papers by stage, topic, project, year |
| `/memo paper show <key>` | Show a paper note by citation key |
| `/memo paper update <key>` | Update paper stage, depth, or content |
| `/memo focus` | Show the focus board |
| `/memo focus add <title>` | Add a focus item |
| `/memo focus done <title>` | Mark a focus item as done |
| `/memo focus move <title> <stage>` | Move item between stages (active/next-up/blocked/done) |
| `/memo focus edit <title>` | Edit a focus item |
| `/memo focus clear-done` | Clear completed items |

### Example Workflow

```
# Initialize project structure
> /memo init

# Start daily log
> /memo today

# Log work throughout the day
> /memo note daily

# Create research note for a deep dive
> /memo note research caching-strategies

# Create cross-project doc
> /memo note doc deployment-checklist

# Search across all projects
> /memo search "authentication flow"

# Create handoff for next session
> /memo handoff create "auth refactor progress"

# Session ends → auto-sync commits and pushes
```

### Paper Management

```
# Add a paper by arXiv ID — metadata fetched automatically
> /memo paper add 1706.03762

# Add by DOI
> /memo paper add 10.1038/nature12373

# Add by title (manual metadata entry)
> /memo paper add "Attention Is All You Need"

# List all papers (grouped by reading stage)
> /memo paper list

# Filter by stage, topic, project, or year
> /memo paper list stage=reading
> /memo paper list topic=transformers project=my-project

# Show a specific paper note
> /memo paper show vaswani-2017-attention

# Update reading stage (moves entries between hub sections)
> /memo paper update vaswani-2017-attention reading_stage=read reading_depth=deep

# Update scores and project relevance
> /memo paper update vaswani-2017-attention relevance_score=5 related_projects=[my-project]
```

### Focus Board

```
# Show your current focus board
> /memo focus

# Add a focus item (defaults to Next Up)
> /memo focus add "Implement caching layer"

# Move to Active (max 3 active items)
> /memo focus move "caching" active

# Mark as done
> /memo focus done "caching"

# Move to Blocked with reason
> /memo focus move "deployment" blocked

# Clear completed items
> /memo focus clear-done
```

The focus board is a single file at `global/focus.md` with four lanes: **Active** (max 3), **Next Up**, **Blocked**, and **Done**. It tracks cross-project priorities independent of daily logs.

## Memory Repository Structure

```
memory-repo/
├── home.md                          # Global index
├── projects/
│   └── <project>/
│       ├── <project-slug>.md        # Project hub (overview + Dataview dashboards)
│       ├── daily/
│       │   ├── <project-slug>-daily.md   # Daily hub (index of all daily logs)
│       │   ├── 2026-01-19.md
│       │   └── 2026-01-20.md
│       ├── research/
│       │   ├── <project-slug>-research.md  # Research hub
│       │   └── <topic>.md
│       ├── planning/
│       │   ├── <title>.md
│       │   └── decisions/
│       │       └── adr-NNN-<title>.md
│       ├── checklists/
│       │   └── <title>.md
│       ├── summaries/
│       │   └── YYYY-WNN.md
│       └── handoffs/
│           ├── index.md
│           └── <handoff-id>.md
├── papers/                          # Academic paper notes (global)
│   ├── papers-hub.md                # Papers index by reading stage
│   ├── reading-list.md              # Reading queue kanban
│   └── notes/
│       └── <citation-key>.md        # Individual paper notes
├── docs/                            # Cross-project documents
│   ├── global-docs.md               # Docs hub
│   ├── howto-<slug>.md
│   ├── runbook-<slug>.md
│   ├── ref-<slug>.md
│   ├── arch-<slug>.md
│   └── conv-<slug>.md
└── global/
    ├── learnings.md                 # Cross-project insights
    ├── patterns.md                  # Reusable patterns
    └── focus.md                     # Global focus board (kanban)
```

## Templates

All notes use YAML frontmatter:

```yaml
---
title: "Human-readable title"
type: research
date: "2026-01-19"
project: "my-project"
status: draft
tags:
  - research
  - caching
aliases: []
---
```

Available templates (in `templates/`):

| Template | Use Case |
|----------|----------|
| `daily-log.md` | Daily work journal with timestamped entries |
| `daily-hub.md` | Index of daily logs per project |
| `research.md` | Technical research and exploration |
| `implementation-plan.md` | Feature implementation plans |
| `checklist.md` | Task checklists with status tracking |
| `adr.md` | Architecture Decision Records |
| `doc.md` | Cross-project documentation |
| `docs-hub.md` | Global documentation index |
| `project-index.md` | Project overview with Dataview dashboards |
| `weekly-summary.md` | Weekly work summaries |
| `handoff.md` | Context transfer packets for agent handoffs |
| `paper.md` | Academic paper notes with rich metadata |
| `papers-hub.md` | Global papers index by reading stage |
| `reading-list.md` | Reading queue kanban board |
| `project-papers-index.md` | Per-project paper index (projection) |
| `focus.md` | Global focus board (kanban) |

## Hub System

Hubs are curated index files that serve as navigation entry points:

- **Project hub** (`<project-slug>.md`) — Overview, key docs, Dataview dashboards
- **Daily hub** (`<project-slug>-daily.md`) — Index of all daily logs
- **Research hub** (`<project-slug>-research.md`) — Index of research notes
- **Docs hub** (`global-docs.md`) — Cross-project docs organized by type
- **Papers hub** (`papers-hub.md`) — All papers organized by reading stage
- **Reading list** (`reading-list.md`) — Reading queue with stage-based sections
- **Project papers index** (`<project-slug>-papers.md`) — Per-project paper projections
- **Focus board** (`focus.md`) — Global cross-project attention kanban

Notes link back to their hub via `## Related` sections with wiki-links. Hubs are auto-created when the first note of that type is written.

## Search

### Dual Search Strategy

The skill uses an adaptive strategy depending on query intent:

**qmd-primary** — For precision lookups, keyword matches, cross-project scans:
```bash
qmd search "query" -c memory-notebook --md -n 10    # BM25 keyword
qmd vsearch "query" -c memory-notebook --md -n 10   # Semantic vector
qmd query "query" -c memory-notebook --md -n 10     # Hybrid (BM25 + vector + re-ranking)
```

**DAG-primary** — For relationship discovery, context assembly, link-following:
- Hub-first graph traversal via the `notebook-searcher` sub-agent
- Reads hubs → extracts wiki-links → follows to linked notes → scans backlinks
- Timeline mode for date-based queries

**Hybrid** — qmd finds candidates, DAG expands context around matches.

### Setup qmd

```bash
bash ~/.claude/skills/memory-notebook/scripts/setup-qmd.sh
```

Requires [bun](https://bun.sh/) runtime. The script installs qmd, registers the memory repo as a collection, and builds the search index.

## Sync & Conflict Handling

### Auto-Sync Pipeline (Stop Hook)

1. Detect changes in memory repo
2. Acquire PID-based lock (timeout: configurable)
3. Commit: `Auto-sync: [project] - [date] [time]`
4. Pull with rebase + autostash (retries on failure)
5. On conflict: abort rebase → create recovery branch (`sync-conflict/<host>-<ts>`) → write marker file
6. Push to origin
7. Update qmd index + optionally rebuild vectors

### Session Start (SessionStart Hook)

1. Pull latest changes (non-blocking, with timeout)
2. Update qmd search index
3. Show status: project name, today's log exists, open handoffs

## Obsidian Compatibility

Notes are designed for Obsidian while remaining readable as raw markdown:

- **Wiki-links** — Vault-absolute paths: `[[projects/my-project/research/topic|Display Name]]`
- **Dataview queries** — Dynamic tables in hub files for sortable, filterable views
- **Callout blocks** — `[!info]`, `[!warning]`, `[!question]`, `[!todo]` for key decisions and action items
- **Mermaid diagrams** — Architecture and flow diagrams with adjacent text explanations
- **Tags in frontmatter only** — No inline `#tags` in body text

## Project Detection

Projects are detected in priority order:
1. Git remote URL (extracts repo name from origin)
2. `.claude/project.json` name field
3. Current directory name
4. Aliases from `project_aliases` config

## Paper Management

Manage academic paper notes with automatic metadata retrieval and reading pipeline tracking.

### How It Works

1. **Add a paper** — Provide a DOI, arXiv ID, or title. Metadata (authors, year, venue) is fetched automatically via BBT JSON-RPC (Zotero), CrossRef API, or arXiv API, with graceful fallback to manual entry.
2. **Citation key** — Auto-generated as `firstauthor-year-slug` (e.g., `vaswani-2017-attention`). Dedup checks (DOI → arXiv → title similarity → filename) prevent duplicates.
3. **Paper note** — Created at `papers/notes/<citation-key>.md` with rich frontmatter and structured sections (TL;DR, Method, Evidence, Limitations, Critical Notes, etc.).
4. **Hub updates** — Papers hub, reading list, and project indexes are auto-updated. Entries are organized by reading stage.

### Reading Pipeline

Papers progress through stages, each with depth-driven section requirements:

| Stage | Description |
|-------|-------------|
| `backlog` | Identified but not yet read |
| `screening` | Abstract/intro reviewed |
| `reading` | Currently reading |
| `read` | Finished reading |
| `synthesized` | Notes integrated into research |

| Depth | Required Sections |
|-------|-------------------|
| `skim` | TL;DR |
| `deep` | TL;DR, Problem & Contributions, Method, Evidence |
| `critical` | All sections |

### Zotero Integration

- PDFs managed by Zotero — not stored in git
- Better BibTeX JSON-RPC for metadata lookup (graceful fallback if unavailable)
- Frontmatter fields: `pdf_local`, `zotero_uri`, `zotero_citekey`, `zotero_key`

### Knowledge Relations

Paper notes support typed relations: `cites::`, `extends::`, `improves::`, `combines::`, `compares::`, `same_topic::`, `contradicts::`, `replicates::`

### Project Projections

Each project can have a papers index at `projects/<project>/research/<slug>-papers.md` that filters the global paper library by `related_projects`. Created automatically when a paper is tagged with that project.

### Roadmap

- `/memo paper link` — Relation management between papers
- `/memo paper import-bib` — BibTeX batch import
- `/memo survey <topic>` — Generate literature reviews from collected notes
- Topic clusters (`papers/topics/`) and method lineage (`papers/lineage/`)

## Uninstall

```bash
./uninstall.sh
```

Removes the skill files but keeps your memory repository intact.

## Troubleshooting

### Skill not loading

```bash
ls ~/.claude/skills/memory-notebook/
# Should show: SKILL.md, config.json, scripts/, templates/, agents/, references/
```

### Config not found

```bash
cp config.example.json ~/.claude/skills/memory-notebook/config.json
# Edit with your memory repo path
```

### Auto-sync not working

1. Check `auto_sync` is `true` in config
2. Ensure memory repo has a remote: `cd <memory_repo> && git remote -v`
3. Check script permissions: `chmod +x ~/.claude/skills/memory-notebook/scripts/*.sh`
4. Verify hooks in `~/.claude/settings.json`
5. Test manually: `~/.claude/skills/memory-notebook/scripts/auto-sync.sh`

### Sync conflicts

If auto-sync hits a rebase conflict, it creates a recovery branch (`sync-conflict/<host>-<ts>`) and writes a marker file to `.sync-state/` with recovery instructions. Resolve manually, then delete the marker.

### qmd not working

1. Check `qmd_enabled` is `true` in config
2. Verify qmd is installed: `qmd --version`
3. Check collection exists: `qmd collection list`
4. Rebuild index: `qmd update -c memory-notebook && qmd embed -c memory-notebook`

## License

MIT License — see [LICENSE](LICENSE) file.
