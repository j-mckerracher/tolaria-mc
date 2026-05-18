---
type: "Work Note"
_organized: true
related_to: []
---

# Update main-skills-mayo sync wiring

## Outcome
- Updated the authoritative local sync/watch tooling so repo `.github/skills` targets now resolve from `main-skills-mayo`.
- Reloaded the local watcher LaunchAgent with the corrected script path; repo sync itself remains a dry-run until you choose to execute it.

## Changed Files
- `../Library/Mobile Documents/com~apple~CloudDocs/agent-authoritative/sync-agents.sh`
- `../Library/Mobile Documents/com~apple~CloudDocs/agent-authoritative/sync-agents.conf`
- `../Library/Mobile Documents/com~apple~CloudDocs/agent-authoritative/main-scripts/watch-agent-directories.sh`
- `../Library/Mobile Documents/com~apple~CloudDocs/agent-authoritative/main-scripts/skill-versions.py`
- `../Library/Mobile Documents/com~apple~CloudDocs/agent-authoritative/main-scripts/skill-versioning-system.md`
- `../Library/Mobile Documents/com~apple~CloudDocs/agent-authoritative/README.md`
- `../Library/LaunchAgents/com.josh.agent-guard.plist`

## Commands & Tests
- `bash -n` on `sync-agents.sh` and `watch-agent-directories.sh`
- `python3 -m py_compile` on `main-scripts/skill-versions.py`
- `plutil -lint ~/Library/LaunchAgents/com.josh.agent-guard.plist`
- `./sync-agents.sh --dry-run`
- `launchctl bootout/bootstrap/kickstart/print` for `com.josh.agent-guard`

## Decisions & Rationale
- Made the sync config explicit with a per-target `source_key` so skills can point at `main-skills-mayo` without hidden inference.
- Kept skill sync subset-based: only skill directories already installed in each repo are refreshed, which avoids pushing the full Mayo catalog into every repo.
- Added canonical remaps for renamed installed skills (`open-viking-cli` -> `open-viking`, `storybook-link` -> `storybook`) so future sync runs can converge repo names onto the Mayo set.

## Open Loops
- Running `sync-agents.sh` without `--dry-run` will apply the pending agent/skill updates across the configured repos.
