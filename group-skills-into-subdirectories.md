---
type: "Work Note"
_organized: true
related_to: []
---

# Grouped skill directories by workflow prefix

## Actions
- Reorganized 30+ skill directories in skills-main into 10 group subdirectories based on naming prefix
- Groups created: run/, write/, capture/, opik/, rtk/, rls/, pr/, storybook/, open-viking/, gilbreth/
- Fixed edge cases where the group dir name matched a skill dir name (opik, storybook) by creating subdirectories

## Decisions
- Used naming prefix as the grouping heuristic (user confirmed this was the intent)
- Skills without a matching prefix group remain at the top level
- Full skill directory names preserved inside group dirs (e.g., run/run-cross-cluster-comparison/)

## Discoveries
- macOS `mv` returns "Invalid argument" when trying to move a dir into a same-named target dir
- `mkdir -p` silently succeeds when dir already exists, so pre-existing skill dirs with group names required special handling
