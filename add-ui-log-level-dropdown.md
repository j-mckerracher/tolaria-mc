---
type: "Work Note"
_organized: true
related_to: []
---

# Add UI log level dropdown for runs

## Actions
- Added a `Log level` dropdown to the regular Runs form in `agent-workbench/gui/index.html`.
- Threaded `log_level` through `server/routes/runs.py`, `server/jobs.py`, `server/db.py`, and `server/runner_proc.py` so UI-submitted jobs launch `run.py` with `--log-level`.
- Updated the Runs history metadata so queued and running jobs visibly show their persisted log level.
- Added focused tests for API validation, SQLite schema migration, persisted job detail, subprocess command construction, and DB round-trip command propagation.

## Decisions
- Scoped the change to the regular Runs UI only, since that was the requested surface.
- Reused the shared CLI log-level normalizer in the API layer so direct `/runs` requests and the UI behave consistently.
- Stored `log_level` in SQLite because queued jobs are reloaded from the DB before the worker spawns `run.py`.
- Surfaced the persisted log level in the Runs history to make the selected value observable after submission.

## Discoveries
- `run.py` already supported `--log-level`, but server-launched jobs were not passing it through until the server job pipeline was updated.
- Existing legacy DB migration coverage for `run_kind` provided a good pattern for adding `log_level` migration coverage too.
- The strongest proof of end-to-end behavior was asserting the exact spawned `run.py` command from a DB-backed queued job.

## Errors & Fixes
- FastAPI surfaced `argparse.ArgumentTypeError` directly from the shared normalizer instead of returning a 422 response. Fixed by translating that exception to `ValueError` inside the Pydantic validator.

## Future Ideas
- Add the same log-level selector to the Evaluate form if evaluation runs should expose the same verbosity control.
- Consider showing the selected log level in the active run header or detail panel in addition to the history cards.
