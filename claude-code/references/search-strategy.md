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

## 3. qmd-Primary Pattern

Check availability first: `command -v qmd`

```bash
qmd search "[query]" -c memory-notebook --md -n 10
qmd query "[query]" -c memory-notebook --md -n 10
```

Prefer `qmd search` for exact, fast lookup; use `qmd query` for deeper recall/reranking.

## 4. DAG-Primary Pattern

Use Task tool with `notebook-searcher` agent. In the prompt, describe search context naturally:
- "hub-first relationship exploration in project X"
- "timeline-focused scan for last week in project Y"

Ask the agent to follow wiki-links for related context.

## 5. Hybrid Patterns

- **qmd → DAG**: Use qmd to get strong candidate notes, then ask `notebook-searcher` to expand from those notes via hubs / `## Related` / backlinks.
- **DAG → qmd**: Use hub-first traversal to build structure, then use qmd to fill exact facts or broaden cross-project coverage.

## 6. Quality Gate (auto-escalation)

- If first pass is sparse (especially < 3 useful matches for broad queries), misses timeline anchors, or lacks context synthesis → run a second pass with a different strategy (usually hybrid).
- If qmd is unavailable → use `notebook-searcher` directly and widen via hub → links → grep fallback.
