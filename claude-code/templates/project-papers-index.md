---
title: "{{PROJECT}} - Papers"
type: papers-index
date: "{{DATE}}"
project: "{{PROJECT}}"
tags:
  - index
  - papers
status: active
aliases: []
---

# {{PROJECT}} Papers

Papers relevant to **{{PROJECT}}**.

## Papers
<!-- Auto-appended by /memo paper add (when project is in related_projects) -->

## Project Papers (Dynamic)
```dataview
TABLE authors AS "Authors", year AS "Year", reading_stage AS "Stage", relevance_score AS "Relevance"
FROM "papers/notes"
WHERE type = "paper" AND contains(related_projects, "{{PROJECT}}")
SORT relevance_score DESC, year DESC
```

## Related
- [[projects/{{PROJECT}}/{{PROJECT_SLUG}}|{{PROJECT}}]]
- [[papers/papers-hub|Papers]]
