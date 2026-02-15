# Tag Registry

> **Note:** Tags are defined here with `#` prefix for readability. In note frontmatter YAML, omit the `#` prefix (e.g., `tags: [decision, learning]`). Do NOT use inline `#tags` in note body text — all tags go in frontmatter only.

Standard tags for the memory notebook system.

## Status Tags
> Status tags are **deprecated** in favor of the `status:` frontmatter field. Use `status: draft|active|completed|archived|proposed|in-progress` instead.

| Tag | Description |
|-----|-------------|
| `#draft` | Work in progress, not finalized |
| `#in-progress` | Currently being worked on |
| `#completed` | Finished work |
| `#archived` | No longer active |
| `#blocked` | Waiting on external dependency |

## Content Type Tags
| Tag | Description |
|-----|-------------|
| `#decision` | Key decisions made |
| `#learning` | Things learned |
| `#research` | Research and exploration |
| `#planning` | Plans and strategies |
| `#checklist` | Task checklists |
| `#summary` | Summaries and reviews |

## Priority Tags
| Tag | Description |
|-----|-------------|
| `#critical` | Must address immediately |
| `#important` | High priority |
| `#nice-to-have` | Low priority |

## Action Tags
| Tag | Description |
|-----|-------------|
| `#todo` | Follow-up tasks |
| `#question` | Open questions |
| `#blocker` | Blocking issues |
| `#idea` | Ideas for future |
| `#review` | Needs review |

## Technical Tags
| Tag | Description |
|-----|-------------|
| `#bug` | Bug-related notes |
| `#feature` | Feature development |
| `#refactor` | Refactoring work |
| `#performance` | Performance optimization |
| `#security` | Security considerations |
| `#testing` | Testing-related |
| `#docs` | Documentation |

## Domain Tags
Use project-specific domain tags as needed:
- `#api` - API-related
- `#ui` - User interface
- `#database` - Database work
- `#infra` - Infrastructure
- `#cicd` - CI/CD pipelines

## Best Practices

1. **Use lowercase** for all tags
2. **Limit to 5-7 tags** per note
3. **Prefer existing tags** over creating new ones
4. **Use compound tags** sparingly: `#api-design`
5. **Review tags periodically** to maintain consistency

## Adding New Tags

When adding a new tag:
1. Check if an existing tag can be used instead
2. Add the tag definition to this registry
3. Use the tag consistently across all projects
