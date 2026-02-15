---
title: "Global Docs"
type: docs-index
date: "{{DATE}}"
project: global
tags:
  - index
  - docs
status: active
aliases: ["Docs"]
---

# Global Docs

Cross-project documentation: guides, runbooks, references, architecture, and conventions.

## How-To
<!-- Auto-appended by /memo note doc (doc_type=howto) -->

## Runbooks
<!-- Auto-appended by /memo note doc (doc_type=runbook) -->

## Reference
<!-- Auto-appended by /memo note doc (doc_type=ref) -->

## Architecture
<!-- Auto-appended by /memo note doc (doc_type=arch) -->

## Conventions
<!-- Auto-appended by /memo note doc (doc_type=conv) -->

## All Docs (Dynamic)
```dataview
TABLE doc_type AS "Type", status, date, related_projects AS "Projects"
FROM "docs"
WHERE type = "doc"
SORT doc_type ASC, date DESC
```

## Related
- [[home|Home]]
