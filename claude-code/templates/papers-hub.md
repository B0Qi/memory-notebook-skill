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

Canonical index of all paper notes, organized by reading stage.

## Backlog
<!-- Auto-appended by /memo paper add (reading_stage=backlog) -->

## Screening
<!-- Auto-appended by /memo paper add (reading_stage=screening) -->

## Reading
<!-- Auto-appended by /memo paper update (reading_stage=reading) -->

## Read
<!-- Auto-appended by /memo paper update (reading_stage=read) -->

## Synthesized
<!-- Auto-appended by /memo paper update (reading_stage=synthesized) -->

## All Papers (Dynamic)
```dataview
TABLE authors AS "Authors", year AS "Year", venue AS "Venue", reading_stage AS "Stage", reading_depth AS "Depth", relevance_score AS "Relevance"
FROM "papers/notes"
WHERE type = "paper"
SORT year DESC, date DESC
```

## Related
- [[home|Home]]
