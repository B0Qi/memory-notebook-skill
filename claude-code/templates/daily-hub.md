---
title: "{{PROJECT}} - Daily Logs"
type: daily-index
date: "{{DATE}}"
project: "{{PROJECT}}"
tags:
  - index
  - daily
status: active
aliases: []
---

# {{PROJECT}} Daily Logs

## Logs
<!-- Auto-appended by /memo today -->

## Logs (Dynamic)
```dataview
LIST
FROM "projects/{{PROJECT}}/daily"
WHERE type = "daily"
SORT date DESC
```

## Related
- [[projects/{{PROJECT}}/{{PROJECT_SLUG}}|{{PROJECT}}]]
