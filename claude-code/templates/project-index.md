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

### Recent Daily Logs
```dataview
LIST
FROM "projects/{{PROJECT}}/daily"
WHERE type = "daily"
SORT date DESC
LIMIT 5
```

### Active Research
```dataview
TABLE status, topic
FROM "projects/{{PROJECT}}/research"
WHERE type = "research" AND status != "completed" AND status != "archived"
SORT date DESC
```

### Recent Decisions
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
