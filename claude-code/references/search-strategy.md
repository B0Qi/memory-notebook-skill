# Search Strategy

Use adaptive strategy selection; do not hard-code `qmd available -> qmd only`.

## 1. Query Profile

Build a quick profile from the user request:

| Dimension | Values |
|-----------|--------|
| `intent` | precision · relationship · context-history · navigational-time · cross-project |
| `scope` | single-project · multi-project · global |
| `recall_need` | low · medium · high |
| `synthesis_need` | low · medium · high |
| `time_dependency` | none · implicit · explicit |

## 2. Strategy Selection

| Strategy | When to use |
|----------|-------------|
| **qmd-primary** | Precision lookup, global topic scan, or low-synthesis queries |
| **DAG-primary** | Relationship discovery, timeline/history, or context assembly |
| **Hybrid** | Mixed/ambiguous intent, or when first-pass confidence is low |

## 3. CJK Query Preprocessing

**Known limitation**: `qmd search` (BM25) cannot tokenize CJK characters. Chinese/Japanese/Korean tokens score 0 for all documents and inflate the BM25 threshold, causing zero results even when valid English keywords are present.

Before calling `qmd search`, check if the query contains CJK characters (Unicode ranges `\u4e00-\u9fff`, `\u3040-\u309f`, `\u30a0-\u30ff`, `\uac00-\ud7af`).

**If CJK detected → auto-translate to English keywords before searching:**

1. Mentally translate the full query (CJK + any existing English words) into a set of English search keywords. Expand to synonyms where useful.
   - Example: `"pypi 分发"` → `"pypi distribute publish distribution package"`
   - Example: `"分发"` → `"distribute publish distribution"`
   - Example: `"依赖管理 poetry"` → `"dependency management poetry dependencies"`
2. Use the translated English keywords for `qmd search`.
3. **Additionally** run `grep -ri` with the original CJK terms on the memory repo to catch notes written in Chinese/CJK that qmd cannot index.
4. Merge and deduplicate results from both sources.

**If pure ASCII** → use `qmd search` normally, no translation needed.

## 4. qmd-Primary Pattern

Check availability first: `command -v qmd`

```bash
qmd search "[query]" -c memory-notebook --md -n 10
qmd query "[query]" -c memory-notebook --md -n 10
```

Prefer `qmd search` for exact, fast lookup; use `qmd query` for deeper recall/reranking.

When the query contains CJK characters, apply **Section 3** — auto-translate to English keywords before calling qmd, and run a parallel grep for the original CJK terms.

## 5. DAG-Primary Pattern

Use Task tool with `notebook-searcher` agent. In the prompt, describe search context naturally:
- "hub-first relationship exploration in project X"
- "timeline-focused scan for last week in project Y"

Ask the agent to follow wiki-links for related context.

## 6. Hybrid Patterns

- **qmd → DAG**: Use qmd to get strong candidate notes, then ask `notebook-searcher` to expand from those notes via hubs / `## Related` / backlinks.
- **DAG → qmd**: Use hub-first traversal to build structure, then use qmd to fill exact facts or broaden cross-project coverage.

## 7. Quality Gate (auto-escalation)

- If first pass is sparse (especially < 3 useful matches for broad queries), misses timeline anchors, or lacks context synthesis → run a second pass with a different strategy (usually hybrid).
- If qmd is unavailable → use `notebook-searcher` directly and widen via hub → links → grep fallback.
