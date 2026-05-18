---
type: "Work Note"
_organized: true
related_to: []
---

# Audit README for Cloud Run API clarity

## Actions
- Audited `README.md` against the current OrdersLocker source, container entrypoint, REST controller, SignalR hub, and configuration options.
- Rewrote the README to describe the repo as a deployable ASP.NET Core API service rather than a package/library.
- Added a clear breakdown of what runs inside the Cloud Run container versus what remains external, especially Redis.
- Replaced stale host and solution references with the current `src/Mayo.MCS.RLS.OrdersLocker.Api` app and `src/Mayo.MCS.RLS.OrdersLocker.sln`.
- Documented the actual REST endpoints, SignalR hub methods/events, health endpoints, Swagger UI, and local/test workflows.
- Updated `CLAUDE.md` and `RUN_ALL_TESTS.md` so they also point to the current API host, current solution path, and the correct local (`5000`) versus container (`8080`) runtime behavior.

## Decisions
- Kept Cloud Run guidance focused on the verified container contract (`0.0.0.0:8080`, API DLL entrypoint) instead of claiming deployment manifests that are not present in the repo.
- Synced `CLAUDE.md` and `RUN_ALL_TESTS.md` in the same session once the README rewrite was complete so the repo docs now tell a consistent story.

## Discoveries
- The repo’s current browser test pages still exist under `src/Mayo.MCS.RLS.OrdersLocker.Api/wwwroot/` and are part of what the container serves.
- The authoritative SignalR conflict event in code is `VersionMismatch`, even though one static HTML page still listens for `OrderVersionConflict`.

## Future Ideas
- Consider updating the demo HTML page to match the current `VersionMismatch` event name exactly.

