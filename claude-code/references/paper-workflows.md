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
| Other string | Title search | `Attention Is All You Need` |

### Collection (required)

Every paper belongs to a **collection** — a topic grouping that maps 1:1 between Zotero collections and note subdirectories.

- If user specifies a collection: use it (e.g., `/memo paper add 2503.21460 --collection ai-agent`)
- If not specified: infer from paper topic or ask user
- Collection name convention: kebab-case slug (e.g., `ai-agent`, `hft`, `reinforcement-learning`)

The collection determines:
- **Zotero**: Paper is added to the matching Zotero collection (created if it doesn't exist)
- **Note path**: `papers/notes/<collection>/<citation-key>.md`
- **Wiki-links**: `[[papers/notes/<collection>/<citation-key>|Title]]`

To find or create the Zotero collection:
```
search_collections(q: "collection name")
→ if not found: create_collection(name: "Collection Name")
→ after creating item: add_to_collection(itemKey, collectionKey)
```

### Step 1: Zotero Lookup

Check if the paper already exists in Zotero. This determines the entire downstream path.

**By DOI:**
```
search_by_identifier(doi: "DOI")
```

**By arXiv ID:**
```
search_by_identifier(doi: "10.48550/arXiv.ARXIV_ID")
```
If not found, also try:
```
search_library(q: "arXiv ID or title", mode: "minimal")
```

**By title:**
```
search_library(q: "title string", mode: "minimal")
```

If found → use the Zotero item's metadata and content. Store the `key` as `zotero_key`.

### Step 2: Metadata Retrieval (if not in Zotero)

**For arXiv papers:**

```bash
curl -s "http://export.arxiv.org/api/query?id_list=ARXIV_ID"
```

Parse XML for: title, authors, year, abstract, categories (as venue).

**For DOI papers:**

```bash
curl -s "https://api.crossref.org/works/DOI"
```

Parse JSON for: title, authors, year, venue, DOI.

**For title search (no identifier):**

Use `WebSearch` to find the DOI or arXiv ID, then proceed as above. If WebSearch fails, try CrossRef title query:

```bash
curl -s "https://api.crossref.org/works?query=TITLE&rows=3"
```

Present top results to user for confirmation. If no match, ask user for manual metadata entry.

### Step 3: Import to Zotero (if not already there)

**arXiv papers — auto-import with PDF:**

```
create_item(
  itemType: "preprint",
  fields: {
    title: "...",
    abstractNote: "...",
    date: "YYYY-MM-DD",
    repository: "arXiv",
    archiveID: "ARXIV_ID",
    url: "https://arxiv.org/abs/ARXIV_ID",
    DOI: "10.48550/arXiv.ARXIV_ID"
  },
  creators: [{firstName: "...", lastName: "...", creatorType: "author"}, ...]
)
→ returns zotero_key

import_attachment_url(
  url: "https://arxiv.org/pdf/ARXIV_ID",
  parentItemKey: zotero_key,
  title: "arXiv PDF"
)
```

**DOI papers (non-arXiv) — import metadata only:**

```
create_item(
  itemType: "journalArticle",
  fields: {
    title: "...",
    abstractNote: "...",
    date: "YYYY",
    publicationTitle: "venue",
    DOI: "..."
  },
  creators: [...]
)
→ returns zotero_key
```

No PDF auto-download for non-arXiv DOI papers. The note will be abstract-based. User can add PDF to Zotero manually later, then run `/memo paper update` to fill remaining sections from full text.

### Step 4: Content Retrieval

With a Zotero item in hand, retrieve content for section filling:

**Full text (if PDF available in Zotero):**
```
get_content(itemKey: zotero_key, mode: "complete")
```

Zotero indexes PDFs automatically but may need a few seconds after import. If `get_content` returns no PDF content for a newly imported arXiv paper, fall back to arXiv abstract (already fetched in Step 2).

**Abstract only (no PDF):**

Use the abstract from Step 2 metadata retrieval, or:
```
get_item_abstract(itemKey: zotero_key)
```

### Step 5: Section Fill

Based on available content, Claude reads and fills these sections:

| Content Available | Sections Filled |
|-------------------|-----------------|
| PDF full text | All: TL;DR, Problem & Contributions, Method, Evidence, Limitations |
| Abstract only | TL;DR, Problem & Contributions (others left as placeholders) |
| No content | All sections left as template placeholders |

Sections to fill:
- **TL;DR**: 2-3 sentence summary of the paper's contribution
- **Problem & Contributions**: What problem does this address, key contributions
- **Method**: Core methodology / approach
- **Evidence**: Key results, experiments, ablations
- **Limitations**: Acknowledged or observed limitations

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

1. **DOI match**: Grep frontmatter `doi:` across `papers/notes/**/*.md`
2. **arXiv ID match**: Grep frontmatter `arxiv_id:` across `papers/notes/**/*.md`
3. **Title similarity**: Compare titles — if >80% word overlap (case-insensitive, ignoring stop words), flag as potential duplicate
4. **Filename match**: Check if `papers/notes/**/<citation-key>.md` already exists in any collection

If duplicate found: show existing note path and ask user whether to open it or create anyway.

### File Creation

1. Load `templates/paper.md`
2. Replace template variables:
   - `{{CITATION_KEY}}`, `{{TITLE}}`, `{{AUTHORS}}`, `{{YEAR}}`, `{{VENUE}}`, `{{DOI}}`, `{{ARXIV_ID}}`
   - Standard: `{{DATE}}`
3. Set Zotero fields: `zotero_key`, `zotero_uri` (`zotero://select/library/items/KEY`)
4. Fill body sections with content from Step 5
5. Ensure collection directory exists: `papers/notes/<collection>/`
6. Write to `papers/notes/<collection>/<citation-key>.md`

### Post-Create Updates

1. **Ensure papers hub** exists at `papers/papers-hub.md` — create from `papers-hub.md` template if missing
2. **Append to papers hub** under `## Papers`:
   ```markdown
   - [[papers/notes/<collection>/<citation-key>|<short-title>]] — <authors> (<year>) <venue>
   ```
3. **Ensure `home.md`** contains a link to papers hub: `[[papers/papers-hub|Papers]]`. Add once if missing.
4. **Project indexes**: For each project in `related_projects`:
   - Ensure project papers index exists at `projects/<project>/research/<project-slug>-papers.md` — create from `project-papers-index.md` template if missing
   - Append entry under `## Papers` if not already present
   - Ensure project hub `## Key Documentation` has a link to the project papers index

Do not re-append if an entry linking to this note already exists in any hub.

### Zotero Write-Back (optional)

After creating the note, attach a summary note to the Zotero item:

```
add_note(
  itemKey: zotero_key,
  content: "<h1>Memory Notebook Summary</h1><p><strong>Citation key:</strong> <citation-key></p><p><strong>TL;DR:</strong> <tldr content></p><p>Full note: papers/notes/<collection>/<citation-key>.md</p>",
  tags: ["memory-notebook"]
)
```

This creates a bidirectional link: memory-notebook → Zotero (via `zotero_key`/`zotero_uri` frontmatter) and Zotero → memory-notebook (via attached note).

## `/memo paper list`

1. Read `papers/papers-hub.md` and display the entries
2. Optional filters (from user request):
   - **topic**: Filter by `topics` frontmatter
   - **project**: Filter by `related_projects` frontmatter
   - **year**: Filter by `year` frontmatter
   - **author**: Filter by `authors` frontmatter
3. For filtered queries, use Grep on `papers/notes/*.md` frontmatter fields

## `/memo paper show`

1. Accept citation key or partial title
2. If citation key: search `papers/notes/**/<citation-key>.md` across all collections
3. If partial title: search `papers/notes/**/*.md` for matching `title:` frontmatter
4. Display the full note content

## `/memo paper update`

### Frontmatter Updates

Accept updates to any frontmatter field. Common updates:
- `relevance_score`: 1-5
- `quality_score`: 1-5
- `topics`, `methods`, `related_projects`: append to lists

### Content Refresh from Zotero

If the note has a `zotero_key` and sections are incomplete (still placeholders), re-fetch content:

```
get_content(itemKey: zotero_key, mode: "complete")
```

This is useful when:
- User added a PDF to Zotero after initial abstract-only import
- Zotero finished indexing a newly imported PDF
- User wants to regenerate sections with better content

### Body Updates

For updating note body sections (Method, Evidence, etc.):
1. Read the existing note
2. Edit the specified section(s)
3. Preserve all other content

### Project Index Updates

When `related_projects` changes:
- For each newly added project: ensure project papers index exists, append entry
- For each removed project: remove entry from that project's papers index
