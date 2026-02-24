# Paper Workflows

## `/memo paper add`

### Input Parsing

Accept any of: DOI, arXiv ID, title string, or URL.

| Input Pattern | Detection | Example |
|---------------|-----------|---------|
| `10.NNNN/...` | DOI | `10.1038/nature12373` |
| `YYMM.NNNNN` | arXiv ID | `1706.03762` |
| `arxiv.org/abs/...` | arXiv URL | `https://arxiv.org/abs/1706.03762` |
| `doi.org/...` | DOI URL | `https://doi.org/10.1038/nature12373` |
| Other string | Title (manual entry) | `Attention Is All You Need` |

### Metadata Retrieval

**Primary: BBT JSON-RPC** (Better BibTeX for Zotero)

```bash
curl -s http://localhost:23119/better-bibtex/json-rpc \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"item.search","params":["DOI_OR_TITLE"]}'
```

If BBT is unavailable (connection refused), fall back gracefully — do NOT error out.

**Fallback chain:**

1. **CrossRef API** (for DOI):
   ```bash
   curl -s "https://api.crossref.org/works/DOI" | jq '.message | {title: .title[0], authors: [.author[] | "\(.given) \(.family)"], year: .created."date-parts"[0][0], venue: ."container-title"[0], doi: .DOI}'
   ```

2. **arXiv API** (for arXiv ID):
   ```bash
   curl -s "http://export.arxiv.org/api/query?id_list=ARXIV_ID"
   ```
   Parse XML response for title, authors, year, abstract.

3. **Manual entry**: Ask user for title, authors, year, venue.

### Citation Key Generation

Format: `firstauthor-year-slug`

- `firstauthor`: Last name of first author, lowercase, ASCII-only (strip diacritics)
- `year`: 4-digit publication year
- `slug`: 1-3 words from title, kebab-case, excluding stop words (the, a, an, of, for, in, on, to, and, with, by, is, are)

Examples:
- Vaswani et al. 2017 "Attention Is All You Need" → `vaswani-2017-attention`
- He et al. 2016 "Deep Residual Learning" → `he-2016-deep-residual`

### Deduplication Check

Before creating a new paper note, check for duplicates in order:

1. **DOI match**: Grep frontmatter `doi:` across `papers/notes/*.md`
2. **arXiv ID match**: Grep frontmatter `arxiv_id:` across `papers/notes/*.md`
3. **Title similarity**: Compare titles — if >80% word overlap (case-insensitive, ignoring stop words), flag as potential duplicate
4. **Filename match**: Check if `papers/notes/<citation-key>.md` already exists

If duplicate found: show existing note path and ask user whether to open it or create anyway.

### Content Retrieval Fallback Chain

For populating paper body sections (TL;DR, Method, etc.), attempt in order:

1. **Zotero full-text** (via BBT JSON-RPC `item.attachments`)
2. **Local PDF** (if `pdf_local` path exists)
3. **DOI landing page** (fetch abstract)
4. **arXiv abstract** (fetch from API)
5. **Leave sections empty** for manual fill

### File Creation

1. Load `templates/paper.md`
2. Replace template variables:
   - `{{CITATION_KEY}}`, `{{TITLE}}`, `{{AUTHORS}}`, `{{YEAR}}`, `{{VENUE}}`, `{{DOI}}`, `{{ARXIV_ID}}`
   - Standard: `{{DATE}}`
3. Set initial `reading_stage: backlog`, `reading_depth: ""` (empty until user starts reading)
4. Write to `papers/notes/<citation-key>.md`

### Post-Create Updates

1. **Ensure papers hub** exists at `papers/papers-hub.md` — create from `papers-hub.md` template if missing
2. **Ensure reading list** exists at `papers/reading-list.md` — create from `reading-list.md` template if missing
3. **Append to papers hub** under `## Backlog`:
   ```markdown
   - [[papers/notes/<citation-key>|<short-title>]] — <authors> (<year>) <venue>
   ```
4. **Append to reading list** under `## Backlog`:
   ```markdown
   - [[papers/notes/<citation-key>|<short-title>]] — <authors> (<year>)
   ```
5. **Ensure `home.md`** contains a link to papers hub: `[[papers/papers-hub|Papers]]`. Add once if missing.
6. **Project indexes**: For each project in `related_projects`:
   - Ensure project papers index exists at `projects/<project>/research/<project-slug>-papers.md` — create from `project-papers-index.md` template if missing
   - Append entry under `## Papers` if not already present
   - Ensure project hub `## Key Documentation` has a link to the project papers index

Do not re-append if an entry linking to this note already exists in any hub.

### Batch Processing

When adding multiple papers:
1. Process 1 paper first as a sample — confirm format with user
2. Then process remaining 4-7 papers per batch
3. Pause between batches for user review

## `/memo paper list`

1. Read `papers/papers-hub.md` and display the static entries by section
2. Optional filters (from user request):
   - **stage**: Filter by `reading_stage` frontmatter
   - **topic**: Filter by `topics` frontmatter
   - **project**: Filter by `related_projects` frontmatter
   - **year**: Filter by `year` frontmatter
   - **author**: Filter by `authors` frontmatter
3. For filtered queries, use Grep on `papers/notes/*.md` frontmatter fields

## `/memo paper show`

1. Accept citation key or partial title
2. If citation key: read `papers/notes/<citation-key>.md` directly
3. If partial title: search `papers/notes/*.md` for matching `title:` frontmatter
4. Display the full note content

## `/memo paper update`

### Frontmatter Updates

Accept updates to any frontmatter field. Common updates:
- `reading_stage`: backlog → screening → reading → read → synthesized
- `reading_depth`: skim | deep | critical
- `relevance_score`: 1-5
- `quality_score`: 1-5
- `topics`, `methods`, `related_projects`: append to lists

### Stage Transitions

When `reading_stage` changes:

1. **Remove** the entry from the old stage section in both `papers-hub.md` and `reading-list.md`
2. **Append** the entry under the new stage section in both files
3. If moving to `read` or `synthesized`, prompt user to fill required sections based on depth

### Reading Depth Requirements

| Depth | Required Sections |
|-------|-------------------|
| `skim` | TL;DR |
| `deep` | TL;DR, Problem & Contributions, Method, Evidence |
| `critical` | All sections (TL;DR, Problem & Contributions, Method, Evidence, Limitations, Critical Notes, Value for My Research) |

When depth is set, check if required sections are filled. If empty, remind the user which sections need content.

### Body Updates

For updating note body sections (Method, Evidence, etc.):
1. Read the existing note
2. Edit the specified section(s)
3. Preserve all other content

### Project Index Updates

When `related_projects` changes:
- For each newly added project: ensure project papers index exists, append entry
- For each removed project: remove entry from that project's papers index
