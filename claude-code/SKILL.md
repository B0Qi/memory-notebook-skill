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
| `/memo note doc [title]` | Create a cross-project document |
| `/memo search [query]` | Search all notes using sub-agent |
| `/memo sync` | Manually sync to git |
| `/memo init` | Initialize directory for current project |
| `/memo summary` | Create weekly summary |
| `/memo handoff create <title>` | Create a lightweight context handoff packet |
| `/memo handoff list` | List handoff packets for current project |
| `/memo handoff show <id>` | Show one handoff packet by ID |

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
   - Docs (cross-project): `docs/[doc_type]-[slug].md`

2. Load template from `~/.claude/skills/memory-notebook/templates/`

3. **Get real date/time using bash** (IMPORTANT: never guess or make up times):
   ```bash
   date "+%Y-%m-%d"  # For DATE
   date "+%H:%M"     # For TIME
   ```

4. Replace template variables:
   - `{{DATE}}` - Current date from `date "+%Y-%m-%d"`
   - `{{TIME}}` - Current time from `date "+%H:%M"`
   - `{{SESSION_ID}}` - Claude session ID (for `session_id` frontmatter in daily logs)
   - `{{PROJECT}}` - Detected project name
   - `{{PROJECT_SLUG}}` - Kebab-case lowercase slug of `{{PROJECT}}` (for hub filenames and graph-friendly node labels). Derive by lowercasing, replacing any non-alphanumeric sequences with `-`, trimming leading/trailing `-`, and collapsing multiple `-`.
   - `{{TITLE}}` - User-provided title
   - `{{TOPIC}}` - User-provided topic
   - `{{DOC_TYPE}}` - Document type for docs: `howto`, `runbook`, `ref`, `arch`, or `conv`
   - `{{NUMBER}}` - ADR sequence number (for `ADR-{{NUMBER}}`)
   - `{{WEEK_NUMBER}}` - ISO week number (for weekly summaries)
   - `{{YEAR}}` - Year (for weekly summaries)
   - `{{WEEK_START}}` - Start date of the week (for weekly summaries)
   - `{{WEEK_END}}` - End date of the week (for weekly summaries)
   - `{{REPO_PATH}}` - Project repo absolute path (for project index)
   - `{{REMOTE_URL}}` - Git remote URL (for project index)

5. Ensure hub notes exist (use unique hub filenames for graph clarity):
   - Project hub: `projects/<project>/<project-slug>.md`
   - Research hub: `projects/<project>/research/<project-slug>-research.md`
   - Daily hub: `projects/<project>/daily/<project-slug>-daily.md`
   - Docs hub: `docs/global-docs.md` (cross-project, shared by all docs)
   If the project hub file does not exist, create it from the `project-index.md` template.
   If the docs hub does not exist, create it from the `docs-hub.md` template.

6. Write related links in a `## Related` section:
   - Always include project hub: `[[projects/<project>/<project-slug>|<project>]]`
   - When referencing existing notes, use vault-absolute wiki-links: `[[projects/.../note-slug|Display Name]]`
   - Do not create wiki-links to files that do not exist

7. If creating a **research note**, append a one-line entry to the research hub at `projects/<project>/research/<project-slug>-research.md`:
   ```markdown
   - [[projects/<project>/research/<slug>|<title>]] — <one-sentence summary> (<date>, <status>)
   ```
   Create the research hub file if it does not exist. There is no separate template for this hub. When creating it, use this structure:
   ```yaml
   ---
   title: "<PROJECT> Research Index"
   type: research-index
   project: "<PROJECT>"
   date: "<DATE>"
   tags: [index, research]
   status: active
   aliases: []
   ---
   ```
   And this body:
   ```markdown
   # <PROJECT> Research Notes

   <!-- Auto-appended by /memo note research -->

   ## Related
   - [[projects/<project>/<project-slug>|<project>]]
   ```
   Do not re-append if an entry linking to this note already exists in the hub.

8. If creating a **daily log** (new file), update the daily hub at `projects/<project>/daily/<project-slug>-daily.md`:
   1. If the daily hub does not exist, create it from the `daily-hub.md` template.
   2. Append an entry if missing:
      ```markdown
      - [[projects/<project>/daily/<YYYY-MM-DD>|<YYYY-MM-DD>]]
      ```

