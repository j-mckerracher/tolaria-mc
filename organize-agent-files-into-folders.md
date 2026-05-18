---
type: "Work Note"
_organized: true
related_to: []
---

# Organized Agent Files into 6 Source-Repo Folders

## Actions
- Analyzed 63 agent `.md` files in `agent-authoritative/agents/`
- Created 6 folders: `base/`, `agent-dev/`, `agent-runner/`, `code-claude/`, `mine/`, `rtk/`
- Moved all files to their appropriate folder; no files renamed (suffixes retained)

## Decisions
- Organized by **source repository** (encoded in filename suffix: `.agent-dev.md`, `.agent-runner.md`, `.code-claude.md`, `.mine.md`)
- Files without a repo suffix → `base/` (the authoritative versions)
- Unnumbered no-suffix variants (`intake.agent.md`, `spike.agent.md`) → `base/` (user's choice; they carry no repo indicator)
- RTK-specific Claude Code subagents (`code-reviewer.md`, `debugger.md`, etc.) → dedicated `rtk/` folder
- Filenames kept as-is (user chose to retain suffixes for grep-ability)

## Discoveries
- The naming convention `XX-agentname.agent.REPO.md` cleanly encodes both pipeline stage (number), agent role, and source repo in a single filename
- `intake.agent.md` vs `01-intake.agent.md` differ substantively (git branch setup section, log path format) — they're genuinely different versions, not duplicates
- `spike.agent.md` vs `12-spike.agent.md` differ only in whitespace/table formatting — near-duplicates but kept both per user preference
