---
title: "Papers"
type: papers-index
date: "{{DATE}}"
project: global
tags:
  - index
  - papers
status: active
aliases: ["Papers"]
---

# Papers

Canonical index of all paper notes.

## Papers
<!-- Auto-appended by /memo paper add -->

## All Papers (Dynamic)
```dataview
TABLE authors AS "Authors", year AS "Year", venue AS "Venue", relevance_score AS "Relevance"
FROM "papers/notes"
WHERE type = "paper"
SORT year DESC, date DESC
```

## Related
- [[home|Home]]