9. If creating a **doc** (cross-project document):
   1. Ask the user for `doc_type` if not provided: `howto`, `runbook`, `ref`, `arch`, or `conv`.
   2. Target path: `docs/<doc_type>-<slug>.md` (e.g., `docs/howto-server-setup.md`).
   3. Ensure docs hub exists at `docs/global-docs.md` (create from `docs-hub.md` template if missing).
   4. Append an entry under the matching `## <section>` in the docs hub. Do not re-append if an entry linking to this doc already exists in the section.
      - `howto` → `## How-To`
      - `runbook` → `## Runbooks`
      - `ref` → `## Reference`
      - `arch` → `## Architecture`
      - `conv` → `## Conventions`
   5. Entry format:
      ```markdown
      - [[docs/<doc_type>-<slug>|<title>]] — <one-sentence summary> (<date>, <status>)
      ```
   6. If the doc relates to specific projects, add project hub links to the `## Related` section and list project names in `related_projects` frontmatter.
   7. For each project in `related_projects`, add a cross-reference in that project's hub file: prefer appending under `## Key Documentation` if it exists; otherwise append under `## Related`.
   8. Ensure `home.md` contains a link to the docs hub: `[[docs/global-docs|Docs]]`. Add it once if missing.
   9. The `project` field in doc frontmatter is always `global`.

10. If file exists (e.g., daily log), append instead of overwriting

#### Daily Log Workflow

1. Read config to get memory_repo path
2. Detect project name
3. Ensure the project hub exists at `projects/<project>/<project-slug>.md` (create from `project-index.md` template if missing).
4. Ensure the daily hub exists at `projects/<project>/daily/<project-slug>-daily.md` (create from `daily-hub.md` template if missing).
5. Check if `[memory_repo]/projects/[project]/daily/[today].md` exists
6. If not, create today's daily log from the `daily-log.md` template.
7. If exists, append new entry with timestamp
8. Ensure the daily hub contains an entry for today (append if missing).
9. If a new daily log was created, add Prev/Next links:
   - Find the most recent existing daily log date before today by listing files matching `YYYY-MM-DD.md` in `projects/<project>/daily/` (exclude the daily hub file).
   - If found, add to today's `## Related` section: `- Prev: [[projects/<project>/daily/<prev-date>|<prev-date>]]`
   - Also add to the previous day's `## Related` section: `- Next: [[projects/<project>/daily/<today-date>|<today-date>]]`
   - Do not add duplicate Prev/Next links if they already exist.

#### Searching Notes

Use adaptive strategy selection; do not hard-code `qmd available -> qmd only`.

1. Build a quick Query Profile from the user request:
   - `intent`: precision | relationship | context-history | navigational-time | cross-project
   - `scope`: single-project | multi-project | global
   - `recall_need`: low | medium | high
   - `synthesis_need`: low | medium | high
   - `time_dependency`: none | implicit | explicit

2. Choose the initial strategy:
   - **qmd-primary**: precision lookup, global topic scan, or low-synthesis queries
   - **DAG-primary**: relationship discovery, timeline/history, or context assembly
   - **Hybrid**: mixed/ambiguous intent, or when first-pass confidence is low

3. qmd-primary pattern (if qmd is available: `command -v qmd`):
   ```bash
   qmd search "[query]" -c memory-notebook --md -n 10
   qmd query "[query]" -c memory-notebook --md -n 10
   ```
   Prefer `qmd search` for exact, fast lookup; use `qmd query` for deeper recall/reranking.

4. DAG-primary pattern:
   - Use Task tool with `notebook-searcher`.
   - In the prompt, describe search context naturally (for example: "hub-first relationship exploration in project X" or "timeline-focused scan for last week in project Y"), and ask it to follow wiki-links for related context.

5. Hybrid patterns:
   - **qmd -> DAG**: use qmd to get strong candidate notes, then ask `notebook-searcher` to expand from those notes via hubs/`## Related`/backlinks.
   - **DAG -> qmd**: use hub-first traversal to build structure, then use qmd to fill exact facts or broaden cross-project coverage.

