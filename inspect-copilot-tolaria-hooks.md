---
type: "Work Note"
_organized: true
related_to: []
---

# Inspected Copilot Tolaria hooks

## Actions
- Reviewed the GitHub Copilot CLI hooks documentation for `agentStop` and `sessionEnd`.
- Inspected the local Copilot hook files in `~/.copilot/hooks/`.
- Read the Tolaria hook scripts in `~/.claude/hooks/`.
- Added a new `~/.copilot/hooks/tolaria-agent-stop.json` hook so Copilot runs Tolaria note persistence after every completed response.
- Replaced the old timestamp-only Tolaria scripts with a shared session-aware sync script plus thin shell wrappers.
- Validated `agentStop` create/update behavior and `sessionEnd` fallback creation with sample hook payloads.

## Decisions
- Concluded the current setup is only an end-of-session fallback, not a per-response guarantee.
- Identified `agentStop` as the required hook for enforcing note creation or update after each prompt.
- Kept `SessionEnd` as a fallback guard so a note still gets created if `agentStop` somehow never ran.

## Discoveries
- `tolaria-session-start.json` uses `SessionStart` to record a session start timestamp.
- `tolaria-note-check.json` uses `SessionEnd` to check for any modified markdown note in the Tolaria vault root and creates a stub if none exists.
- There is no `agentStop` hook currently configured for Tolaria note persistence.
- The new shared sync flow works best when keyed by Copilot `sessionId`, which avoids collisions between concurrent sessions.
