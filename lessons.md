---
_organized: true
change_ids: ["4727830", "4908156"]
type: "Work Note"
---

# Lessons Learned: Change 4727830 ("Print Paperwork label if zero specimens")

### Translate AC nouns into concrete code entities before planning

- **Target Agent(s)**: 00-reference-librarian, 02-task-generator, 04-software-engineer
- **Mistake Pattern**: AC language ("paperwork label") was treated as a generic behavior ("print labels"), which led to editing the wrong method.
- **Prevention Rule**: For every AC, extract key domain nouns/verbs and map each to exact code entities (enum/type/service/public API/method) before proposing tasks.
- **Trigger/Check**: Apply whenever an AC names a specific artifact (e.g., paperwork label, invoice, manifest). Planning cannot proceed until a mapping table exists (AC term → code symbol).
- **Example**: "paperwork label" should have been mapped to `LabelTypes.AdditionalPaperwork` + `LabelRulesService.getLabelsForTest(...)` + `labelPrintService.printLabels(...)`, not only `autoPrintLabelsForReceiptedTest`.

### Require pipeline tracing end-to-end for feature behavior changes

- **Target Agent(s)**: 00-reference-librarian, 04-software-engineer
- **Mistake Pattern**: Only a local guard condition was changed without validating the full path that actually generates and prints the required label type.
- **Prevention Rule**: Before implementation, trace the full behavior pipeline: entrypoint → selection scope → label generation API → label type selection → print invocation. Confirm each stage matches AC intent.
- **Trigger/Check**: Apply when changing printing/notifications/workflow side effects. A "pipeline trace note" is mandatory and must include all called public APIs and data filters.
- **Example**: The correct path required iterating all tests, filtering by specimen count, generating `AdditionalPaperwork` labels, then batch printing.

### Default to “new pathway vs guard tweak” decision gate

- **Target Agent(s)**: 02-task-generator, 03-task-assigner, 01-orchestrator
- **Mistake Pattern**: Tasking prematurely assumed a one-line guard tweak could satisfy AC without testing whether existing pathway semantics matched the requested outcome.
- **Prevention Rule**: Add a mandatory decision gate in task generation: "Does existing method semantics exactly match requested behavior?" If no/unclear, create a task for a new pathway (new method/helper/dependency wiring) instead of only modifying guards.
- **Trigger/Check**: Apply whenever proposed implementation is "modify existing condition" and AC introduces a new output type, broader scope, or different trigger surface.
- **Example**: Plan should have proposed `autoPrintPaperworkLabel()`, `getTestSpecimenCounts()`, `LabelRulesService` injection, and dual save-path wiring.

### Enforce save-path coverage for side effects

- **Target Agent(s)**: 04-software-engineer, 05-qa, 09-qa-evaluator
- **Mistake Pattern**: Behavior was considered complete after touching one save flow while AC intent applied to all user save actions.
- **Prevention Rule**: For side effects tied to "save", explicitly enumerate and verify every save entry path (e.g., saveOrder, saveAndClear) and invoke shared logic from each.
- **Trigger/Check**: Apply when AC says "on save" / "when saved". Checklist must contain "all save entrypoints audited" with code references.
- **Example**: Correct implementation required invoking the new paperwork printing method from both `saveOrder` and `saveAndClear`.

### AC-intent rubric must overrule implementation-local DoD

- **Target Agent(s)**: 06-task-plan-evaluator, 08-implementation-evaluator, 09-qa-evaluator
- **Mistake Pattern**: Evaluators approved work that matched the generated DoD, even though DoD was too narrow and did not satisfy AC intent.
- **Prevention Rule**: Evaluators must score against an AC-intent rubric first, then against DoD. If DoD misses required semantics/scope/output type, evaluator must fail and request DoD correction.
- **Trigger/Check**: Apply when DoD language mirrors planned code changes too closely (self-referential validation). Require explicit AC→evidence mapping per criterion.
- **Example**: "Guard now allows zeroSpecimens" was insufficient evidence for AC requiring paperwork-label generation and printing behavior.

### “Too small for AC” complexity sanity check

