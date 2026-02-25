# Operations

## Syncing to Git

1. `cd` to `memory_repo`
2. Pull remote changes first: `git pull --rebase --autostash origin <default_branch>`
   - If rebase conflict: abort (`git rebase --abort`), warn user, and skip push
3. Check for uncommitted changes: `git status --porcelain`
4. If changes: `git add -A && git commit -m "..." && git push`

## Initializing New Projects

1. Detect project name
2. **ASK USER TO CONFIRM** the project name
3. Create directory structure in `memory_repo`:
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
4. Generate `[project-slug].md` from `project-index.md` template
5. Ensure `home.md` contains a link to the new project: `[[projects/<project>/<project-slug>|<project>]]`. Add it once if missing.

## Creating Handoff Packets

1. Read config to get `memory_repo`
2. Detect project name
3. Create directory if needed:
   ```bash
   mkdir -p "[memory_repo]/projects/[project]/handoffs"
   ```
4. Generate handoff ID in kebab-case:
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

## Listing Handoff Packets

1. Detect project name and handoff directory:
   - `[memory_repo]/projects/[project]/handoffs/`
2. Scan `*.md` handoff files
3. Read frontmatter fields (`id`, `status`, `date`, `title`)
4. Show a compact list sorted by date (newest first), including status/title/date
5. If no handoffs exist, report that clearly

## Showing a Handoff Packet

Read the handoff file by ID from `[memory_repo]/projects/[project]/handoffs/[handoff-id].md` and display its contents.
