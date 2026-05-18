---
type: "Work Note"
_organized: true
related_to: []
---

# Add CLI log level option

## Actions
- Added a shared `core/cli_logging.py` helper to normalize and validate CLI log levels.
- Added `--log-level` support to `run.py` and wired it into workflow logging bootstrap.
- Added `--log-level` support to `server/main.py` and made server logging configuration dynamic.
- Added targeted tests for log-level parsing, normalization, and server/workflow CLI wiring.
- Updated `README.md` examples and flag documentation to mention `--log-level`.

## Decisions
- Used canonical lowercase CLI values (`debug`, `info`, `warning`, `error`, `critical`) with alias support for `warn` and `fatal`.
- Kept `run.py` default at `warning` to preserve its previous practical logging behavior.
- Kept server startup default at `debug` to preserve the existing server root logger verbosity unless overridden.

## Discoveries
- `run.py` already emitted logs but never explicitly configured logging, so the new flag required adding a bootstrap helper.
- `server/main.py` configured logging at import time, which had to move behind a helper so parsed CLI args could take effect.

## Errors & Fixes
- Patch-based creation of a new test file timed out twice, so the file was created via a terminal write and then corrected with an in-workspace edit.
- A small type-analysis warning in `server/main.py` was resolved by casting the deep-copied logging config before mutating nested keys.

## Future Ideas
- Propagate server-selected log levels into subprocess workflow runs launched from the UI if per-run verbosity control becomes important.
- Consider exposing log level selection in the browser run submission form for parity with CLI usage.

