---
name: memo
version: "1.1.0"
description: This skill should be used when the user asks to "write a note", "log my work", "search my notes", "sync memory", "add to notebook", "create a daily log", "track what I did", mentions "memory notebook", or discusses cross-project documentation.
user-invocable: true
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - Grep
  - Task
---

# Memory Notebook Skill

A skill for managing markdown notebooks across projects, with automatic sync to a git repository.

## Configuration

The memory repo location is configured in `~/.claude/skills/memory-notebook/config.json`:

```json
{
  "memory_repo": "/path/to/your/memory-notebook-repo",
  "auto_sync": true,
  "default_branch": "main"
}
```

Read the config to get the memory repo path before any operation.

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
| `/memo search [query]` | Search all notes using sub-agent |
| `/memo sync` | Manually sync to git |
| `/memo init` | Initialize directory for current project |
| `/memo summary` | Create weekly summary |

## How to Use This Skill

### Step 1: Read Configuration

Always start by reading the config file to get the memory repo path:

```bash
cat ~/.claude/skills/memory-notebook/config.json
```

Store the `memory_repo` value for subsequent operations.

### Step 2: Detect Project Name

Use the detect-project.sh script:

```bash
bash ~/.claude/skills/memory-notebook/scripts/detect-project.sh
```

Or manually detect using this priority:
1. Extract repo name from `git remote get-url origin`
2. Check `.claude/project.json` for name field
3. Use current directory name

### Step 3: Perform Operations

#### Creating Notes

1. Determine note type and target path within memory_repo:
   - Daily logs: `projects/[project]/daily/YYYY-MM-DD.md`
   - Research: `projects/[project]/research/[topic].md`
   - Plans: `projects/[project]/planning/[title].md`
   - ADRs: `projects/[project]/planning/decisions/adr-NNN-[title].md`
   - Checklists: `projects/[project]/checklists/[title].md`
   - Weekly summaries: `projects/[project]/summaries/YYYY-WNN.md`

2. Load template from `~/.claude/skills/memory-notebook/templates/`

3. **Get real date/time using bash** (IMPORTANT: never guess or make up times):
   ```bash
   date "+%Y-%m-%d"  # For DATE
   date "+%H:%M"     # For TIME
   ```

4. Replace template variables:
   - `{{DATE}}` - Current date from `date "+%Y-%m-%d"`
   - `{{TIME}}` - Current time from `date "+%H:%M"`
   - `{{PROJECT}}` - Detected project name
   - `{{TITLE}}` - User-provided title
   - `{{TOPIC}}` - User-provided topic

5. Write related links in a `## Related` section:
   - Always include project index: `[[projects/<project>/index|<project>]]`
   - When referencing existing notes, use vault-absolute wiki-links: `[[projects/.../note-slug|Display Name]]`
   - Do not create wiki-links to files that do not exist

6. If creating a **research note**, append a one-line entry to `research/index.md`:
   ```markdown
   - [[projects/<project>/research/<slug>|<title>]] — <one-sentence summary> (<date>, <status>)
   ```
   Create `research/index.md` if it does not exist.

7. If file exists (e.g., daily log), append instead of overwriting

#### Daily Log Workflow

1. Read config to get memory_repo path
2. Detect project name
3. Check if `[memory_repo]/projects/[project]/daily/[today].md` exists
4. If not, create from template
5. If exists, append new entry with timestamp

#### Searching Notes

**If qmd is available** (check with `command -v qmd`):

1. Run search using qmd CLI:
   ```bash
   # Fast keyword search (BM25)
   qmd search "[query]" -c memory-notebook --md -n 10

   # Semantic vector search
   qmd vsearch "[query]" -c memory-notebook --md -n 10

   # Hybrid search (BM25 + vector + query expansion + re-ranking, most accurate)
   qmd query "[query]" -c memory-notebook --md -n 10
   ```
2. Default to `qmd search` for speed. Use `qmd query` when the user requests deep/thorough search.
3. Use `--md` output format for readable results.

**If qmd is not available** (fallback):

Use the Task tool with the `notebook-searcher` sub-agent:
- First search current project directory
- Then search related projects
- Finally search global/ directory

#### Syncing to Git

1. cd to memory_repo
2. Check for uncommitted changes: `git status --porcelain`
3. If changes: `git add -A && git commit -m "..." && git push`

#### Initializing New Projects

1. Detect project name
2. **ASK USER TO CONFIRM** the project name
3. Create directory structure in memory_repo:
   ```
   projects/[project-name]/
   ├── index.md
   ├── daily/
   ├── research/
   ├── planning/
   │   └── decisions/
   ├── checklists/
   └── summaries/
   ```
4. Generate index.md from project-index template

## Templates

Templates are at: `~/.claude/skills/memory-notebook/templates/`

- `daily-log.md` - Daily work log
- `research.md` - Technical research notes
- `implementation-plan.md` - Implementation plans
- `checklist.md` - Task checklists
- `adr.md` - Architecture Decision Records
- `weekly-summary.md` - Weekly summaries
- `project-index.md` - Project overview/index

## Memory Repo Structure

```
[memory_repo]/
├── projects/
│   ├── [project-1]/
│   │   ├── index.md
│   │   ├── daily/
│   │   ├── research/
│   │   │   ├── index.md
│   │   │   ├── assets/
│   │   │   └── [topic].md
│   │   ├── planning/
│   │   │   └── decisions/
│   │   ├── checklists/
│   │   └── summaries/
│   └── [project-2]/
├── global/
│   ├── learnings.md
│   └── patterns.md
└── index.md
```

## Tag Conventions

See `~/.claude/skills/memory-notebook/references/tag-registry.md` for standard tags.

Common tags: `decision`, `blocker`, `learning`, `todo`, `question`

For frontmatter `tags`, do not include the `#` prefix (for example: `tags: [research, decision]`).

## Wiki-link Rules

When creating a new note:

1. Include a `## Related` section.
2. Always include the project index link: `[[projects/<project>/index|<project>]]`.
3. When referencing existing notes, add wiki-links using vault-absolute paths: `[[projects/.../note-slug|Display Name]]`.
4. Do not create wiki-links to files that do not exist.

## Frontmatter Rules

**MUST use standard YAML frontmatter.** Do NOT use bold pseudo-metadata (`**Date**: ...` or `**日期**: ...`). If editing an existing file that uses non-standard metadata, convert it to YAML frontmatter first.

Minimum required schema for all notes:

```yaml
---
title: "Human-readable title"
type: research          # research|daily|implementation-plan|adr|checklist|weekly-summary
date: "YYYY-MM-DD"
project: "project-name"
tags:
  - tag1
  - tag2
status: draft           # draft|active|completed|archived
aliases: []
---
```

Rules:
- `tags` MUST be a YAML list, without `#` prefix
- `aliases` MUST be a YAML list (even if empty)
- Research notes MUST also include `topic: "slug"`
- Use `status: draft` for new notes, update to `completed` when finalized

## Naming Rules

- All file names MUST use **kebab-case**: `my-research-topic.md`
- Do NOT use snake_case (`my_research_topic.md`) or spaces
- File names are slugs; use `title` in frontmatter for the human-readable name

## Assets and Images

When a note includes images, charts, or other binary files:

1. Store assets in an `assets/` subdirectory next to the note:
   ```
   research/
     assets/
       equity-curves.png
       comparison-chart.png
     my-research.md
   ```
2. Reference images using standard markdown (GitHub-compatible):
   ```markdown
   ![Equity Curves](assets/equity-curves.png)
   ```
3. Create the `assets/` directory if it does not exist
4. Name image files in kebab-case matching their content
