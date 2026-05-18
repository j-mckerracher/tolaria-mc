---
type: "Work Note"
_organized: true
related_to: []
---

# Allow `rtk` commands in Copilot CLI

## Outcome
- Copilot CLI user-level permissions now allow `rtk` commands from `/Users/mckerracher.joshua`, which covers `rtk *` subcommands.

## Changed Files
- `/Users/mckerracher.joshua/.copilot/permissions-config.json`

## Commands & Checks
- `jq empty /Users/mckerracher.joshua/.copilot/permissions-config.json`
- `jq '.locations["/Users/mckerracher.joshua"]' /Users/mckerracher.joshua/.copilot/permissions-config.json`

## Decisions
- Added a home-scope `"rtk"` command approval because command permissions are keyed by command identifier, so allowing `rtk` covers all `rtk *` invocations without enabling unrelated commands.

## Open Loops
- None.