- **Target Agent(s)**: 01-orchestrator, 07-assignment-evaluator, 08-implementation-evaluator
- **Mistake Pattern**: A +41-line change was accepted for behavior that actually required new orchestration logic, dependency injection, and broad test coverage.
- **Prevention Rule**: Run a complexity sanity check: if AC implies new artifact type + cross-method workflow + edge-case handling, reject "single-guard-change" solutions unless disproven by explicit pipeline evidence.
- **Trigger/Check**: Apply when implementation is low-diff/high-claim. Require justification for why no new method/dependency/tests are needed.
- **Example**: Final correct fix was +368 lines across 2 files with 8+ tests, indicating the original "simple patch" should have been escalated as suspicious.

### Test strategy must include mixed and batch edge cases for workflow features

- **Target Agent(s)**: 04-software-engineer, 05-qa
- **Mistake Pattern**: Tests validated only a narrow positive/negative branch around one method rather than real workflow scenarios across multiple tests in an order.
- **Prevention Rule**: For workflow features, require scenario matrix tests: all-match, none-match, mixed-match, multi-item batch, and no-regression existing-path behavior.
- **Trigger/Check**: Apply when AC concerns iteration over collection items or conditional side effects. Minimum matrix must be documented before coding.
- **Example**: Correct implementation included comprehensive cases for zero/non-zero specimen combinations and batched label printing outcomes.

---

# Lessons Learned: Change 4908156 ("Triage Worklist - Reasons Column")

### Never skip UI QA when overlay components are modified or used in constrained containers

- **Target Agent(s)**: 01-orchestrator, 05-qa, 09-qa-evaluator
- **Mistake Pattern**: UI QA was skipped via subjective judgment ("template bindings and PrimeNG config, no visual layout/CSS changes") despite `.component.html` and `.component.ts` files matching `UI_FILE_PATTERNS`. A PrimeNG overlay configuration change (`appendTo`) directly affects visual rendering and positioning — the dropdown rendered clipped inside the table's scroll container.
- **Prevention Rule**: UI QA detection MUST be purely mechanical — no subjective override allowed. If ANY file in `files_modified` matches `UI_FILE_PATTERNS` or `UI_DIRECTORY_PATTERNS`, set `ui_changes_detected=true` and invoke UI QA. Additionally, scan all impl_reports for overlay component keywords (`appendTo`, `overlay`, `dropdown`, `dialog`, `popover`, `modal`, `tooltip`, `z-index`, `position:absolute`, `position:fixed`). If any keyword is found in the context of a component used inside a constrained container (table, scroll area, overflow panel), set `ui_changes_detected=true` regardless of file pattern match.
- **Trigger/Check**: Apply whenever implementation modifies or introduces usage of overlay components (dropdowns, dialogs, popovers, modals, tooltips) inside constrained containers (tables, scrollable areas, panels with `overflow`). Never skip based on subjective assessment like "just template bindings" or "only PrimeNG config".
- **Example**: `ds-multiselect` was used inside a `p-table` header filter row. The missing `appendTo="body"` caused PrimeNG to render the overlay panel inside the table's scroll container, clipping it. Playwright verification confirmed the fix: overlay became a direct child of `<body>` with full visibility.

### Audit sibling shared wrapper components for standard prop consistency

- **Target Agent(s)**: 04-software-engineer, 08-implementation-evaluator
- **Mistake Pattern**: When adding new pass-through inputs to the shared `ds-multiselect` component, the engineer did not audit the sibling `ds-select` wrapper to check what standard PrimeNG props were already configured. `ds-select` had `appendTo="body"` but `ds-multiselect` did not — a pre-existing inconsistency that caused a critical rendering bug when multiselect was first used inside a table.
- **Prevention Rule**: When any UoW modifies, extends, or consumes a shared design-system wrapper component (any file under `libs/shared/ui/design-system/src/lib/components/`), the engineer MUST: (1) Identify all sibling wrapper components in the same parent directory or that wrap the same underlying library component, (2) For each sibling, compare standard overlay/rendering props: `appendTo`, `styleClass`, `panelStyleClass`, `baseZIndex`, `autoZIndex`, `overlayVisible`, `scrollHeight`, (3) Report inconsistencies in a `sibling_audit` section of `impl_report` and either fix in-scope or flag for follow-up. The implementation evaluator MUST verify this section exists when design-system files are modified.
- **Trigger/Check**: Apply whenever `files_modified` includes any path under `libs/shared/ui/design-system/`. The `impl_report` must contain a `sibling_audit` section. If absent, evaluator must fail the evaluation.
- **Example**: A 30-second audit of `ds-select` would have revealed `appendTo="body"` was standard practice, and the same prop should have been added to `ds-multiselect`. The fix was a single line addition.