6. Quality gate (auto-escalation):
   - If first pass is sparse (especially < 3 useful matches for broad queries), misses timeline anchors, or lacks context synthesis, run a second pass with a different strategy (usually hybrid).
   - If qmd is unavailable, use `notebook-searcher` directly and widen via hub -> links -> grep fallback.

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
   ├── [project-slug].md
   ├── daily/
   ├── research/
   ├── planning/
   │   └── decisions/
   ├── checklists/
   └── summaries/
   ```
4. Generate `[project-slug].md` from project-index template
5. Ensure `home.md` contains a link to the new project: `[[projects/<project>/<project-slug>|<project>]]`. Add it once if missing.

#### Creating Handoff Packets

1. Read config to get `memory_repo`
2. Detect project name
3. Create directory if needed:
   ```bash
   mkdir -p "[memory_repo]/projects/[project]/handoffs"
   ```
4. Generate handoff ID in kebab-case, for example:
   - `handoff-YYYYMMDD-HHMM-[title-slug]`
5. Create file:
   - `[memory_repo]/projects/[project]/handoffs/[handoff-id].md`
6. Load `handoff.md` template and replace variables:
   - `{{DATE}}`, `{{TIME}}`, `{{PROJECT}}`, `{{TITLE}}`, `{{HANDOFF_ID}}`
7. Append one line to `[memory_repo]/projects/[project]/handoffs/index.md` (create if missing):
   ```markdown
   - [ ] [[projects/<project>/handoffs/<handoff-id>|<title>]] — <date> (open)
   ```
8. Run sync (`/memo sync`) so other agents/servers can discover the packet.

#### Listing Handoff Packets

1. Detect project name and handoff directory:
   - `[memory_repo]/projects/[project]/handoffs/`
2. Scan `*.md` handoff files
3. Read frontmatter fields (`id`, `status`, `date`, `title`)
4. Show a compact list sorted by date (newest first), including status/title/date
5. If no handoffs exist, report that clearly

## Templates

Templates are at: `~/.claude/skills/memory-notebook/templates/`

- `daily-log.md` - Daily work log
- `daily-hub.md` - Daily logs hub (auto-appended)
- `research.md` - Technical research notes
- `doc.md` - Cross-project document (howto, runbook, ref, arch, conv)
- `docs-hub.md` - Docs hub (auto-appended by doc_type section)
- `implementation-plan.md` - Implementation plans
- `checklist.md` - Task checklists
- `adr.md` - Architecture Decision Records
- `weekly-summary.md` - Weekly summaries
- `project-index.md` - Project overview/index
- `handoff.md` - Cross-agent context handoff packet

## Memory Repo Structure

```
[memory_repo]/
├── projects/
│   ├── [project-1]/
│   │   ├── [project-slug].md
│   │   ├── daily/
│   │   │   ├── [project-slug]-daily.md
│   │   │   └── YYYY-MM-DD.md
│   │   ├── research/
│   │   │   ├── [project-slug]-research.md
│   │   │   ├── assets/
│   │   │   └── [topic].md
│   │   ├── planning/
│   │   │   └── decisions/
│   │   ├── checklists/
│   │   └── summaries/
│   └── [project-2]/
├── docs/
│   ├── global-docs.md
│   └── [doc_type]-[slug].md
├── global/
│   ├── learnings.md
│   └── patterns.md
└── home.md
```

## Tag Conventions

See `~/.claude/skills/memory-notebook/references/tag-registry.md` for standard tags.

Common tags: `decision`, `blocker`, `learning`, `todo`, `question`

For frontmatter `tags`, do not include the `#` prefix (for example: `tags: [research, decision]`).

## Wiki-link Rules

When creating a new note:

1. Include a `## Related` section.
2. Always include the project hub link: `[[projects/<project>/<project-slug>|<project>]]`.
   - For docs (cross-project), include the docs hub instead: `[[docs/global-docs|Docs]]`.
   - If a doc relates to specific projects, also add those project hub links.
