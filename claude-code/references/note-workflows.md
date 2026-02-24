# Note Workflows

## Note Type → Path Routing

| Type | Path |
|------|------|
| Daily log | `projects/[project]/daily/YYYY-MM-DD.md` |
| Research | `projects/[project]/research/[topic].md` |
| Plan | `projects/[project]/planning/[title].md` |
| ADR | `projects/[project]/planning/decisions/adr-NNN-[title].md` |
| Checklist | `projects/[project]/checklists/[title].md` |
| Weekly summary | `projects/[project]/summaries/YYYY-WNN.md` |
| Doc (cross-project) | `docs/[doc_type]-[slug].md` |
| Paper | `papers/notes/[citation-key].md` |
| Focus board | `global/focus.md` |

## Template Variables

| Variable | Source |
|----------|--------|
| `{{DATE}}` | `date "+%Y-%m-%d"` |
| `{{TIME}}` | `date "+%H:%M"` |
| `{{SESSION_ID}}` | Claude session ID (daily logs `session_id` frontmatter) |
| `{{PROJECT}}` | Detected project name |
| `{{PROJECT_SLUG}}` | Kebab-case slug: lowercase, replace non-alnum with `-`, trim/collapse |
| `{{TITLE}}` | User-provided title |
| `{{TOPIC}}` | User-provided topic |
| `{{DOC_TYPE}}` | `howto`, `runbook`, `ref`, `arch`, or `conv` |
| `{{NUMBER}}` | ADR sequence number |
| `{{WEEK_NUMBER}}` | ISO week number |
| `{{YEAR}}` | Year |
| `{{WEEK_START}}` | Start date of the week |
| `{{WEEK_END}}` | End date of the week |
| `{{REPO_PATH}}` | Project repo absolute path |
| `{{REMOTE_URL}}` | Git remote URL |
| `{{CITATION_KEY}}` | Paper citation key (firstauthor-year-slug) |
| `{{AUTHORS}}` | Paper authors (YAML list or comma-separated) |
| `{{VENUE}}` | Paper venue (journal/conference) |
| `{{DOI}}` | Paper DOI |
| `{{ARXIV_ID}}` | Paper arXiv ID |

## Post-Create Checklist (all note types)

1. Load template from `~/.claude/skills/memory-notebook/templates/`
2. **Get real date/time using bash** (never guess or make up times):
   ```bash
   date "+%Y-%m-%d"  # DATE
   date "+%H:%M"     # TIME
   ```
3. Replace all template variables
4. Ensure project hub exists at `projects/<project>/<project-slug>.md` — create from `project-index.md` template if missing
5. Write a `## Related` section with project hub link: `[[projects/<project>/<project-slug>|<project>]]`
6. Update the relevant hub (do not re-append if entry already exists)
7. If file exists (e.g., daily log), append instead of overwriting

### Hub Notes (use unique filenames for graph clarity)

| Hub | Path | Template |
|-----|------|----------|
| Project hub | `projects/<project>/<project-slug>.md` | `project-index.md` |
| Research hub | `projects/<project>/research/<project-slug>-research.md` | _(inline schema below)_ |
| Daily hub | `projects/<project>/daily/<project-slug>-daily.md` | `daily-hub.md` |
| Docs hub | `docs/global-docs.md` | `docs-hub.md` |
| Papers hub | `papers/papers-hub.md` | `papers-hub.md` |
| Reading list | `papers/reading-list.md` | `reading-list.md` |
| Project papers index | `projects/<project>/research/<project-slug>-papers.md` | `project-papers-index.md` |
| Focus board | `global/focus.md` | `focus.md` |

## Type-Specific Rules

### Research Notes

Append a one-line entry to the research hub at `projects/<project>/research/<project-slug>-research.md`:

```markdown
- [[projects/<project>/research/<slug>|<title>]] — <one-sentence summary> (<date>, <status>)
```

Create the research hub if it does not exist, using this structure:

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

Body:

```markdown
# <PROJECT> Research Notes

<!-- Auto-appended by /memo note research -->

## Related
- [[projects/<project>/<project-slug>|<project>]]
```

Do not re-append if an entry linking to this note already exists.

### Daily Logs

