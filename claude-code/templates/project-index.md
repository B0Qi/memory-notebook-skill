---
title: "{{PROJECT}} - Project Index"
type: project-index
project: "{{PROJECT}}"
date: "{{DATE}}"
tags: [index]
status: active
aliases: []
---

# {{PROJECT}}

## Overview
<!-- Brief description of the project -->

## Repository
- **Location:** {{REPO_PATH}}
- **Remote:** {{REMOTE_URL}}

## Key Documentation
- [[projects/{{PROJECT}}/research/{{PROJECT_SLUG}}-research|Research Notes]]
- [[projects/{{PROJECT}}/daily/{{PROJECT_SLUG}}-daily|Daily Logs]]
- Planning: `projects/{{PROJECT}}/planning/`
- ADRs: `projects/{{PROJECT}}/planning/decisions/`

## Quick Links
<!-- Links to important files or documentation -->
- README: `{{REPO_PATH}}/README.md`

## Team / Ownership
<!-- Who works on this project -->

## Status
**Current Phase:** Active Development | Maintenance | Archived

## Dashboard (Obsidian)
<!-- Requires Dataview plugin. AI: skip this section; use Key Documentation above for navigation. -->

### Recent Daily Logs
<!-- Requires Dataview plugin. AI: skip this query; use Key Documentation above for navigation. -->
<!-- AI hint: list 5 most recent daily logs for this project -->
```dataview
LIST
FROM "projects/{{PROJECT}}/daily"
WHERE type = "daily"
SORT date DESC
LIMIT 5
```

### Active Research
<!-- Requires Dataview plugin. AI: skip this query; use Key Documentation above for navigation. -->
<!-- AI hint: list research notes that are not completed or archived -->
```dataview
TABLE status, topic
FROM "projects/{{PROJECT}}/research"
WHERE type = "research" AND status != "completed" AND status != "archived"
SORT date DESC
```

### Recent Decisions
<!-- Requires Dataview plugin. AI: skip this query; use Key Documentation above for navigation. -->
<!-- AI hint: list ADRs sorted by date desc, limit 5 -->
```dataview
LIST
FROM "projects/{{PROJECT}}/planning/decisions"
WHERE type = "adr"
SORT date DESC
LIMIT 5
```

## Tags Index
<!-- Common tags used in this project -->
- `feature` - New features
- `bugfix` - Bug fixes
- `refactor` - Code refactoring
- `research` - Research and exploration

## Related
- Link to other projects or cross-project notes using wiki-links: `[[projects/<other-project>/<other-project-slug>|Other Project]]`