3. When referencing existing notes, add wiki-links using vault-absolute paths: `[[projects/.../note-slug|Display Name]]` or `[[docs/...|Display Name]]`.
4. Do not create wiki-links to files that do not exist.

## Frontmatter Rules

**MUST use standard YAML frontmatter.** Do NOT use bold pseudo-metadata (`**Date**: ...` or `**日期**: ...`). If editing an existing file that uses non-standard metadata, convert it to YAML frontmatter first.

Minimum required schema for all notes:

```yaml
---
title: "Human-readable title"
type: research          # research|daily|doc|implementation-plan|adr|checklist|weekly-summary|project-index|daily-index|docs-index|research-index
date: "YYYY-MM-DD"
project: "project-name"
tags:
  - tag1
  - tag2
status: draft           # draft|active|completed|archived|proposed|in-progress
aliases: []
---
```

Rules:
- `tags` MUST be a YAML list, without `#` prefix
- `aliases` MUST be a YAML list (even if empty)
- Research notes MUST also include `topic: "slug"`
- Docs MUST also include `doc_type: "howto|runbook|ref|arch|conv"` and `related_projects: []`
- Docs use `project: global` (they are cross-project by nature)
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

## Obsidian Rendering Conventions

These conventions ensure notes look great in Obsidian while remaining fully readable as raw markdown for AI agents.

### Callout Blocks

Use Obsidian callout syntax to highlight key information. Callouts render as colored cards in Obsidian and as semantic blockquotes in raw markdown.

**Standard palette** (use ONLY these 4 types):

| Callout | Use When | Obsidian Color |
|---------|----------|----------------|
| `> [!info] Decision: <title>` | A decision was made | Blue |
| `> [!warning] Risk: <title>` | A risk or issue identified | Yellow |
| `> [!question] Open Question` | Unresolved question | Purple |
| `> [!todo] Next Actions` | Action items | Green |

**Format rules:**
- Decision callout body: `**Outcome:**`, `**Rationale:**`, `**Next:**`
- Risk callout body: `**What:**`, `**Mitigation:**`
- Question callout body: plain bullets
- Todo callout body: `- [ ]` checkboxes

**Usage rules:**
- Use callouts ONLY for key decision points, risks, open questions, and action items.
- Do NOT use callouts for general content — overuse dilutes their value.
- Maximum 3-4 callouts per note. A research note might have 1 decision + 1 todo; a daily log might have 0-1.
- Each callout should be self-contained (readable without surrounding context).

### Mermaid Diagrams

Use ```` ```mermaid ```` code blocks for architecture, data flow, and decision diagrams.

**Rules:**
- Every Mermaid diagram MUST have an adjacent text explanation (paragraph before or after) that conveys the same information. The diagram is a visual aid, not a replacement for text.
- Keep diagrams small (≤15 nodes). Large diagrams lose readability in both Obsidian and raw markdown.
- Use in ADRs, implementation plans, and architecture docs. Avoid in daily logs and checklists.
- Prefer `flowchart` and `sequenceDiagram` types (best Obsidian rendering support).

### Inline Tag Ban

- Tags MUST only appear in YAML frontmatter `tags:` field.
- Do NOT use inline `#tag` syntax in note body text.
- If editing an existing note that has inline `#tags` in the body, move them to frontmatter `tags:` and remove from body.
- Exception: `#tag` in code blocks or examples is fine (not parsed by Obsidian).

### Dataview Dynamic Sections

Hub and index templates include `(Dynamic)` sections with Dataview queries. These provide sortable, filterable views in Obsidian.

**Rules:**
- Dataview sections are ADDITIVE — they do NOT replace static auto-appended lists.
- AI agents should use the static sections (e.g., `## Logs`, `## How-To`) as canonical data sources. Ignore Dataview code blocks.
- Do NOT add comment lines (HTML `<!-- -->` or Obsidian `%% %%`) above Dataview blocks — both are visible in Obsidian. The section header and query itself are sufficient for AI understanding.
- When creating hub files from templates, keep the `{{PROJECT}}` placeholders in Dataview `FROM` clauses — they get replaced like any other template variable.