1. Ensure the daily hub exists at `projects/<project>/daily/<project-slug>-daily.md` (create from `daily-hub.md` template if missing).
2. Check if `[memory_repo]/projects/[project]/daily/[today].md` exists.
3. If not, create from the `daily-log.md` template.
4. If exists, append new entry with timestamp.
5. Append an entry in the daily hub if missing:
   ```markdown
   - [[projects/<project>/daily/<YYYY-MM-DD>|<YYYY-MM-DD>]]
   ```
6. If a new daily log was created, add **Prev/Next links**:
   - Find the most recent existing daily log date before today by listing `YYYY-MM-DD.md` files (exclude the daily hub file).
   - If found, add to today's `## Related`: `- Prev: [[projects/<project>/daily/<prev-date>|<prev-date>]]`
   - Add to the previous day's `## Related`: `- Next: [[projects/<project>/daily/<today-date>|<today-date>]]`
   - Do not add duplicate Prev/Next links.

### Docs (Cross-Project)

1. Ask the user for `doc_type` if not provided: `howto`, `runbook`, `ref`, `arch`, or `conv`.
2. Target path: `docs/<doc_type>-<slug>.md`.
3. Ensure docs hub exists at `docs/global-docs.md` (create from `docs-hub.md` template if missing).
4. Append an entry under the matching `## <section>` in the docs hub (do not re-append):
   - `howto` → `## How-To`
   - `runbook` → `## Runbooks`
   - `ref` → `## Reference`
   - `arch` → `## Architecture`
   - `conv` → `## Conventions`
5. Entry format:
   ```markdown
   - [[docs/<doc_type>-<slug>|<title>]] — <one-sentence summary> (<date>, <status>)
   ```
6. If the doc relates to specific projects, add project hub links to `## Related` and list project names in `related_projects` frontmatter.
7. For each project in `related_projects`, cross-reference in that project's hub: prefer `## Key Documentation` if it exists; otherwise `## Related`.
8. Ensure `home.md` contains a link to the docs hub: `[[docs/global-docs|Docs]]`. Add once if missing.
9. The `project` field in doc frontmatter is always `global`.

### Papers

1. Ensure the papers hub exists at `papers/papers-hub.md` (create from `papers-hub.md` template if missing).
2. Ensure the reading list exists at `papers/reading-list.md` (create from `reading-list.md` template if missing).
3. Create paper note at `papers/notes/<citation-key>.md` from `paper.md` template.
4. Append entry in papers hub under the matching `## <reading_stage>` section:
   ```markdown
   - [[papers/notes/<citation-key>|<short-title>]] — <authors> (<year>) <venue>
   ```
5. Append entry in reading list under the matching `## <reading_stage>` section:
   ```markdown
   - [[papers/notes/<citation-key>|<short-title>]] — <authors> (<year>)
   ```
6. Run dedup check before creating (DOI → arXiv → title similarity → filename).
7. For each project in `related_projects`:
   - Ensure project papers index exists at `projects/<project>/research/<project-slug>-papers.md` (create from `project-papers-index.md` template if missing)
   - Append entry under `## Papers`
8. Ensure `home.md` contains `[[papers/papers-hub|Papers]]`. Add once if missing.
9. Do not re-append if an entry linking to this note already exists.

See `references/paper-workflows.md` for full add/list/show/update workflows.

### Focus Board

1. The focus board is a single file at `global/focus.md`. Create from `focus.md` template if missing.
2. Ensure `home.md` contains `[[global/focus|Focus Board]]`. Add once if missing.
3. See `references/focus-workflows.md` for full add/show/done/move workflows.

### Other Types

- **ADR**: Use `adr.md` template. Number sequentially (`adr-NNN-[title].md`).
- **Plan**: Use `implementation-plan.md` template.
- **Checklist**: Use `checklist.md` template.
- **Weekly summary**: Use `weekly-summary.md` template. Path: `projects/[project]/summaries/YYYY-WNN.md`.

## Daily Log Workflow (end-to-end)

1. Read config to get `memory_repo` path
2. Detect project name
3. Ensure the project hub exists (create from `project-index.md` if missing)
4. Ensure the daily hub exists (create from `daily-hub.md` if missing)
5. Check if today's daily log exists
6. If not, create from `daily-log.md` template
7. If exists, append new entry with timestamp
8. Ensure the daily hub contains an entry for today (append if missing)
9. If new file, add Prev/Next links (see Daily Logs rules above)
