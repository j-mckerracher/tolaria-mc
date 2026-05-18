---
type: "Work Note"
_organized: true
related_to: []
---

# Reviewed PR 464399 Nx package upgrades

## Actions
- Reviewed Azure DevOps PR 464399 against the checked-out source/target commits for `mcs-products-mono-ui`.
- Created an isolated checkout, installed the PR lockfile, and validated workspace behavior with `npx nx show projects`.
- Checked observable entrypoints and config with `npm run start -- --verbose` and `npx tsc -b libs/pearls/auto-accession/common/tsconfig.json --pretty false`.

## Decisions
- Used an isolated checkout plus `npm ci` before trusting Nx failures, to avoid false negatives from stale local dependencies.
- Focused findings on observable regressions: broken repo entrypoints, orphaned TypeScript config, and stale docs/scripts after project removal.

## Discoveries
- Outcome: recommend **changes requested** on PR 464399.
- Changed files inspected: `package.json`, `tsconfig.base.json`, `libs/pearls/auto-accession/common/tsconfig.json`, `README.md`, `AGENTS.md`, `.azure-devops/azure-pipelines.yml`, deleted `apps/pearls/rls-accession-portal-ui*`, and deleted `libs/pearls/auto-accession/*` project files.
- Commands/tests run: `npm ci --no-audit --no-fund`, `npx nx show projects`, `npm run start -- --verbose`, `npx nx affected -t lint --base=6ea9e094611c9d950c0aac66b23cbf149ad03d20 --head=99f58754b1fd57d99c0c03deb6963afc990c9ca9 --skip-nx-cache`, `npx tsc -b libs/pearls/auto-accession/common/tsconfig.json --pretty false`.
- `npm run start` fails because `package.json` still points at deleted project `rls-accession-portal-ui`.
- `auto-accession-common` remains registered, but its `tsconfig.json` references deleted `tsconfig.spec.json` and `cypress/tsconfig.json`, and root path aliases still point at deleted entry files.

## Future Ideas
- Open loops: confirm whether deleting `rls-accession-portal-ui` and the auto-accession libraries is intentional in this PR.
- If intentional, remove or replace stale scripts/docs/config in the same PR; if not, restore the deleted projects before merge.