### Document backend endpoint availability when wiring new API services

- **Target Agent(s)**: 04-software-engineer, 05-qa, 09-qa-evaluator
- **Mistake Pattern**: `TriageWorklistService` was wired to `/v1/triage-worklist` but the backend endpoint was not yet deployed. The pipeline trace during planning correctly marked the endpoint as "MISSING", but this information was not carried forward into the implementation report. The user discovered the gap via console errors (`TriageWorklistService error Unknown error occurred`) during post-QA review.
- **Prevention Rule**: When creating or wiring a new API service, verify the backend endpoint exists by checking the `EndpointUrl` enum. If the endpoint does NOT exist or is unverified, add an `external_dependencies` section to `impl_report` documenting: endpoint URL, deployment status (`exists`/`missing`/`unverified`), error handling verified (boolean), and graceful degradation behavior. QA must verify either endpoint existence or documented gap with error handling evidence. QA evaluator must score down reports that acknowledge "no backend verification" as a known limitation without flagging missing documentation.
- **Trigger/Check**: Apply when creating a new service that calls an API endpoint. If the pipeline trace marked an endpoint as MISSING, carry that information forward into `impl_report.external_dependencies`. QA must check `EndpointUrl` enum or verify `external_dependencies` section exists.
- **Example**: The correct approach was to document in `impl_report`: `endpoint_url: '/v1/triage-worklist'`, `deployment_status: 'missing'`, `error_handling_verified: true`, `graceful_degradation: 'Shows "Something went wrong, try again." message'`. This would have set expectations for the reviewer and prevented the surprise console error.

### Workflow agents must mandate Cypress component tests for all Angular component work

- **Target Agent(s)**: 04-software-engineer, 08-implementation-evaluator, 05-qa, 02-task-generator
- **Mistake Pattern**: Zero Cypress component tests were written during Change 4908156. The workflow agent specs (software-engineer, implementation-evaluator, QA) had no instructions about writing or running Cypress component tests. The implementation evaluator's programmatic gates referenced `dotnet build`/`dotnet test` (wrong stack entirely). TDD is the project's primary development methodology but the workflow had no enforcement mechanism.
- **Prevention Rule**: (1) Software Engineer agent must write Cypress component tests and test harnesses for every modified Angular component. (2) Implementation Evaluator must gate on `nx component-test --browser=chrome` passing and `.cy.ts`/`*.test-harness.ts` files existing. (3) QA must run `nx component-test` and treat results as primary evidence. (4) Task Generator must include Cypress tests and test harnesses in component task DoDs.
- **Trigger/Check**: Apply whenever the UoW modifies or creates Angular components. No `.cy.ts` file adjacent to a modified component = implementation incomplete. No `*.test-harness.ts` = implementation incomplete.
- **Example**: For the `triage-worklist-table` component, the correct artifacts were: `triage-worklist-table.cy.ts` (Cypress spec with `cy.mount()` covering filter/multiselect ACs), `triage-worklist-table.component.test-harness.ts` (encapsulating all `data-test-id` selectors), exported via `testing.ts`. Without these the work cannot be considered done.

### Assignment ordering must isolate shared route registration ownership

- **Target Agent(s)**: 03-task-assigner
- **Workflow Stage**: assignment
- **Mistake Pattern**: Endpoint handler UOWs were scheduled without explicit ownership for shared route registration edits, creating concurrent-write risk and merge contention.
- **Prevention Rule**: In assignment stage, create a single owner UOW dedicated to shared route registration file edits before endpoint-specific handler UOWs (startup/readiness/liveness). Handler UOWs must avoid direct concurrent writes to the shared registration file whenever possible.
- **Trigger/Check**: Apply whenever multiple endpoint UOWs touch common router/registration modules. Assignment is incomplete unless one UOW is marked as exclusive owner for shared registration changes and downstream UOWs reference that ownership boundary.
- **Example**: Sequence as (1) shared route registration owner UOW, then (2) startup handler UOW, (3) readiness handler UOW, (4) liveness handler UOW with registration-file edits centralized in step 1.
