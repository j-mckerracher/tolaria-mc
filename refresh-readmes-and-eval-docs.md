---
type: "Work Note"
_organized: true
related_to: []
---

# Refresh README and eval docs

## Actions
- Updated `agent-workbench/README.md` to remove stale `ztk` guidance, stale fixture paths, and removed script references.
- Updated `agent-workbench/README.md` API, workflow, artifact, and testing sections to match the current OpenHands-based runner and server routes.
- Updated `agent-workbench/eval/README.md` to reflect predicted-tier default synthesis, JSON story companions, and the correct hard-story example path.

## Decisions
- Removed the `Planned Work` section from the main README so it only documents current behavior.
- Documented `rtk` as optional runtime tooling and did not carry forward old `ztk` setup guidance in the README.
- Kept the top-level README concise and pointed detailed evaluation usage to [[eval/README.md]] in the repo.

## Discoveries
- The current bundled synthetic fixture lives at `workflow-fixtures/synthetic_story.json`, not under `agent-context/test-fixtures/`.
- The server exposes additional current endpoints including `/runs/{job_id}/respond`, `/corpus/{change_id}`, and `/settings/opik/connect`.
- Eval synthesis now produces predicted tiers by default; empirical calibration is opt-in via `--calibrate`.

## Future Ideas
- Clean up remaining `ztk` references in bootstrap code so runtime and setup terminology fully match.
- Consider a small docs validation script for stale paths and removed commands to catch README drift earlier.
