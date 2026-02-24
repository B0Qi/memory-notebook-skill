# Note Conventions

## Frontmatter Rules

**MUST use standard YAML frontmatter.** Do NOT use bold pseudo-metadata (`**Date**: ...` or `**日期**: ...`). If editing an existing file that uses non-standard metadata, convert it to YAML frontmatter first.

Minimum required schema for all notes:

```yaml
---
title: "Human-readable title"
type: research          # research|daily|doc|implementation-plan|adr|checklist|weekly-summary|project-index|daily-index|docs-index|research-index|paper|papers-index|reading-list|focus-board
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
- Papers use `project: global` and MUST include: `citation_key`, `authors`, `year`, `venue`, `reading_stage` (backlog|screening|reading|read|synthesized), `reading_depth` (skim|deep|critical), `relevance_score`, `quality_score`, `topics: []`, `methods: []`, `related_projects: []`
- Use `status: draft` for new notes, update to `completed` when finalized

## Wiki-link Rules

When creating a new note:

1. Include a `## Related` section.
2. Always include the project hub link: `[[projects/<project>/<project-slug>|<project>]]`.
   - For docs (cross-project), include the docs hub instead: `[[docs/global-docs|Docs]]`.
   - For papers, include the papers hub `[[papers/papers-hub|Papers]]` and reading list `[[papers/reading-list|Reading List]]`.
   - If a doc relates to specific projects, also add those project hub links.
3. When referencing existing notes, add wiki-links using vault-absolute paths: `[[projects/.../note-slug|Display Name]]` or `[[docs/...|Display Name]]`.
4. Do not create wiki-links to files that do not exist.

## Naming Rules

- All file names MUST use **kebab-case**: `my-research-topic.md`
- Do NOT use snake_case (`my_research_topic.md`) or spaces
- File names are slugs; use `title` in frontmatter for the human-readable name

## Tag Conventions

See `~/.claude/skills/memory-notebook/references/tag-registry.md` for standard tags.

Common tags: `decision`, `blocker`, `learning`, `todo`, `question`

For frontmatter `tags`, do not include the `#` prefix (e.g., `tags: [research, decision]`).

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
