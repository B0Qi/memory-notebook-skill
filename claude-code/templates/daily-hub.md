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
<!-- Requires Dataview plugin. AI: use "## Logs" above instead. -->
<!-- AI hint: list daily logs in projects/{{PROJECT}}/daily, sorted by date desc -->
```dataview
LIST
FROM "projects/{{PROJECT}}/daily"
WHERE type = "daily"
SORT date DESC
```

## Related
- [[projects/{{PROJECT}}/{{PROJECT_SLUG}}|{{PROJECT}}]]
