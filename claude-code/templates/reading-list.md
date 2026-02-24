---
title: "Reading List"
type: reading-list
date: "{{DATE}}"
project: global
tags:
  - index
  - papers
  - reading-list
status: active
aliases: ["Reading List"]
---

# Reading List

Paper reading queue, organized by stage.

## Backlog
<!-- Auto-appended by /memo paper add -->

## Screening
<!-- Auto-appended by /memo paper update (reading_stage=screening) -->

## Reading
<!-- Auto-appended by /memo paper update (reading_stage=reading) -->

## Read
<!-- Auto-appended by /memo paper update (reading_stage=read) -->

## Synthesized
<!-- Auto-appended by /memo paper update (reading_stage=synthesized) -->

## No-PDF Queue
<!-- Papers without local PDF — need acquisition -->

## Reading List (Dynamic)
```dataview
TABLE authors AS "Authors", year AS "Year", reading_stage AS "Stage", reading_depth AS "Depth", has_pdf AS "PDF?"
FROM "papers/notes"
WHERE type = "paper" AND reading_stage != "synthesized"
SORT choice(reading_stage, "backlog", 5, "screening", 4, "reading", 3, "read", 2, 1) DESC, date DESC
```

## Related
- [[papers/papers-hub|Papers]]
- [[home|Home]]
