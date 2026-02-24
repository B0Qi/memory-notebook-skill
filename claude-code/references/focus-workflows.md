# Focus Workflows

## Focus Board Path

The focus board is a single file at `global/focus.md` in the memory repo. Create it from `templates/focus.md` if it does not exist.

## Item Entry Format

```
- **Item Title** | `project-a`, `project-b` — One-line description *(since YYYY-MM-DD)*
```

With optional wiki-link for projects that have hubs:

```
- **Item Title** | [[projects/foo/foo|foo]], `project-b` — One-line description *(since YYYY-MM-DD)*
```

Done items use `done` instead of `since`:

```
- **Item Title** | `project-a` — Description *(done YYYY-MM-DD)*
```

## `/memo focus` (show)

1. Read `global/focus.md`.
2. If the file does not exist, report: "No focus board yet. Use `/memo focus add` to create one."
3. Display the board contents organized by section.
4. Show a count summary line: `Active: N/3 | Next Up: N | Blocked: N | Done: N`

Display format example:

```
Focus Board (2/3 active)

ACTIVE
  1. **Nile Phase 3** | nile_log, nile2 — Density attribution + ClickHouse microstructure (since 2026-02-18)
  2. **Skill Focus Board** | my-skills — Add kanban focus tracking (since 2026-02-23)

NEXT UP
  3. **Paper: Attention Survey** | Casimir — Read and synthesize attention mechanism survey (since 2026-02-22)

BLOCKED
  (none)

DONE (recent)
  4. **Setup CI/CD** | Stellar — Configure GitHub Actions (done 2026-02-19)
```

## `/memo focus add <title>`

### Input

Required: title (string).
Optional (ask if not provided inline):
- **projects** — comma-separated project names (suggest current project if detected)
- **description** — one-line description
- **stage** — `active` or `next-up` (default: `next-up`)

### Workflow

1. Ensure `global/focus.md` exists — create from `templates/focus.md` if missing.
2. Ensure `home.md` contains `[[global/focus|Focus Board]]` in `## Related`. Add once if missing.
3. Get current date: `date "+%Y-%m-%d"`.
4. **Dedup check**: scan all sections for an entry with the same bold title (case-insensitive). If found, report the existing entry and its stage; ask the user whether to move it or skip.
5. If target stage is `active`, count existing Active items. If already 3:
   - Show the 3 active items.
   - Ask: "Active is full (3/3). Move an item out first, or add to Next Up instead?"
   - Do NOT exceed the limit.
6. Format the entry line using the item entry format above.
7. Append the entry under the target section header — after the last existing entry or after the HTML comment if the section is empty.

### Project detection

If the user doesn't specify projects, suggest the currently detected project name but always confirm.

## `/memo focus done <title>`

1. Read `global/focus.md`.
2. Find the entry matching `<title>` — case-insensitive substring match on the bold title. Search Active first, then Next Up, then Blocked.
3. If not found, report: "No focus item matching '<title>' found."
4. If multiple matches, show all and ask the user to disambiguate.
5. If found:
   a. Remove the entry line from its current section.
   b. Replace `*(since YYYY-MM-DD)*` with `*(done YYYY-MM-DD)*` using today's date.
   c. Prepend (not append) the entry to `## Done` — newest completions at top.
6. **Prune**: if Done section has more than 10 entries, remove the oldest ones (bottom of the list).

## `/memo focus move <title> <target-stage>`

Valid target stages: `active`, `next-up`, `blocked`, `done`.

1. Read `global/focus.md`.
2. Find the entry matching `<title>` (same matching as `done`).
3. If not found, report error.
4. If target is `active`, enforce the max-3 limit (same logic as `add`).
5. If target is `done`, apply the same logic as `/memo focus done`.
6. Remove the entry from its current section.
7. Append to the target section (prepend for Done).
8. If moving to `blocked` and the entry has no blocking reason, ask the user for one and update the description.

## `/memo focus edit <title>`

1. Find the entry matching `<title>`.
2. Show the current entry.
3. Ask the user what to change: title, description, or projects.
4. Edit the entry line in place.

## `/memo focus clear-done`

1. Count entries in `## Done`.
2. Confirm with the user: "Clear N completed items from Done?"
3. If confirmed, remove all entries from `## Done` (keep the section header and HTML comment).

## AI Behavior Rules

1. **Never auto-add items.** Only add when the user explicitly runs `/memo focus add`.
2. **Never auto-complete items.** Even if the user finishes work related to a focus item, do NOT mark it done unless they explicitly run `/memo focus done`.
3. **Never auto-link** focus items to daily logs or session starts.
4. When adding, if the user is currently in a project, suggest that project name but always confirm.
5. Keep the board concise — each item is one line (two with optional indented detail), not a paragraph.
