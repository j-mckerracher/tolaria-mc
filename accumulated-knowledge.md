---
_organized: true
change_ids: ["4908156"]
belongs_to: ["[[Final Summary — Change ID 4908156]]"]
type: "Work Note"
---

# Accumulated Knowledge

## PEARLS (RLS) Architecture Findings

_Discovered: 2025-01-27_

### Label Printing Infrastructure

- **Location**: `libs/pearls/specimen-accessioning/ui/orders-ui/` and `libs/shared/data-access/`
- **Architecture**:
  - **UI**: `print-options.component.ts` (Manual triggers)
  - **Rules**: `label-rules.service.ts` (Determines label types per test)
  - **Orchestration**: `label-print.service.ts` (Fetches PDFs, delegates to print service)
  - **Execution**: `print.service.ts` (PrintGremlin or `window.print`)
- **Key Logic**: `LabelRulesService.hasZeroSpecimens(test)` determines if a test has zero specimens. If so, `createNonSpecimenLabels` is called, which adds an `AdditionalPaperwork` label.

### Order Saving & Auto-Print

- **Location**: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/save.middleware.ts`
- **Flow**: `saveOrder` -> `completeSaveActions` -> `autoPrintLabelsForReceiptedTest`.
- **Trigger**: Auto-print only fires if the test data changed (`equalsOmitOn`) and the test is receipted (`receiptedOnUtc` is set).

### Domain Models

- **TestModel**: `libs/shared/data-access/orders-data-access/src/lib/models/testModel.ts`. Contains `specimens`, `numOfSpecimens`, `zeroSpecimens`, `isReceipted`.
- **SpecimenModel**: `specimenModel.ts`. Contains `specimenId`, `labelIds`, `triageReasons`.

## Triage Worklist Feature Architecture

_Discovered: 2025-07-17 (Change 4908156 exploration)_

### Component Hierarchy & File Locations

- **Feature component (STUB)**: `libs/pearls/specimen-accessioning/features/triage-worklist-feat/src/lib/components/triage-worklist-feat/triage-worklist-feat.component.ts`
  - Currently a stub (`x=1` hack to enable build). No service injection, no data wiring.
  - Template just renders `<specac-triage-worklist-table>` wrapping `<specac-triage-header>`.
- **Table UI component**: `libs/pearls/specimen-accessioning/ui/triage-worklist-ui/src/lib/components/triage-worklist-table/triage-worklist-table.component.ts`
  - Wraps `ds-primemcs-table` (PrimeMCSTableComponent from `@rls/shared/ui/design-system`).
  - Inputs: `loading`, `totalRecords`, `first`, `rows`, `results` (SpecimenModel[]).
  - Outputs: `exportPDF`, `exportCSV`.
  - Uses `TRIAGE_WORKLIST_TABLE_HEADERS` and `TRIAGE_RESULT_PAGE_SIZE` from `@rls/specimen-accessioning/common`.
- **Header component (STUB)**: `libs/pearls/specimen-accessioning/ui/triage-worklist-ui/src/lib/components/triage-header/triage-header.component.ts`
  - Just renders "Triage Worklist" label.

### Table Configuration (8 columns)

Defined in `libs/pearls/specimen-accessioning/common/src/lib/constants/constants.ts` as `TRIAGE_WORKLIST_TABLE_HEADERS`:

| #   | sortKey             | displayName      | sortable | filter | filterType  |
| --- | ------------------- | ---------------- | -------- | ------ | ----------- |
| 1   | patientLast         | Patient Last     | ✅       | ✅     | text        |
| 2   | patientFirst        | Patient First    | ✅       | ✅     | text        |
| 3   | patientMiddle       | Patient Middle   | ✅       | ✅     | text        |
| 4   | triagedDate         | Triaged Date     | ✅       | ❌     | —           |
| 5   | ClientAccountNumber | Client Account # | ❌       | ❌     | —           |
| 6   | pearlsOrderNumber   | PEaRLS Order #   | ❌       | ❌     | —           |
| 7   | testId              | Test ID          | ❌       | ✅     | text        |
| 8   | triageReasons       | Reasons          | ❌       | ✅     | multiselect |

The Reasons column uses `filterOptions: Object.keys(TRIAGE_MAPPINGS)` (71 triage reason display names).

### TRIAGE_MAPPINGS (Triage Reason Types)

- **Location**: `libs/shared/data-access/orders-data-access/src/lib/types/triageReasonTypes.ts`
- **Type**: `const` object with 71 entries mapping display names → API codes (e.g., `'DEFECT LABELS FELL OFF IN TRANSIT': 'LABELS_FELL_OFF'`)
- **Export types**: `TriageMappingKey = keyof typeof TRIAGE_MAPPINGS`, `TriageMappingValue = (typeof TRIAGE_MAPPINGS)[TriageMappingKey]`
- **Used on**: `SpecimenDisplayModel.triageReasons?: (keyof typeof TRIAGE_MAPPINGS)[]` in `specimenModel.ts`

### PrimeMCSTableComponent (Design System)

- **Location**: `libs/shared/ui/design-system/src/lib/components/primemcs-table/primemcs-table.component.ts` (+ `.html`)
- **Wraps**: PrimeNG `p-table` with `[lazy]="lazy()"` (defaults to `true` = server-side pagination)
- **HeaderColumn interface**: `{ sortKey, displayName, sortable?, filter?, visible?, filterPlaceholder?, filterType?: 'dropdown'|'text'|'multiselect', displayFn?, dataCellDataTestIdSuffix?, width?, filterOptions?: string[] }`
- **Filter rendering**: Automatically renders `ds-multiselect` for `filterType: 'multiselect'`, `ds-input` for text
- **Filter state**: `filterValues = signal<Record<string, string|null>>({})`, `filterControls: Record<string, FormControl>`
- **Events**: `lazyLoadFn` output (TableLazyLoadEvent), `searchResultPage` output (TablePageEvent), `sort` model
- **Body rendering**: Uses `@ContentChild('body')` template; if no custom body template provided, default body renders cells via `ngTemplateOutlet` with `searchResult` and `headers`

### Data Service & API (NOT YET IMPLEMENTED)

- **No triage worklist service** exists. No triage-specific `EndpointUrl` in `libs/shared/core/src/lib/constants.ts`.
- **Reference pattern**: `OrdersSearchService` at `libs/shared/data-access/orders-data-access/src/lib/services/orders-search.service.ts`
  - Uses Angular `rxResource` + computed signals for reactive server-side pagination
  - Composes params via `buildQueryParameters()` from `@rls/core` (handles arrays, orderBy encoding)
  - `PagedResult<T>` interface: `{ count, currentPage, pageSize, pages, data: T[] }` at `libs/shared/core/src/lib/models/paged-result.model.ts`
  - Signals: `_pageNumber`, `_pageSize`, `_sort`, `_searchInitialized`, `orderSearchParams`
  - Computed: `orderSearchParamsComputed` merges all params; `orderSearchParamsComputedLazy` for rxResource
  - HTTP: `this.http.get<PagedResult<T>>(url)` with `buildQueryParameters(baseUrl, params)`

### State Management

- **No NgRx** in triage worklist libs (confirmed by grep)
- **No service injection** in feature component (it's a stub)
- **Expected pattern**: Signal-based service with `rxResource`, following `OrdersSearchService`

### Critical Gaps for Change 4908156

1. No triage worklist data service exists (needs creation)
2. No API endpoint URL defined in `EndpointUrl` enum
3. Filter values from `ds-primemcs-table` not wired to any API call
4. No custom `#body` template for rendering array values (triageReasons is an array)
5. Feature component is a stub with no data flow

## ds-multiselect Component API (Design System)

_Discovered: 2025-07-18 (Change 4908156 UOW-003 exploration)_

### Component Location & Class

- **File**: `libs/shared/ui/design-system/src/lib/components/multiselect/multi-select.component.ts`
- **Template**: `libs/shared/ui/design-system/src/lib/components/multiselect/multi-select.component.html`
- **Selector**: `ds-multiselect`

### Full Input API

| Input                   | Type               | Default      | Maps to PrimeNG                                          |
| ----------------------- | ------------------ | ------------ | -------------------------------------------------------- |
| `readOnly`              | `boolean`          | `false`      | `[attr.readonly]`                                        |
| `filter`                | `boolean`          | `false`      | `[filter]` — enables type-ahead search in dropdown       |
| `name`                  | `string`           | `''`         | —                                                        |
| `showToggleAll`         | `boolean`          | `false`      | `[showToggleAll]` — "select all" checkbox                |
| `options`               | `array`            | `[{}]`       | `[options]`                                              |
| `columnSpan`            | `number`           | `2`          | —                                                        |
| `inputFormControl`      | `FormControl`      | **required** | `[formControl]`                                          |
| `size`                  | `'large'\|'small'` | `'large'`    | `[size]`                                                 |
| `label`                 | `string`           | `''`         | wrapper label                                            |
| `tooltipMessage`        | `string`           | `''`         | wrapper tooltip                                          |
| `helperText`            | `string`           | `''`         | wrapper helper                                           |
| `placeholder`           | `string`           | `''`         | `[placeholder]`                                          |
| `fieldToSortBy`         | `string`           | `''`         | `[filterBy]` — field used for type-ahead filter matching |
| `determineSearchStatus` | `string`           | `''`         | `[showHeader]`                                           |
| `tabIndex`              | `string`           | `''`         | `[tabindex]`                                             |
| `noFilterMatchMessage`  | `string`           | `''`         | `[emptyFilterMessage]`                                   |
| `filterPlaceHolder`     | `string`           | `''`         | `[filterPlaceHolder]`                                    |

### NOT Exposed (PrimeNG Defaults Apply)

- **`maxSelectedLabels`**: Not an input. PrimeNG default = 3 (after 3 selections, switches to summary text).
- **`selectedItemsLabel`**: Not an input. PrimeNG default = `"{0} items selected"`.
- **`display`**: HARDCODED as `"comma"` in template. Cannot be changed from outside.

### Template Projections (ContentChild)

- `item`, `dropdownicon`, `selecteditem`, `header`, `footer`, `filtericon`

### Outputs

- `handleChange` — emits on selection change
- `multiSelectPanelShow` — emits when dropdown panel opens

### How PrimeMCSTable Uses ds-multiselect for Filters

In `primemcs-table.component.html`, for `filterType === 'multiselect'` columns:

```html
<ds-multiselect [options]="getMultiselectOptions(header)" [placeholder]="header.filterPlaceholder || 'Filter'" [inputFormControl]="getFilterControl(header.sortKey)" [name]="header.sortKey" [size]="'small'" (handleChange)="onDropdownFilterChange(header.sortKey, $event)" />
```

- `getMultiselectOptions(header)` maps `header.filterOptions: string[]` → `{label, value}[]` (same string for both)
- **`filter` NOT passed** → type-ahead is OFF by default in table multiselect filters
- **`showToggleAll` NOT passed** → select-all toggle is OFF by default

### Body Cell Rendering Pattern

- `@ContentChild('body')` bodyTemplate is **REQUIRED** — no fallback default body
- Template context: `$implicit` = row object, `expanded` = boolean, `headers` = `HeaderColumn[]`
- Consumer pattern (from orders-search-result-table):
  ```html
  @for (h of headers; track h) {
  <td>{{ h.displayFn(searchResult) }}</td>
  }
  ```
- `displayFn` receives the **entire row object** despite param name `columnName`
- No built-in array rendering — arrays need a `displayFn` that joins, or custom `@if` blocks in the `#body` template

### Gaps for Triage Worklist (UOW-003)

1. Triage worklist table has **no `#body` template** (self-closing `<ds-primemcs-table />`)
2. No `displayFn` on any header in `TRIAGE_WORKLIST_TABLE_HEADERS`
3. `triageReasons` is an array of strings — needs array→string rendering logic
4. Multiselect filter has no type-ahead (71 options!) — `filter` input not passed
5. `maxSelectedLabels`/`selectedItemsLabel` not configurable from ds-multiselect

## PrimeMCSTableComponent — Empty, Loading, and Error State Handling

_Discovered: 2025-07-18 (Change 4908156 — UOW-004 queries)_

### Empty State Handling

- **Location**: `libs/shared/ui/design-system/src/lib/components/primemcs-table/primemcs-table.component.html` (lines 178–201)
- **No `emptyMessage` input** — empty messages are hardcoded via constants
- **Control inputs**: `searchError = input(false)` (line 64), `searchInitialized = input(false)` (line 65)
- **Logic**: PrimeNG `#emptymessage` template with two-level conditional gate:
  - `searchInitialized() === false` → blank (nothing renders, pre-search state)
  - `searchInitialized() === true` AND `searchError() === false` → "No matching results found." + hint text
  - `searchInitialized() === true` AND `searchError() === true` → "Something went wrong, try again."
- **Constants** (from `libs/shared/ui/design-system/src/lib/components/constants.ts`):
  - `NO_MATCH_FOUND_HEADER = 'No matching results found.'`
  - `NO_MATCH_FOUND_MESSAGE = 'Check the fields are entered correctly or try searching with different options.'`
  - `SEARCH_ERROR_MESSAGE = 'Something went wrong, try again.'`

### Loading State Handling

- **Input**: `loading = input(false)` (line 62 of TS) — Angular `InputSignal<boolean>`
- **p-table binding**: `[loading]="loading()"` (line 14 of HTML), `loadingIcon="null"` (line 26, suppresses PrimeNG default spinner)
- **Custom skeleton loading**: `#loadingbody` template (lines 114–129) renders `rows()` rows × `visibleHeaders.length` cols of `<p-skeleton height="1.2rem">` cells
- **Triage worklist usage**: forwards `[loading]="loading()"`, also uses it to show skeleton for caption text and disable Export PDF button

### Error Handling Patterns (Codebase-Wide)

Five distinct patterns found:

1. **PrimeMCSTableComponent inline** (primary): `[searchError]` boolean input → inline message in `#emptymessage` template. Used by Orders Search, Triage Worklist, HL7 tables.
2. **SystemErrorComponent banner**: `ErrorService.showError()` → classification → persistent banner. Used for page-level errors (specimen accessioning).
3. **NgRx SignalStore direct**: `store.error()` → custom inline in `pTemplate="emptymessage"`. Used by Manifest Search.
4. **p-message inline**: PrimeNG closable error banner above table for export failures.
5. **Toast**: `MessageService.add()` for action errors (auto-accessioning only, NOT table search).

### TriageWorklistService — Error Signal Chain

- **Service**: `libs/shared/data-access/orders-data-access/src/lib/services/triage-worklist.service.ts`
- **`searchError` computed** (lines 174–177): `computed<Error | undefined>(() => { error = this.triageWorklistResults.error(); return error ? (error as HttpErrorResponse).error as Error : undefined; })`
- **Flow**: HTTP error → `catchError` (log + rethrow) → `rxResource.error()` → `TriageWorklistService.searchError` (Error|undefined) → `TriageWorklistFeatComponent.searchError` (boolean) → `[searchError]` binding → `TriageWorklistTableComponent.searchError` (input) → forwarded to `ds-primemcs-table`

### FilterValues Signal — Dual Mechanism

- **Declaration**: `filterValues = signal<Record<string, string | null>>({})` (line 138)
- **filterControls**: `Record<string, FormControl> = {}` (line 143), lazily created via `getFilterControl(sortKey)`
- **Text filters**: Use `FormControl.valueChanges` → RxJS subscription in parent. Do NOT update `filterValues`. Parent accesses via `viewChild` → `table.getFilterControl(col).valueChanges.pipe(debounceTime(300))`
- **Multiselect filters**: Use `(handleChange)` → `onDropdownFilterChange()` → updates `filterValues` signal + emits `filterChange` output. Value stored is the raw PrimeNG `MultiSelectChangeEvent` object (not a string despite the type)
- **Key insight**: `filterValues` is exclusively for multiselect/dropdown filters. Text filters bypass it entirely.

## Change 4727830 — Zero Specimen Label Printing

_Discovered: 2025-07-15_

### Implementation Details

- **Production change**: Single guard modification in `save.middleware.ts` line 315.
  - Old: `if (selectedTest.receiptedOnUtc === undefined) return;`
  - New: `if (selectedTest.receiptedOnUtc === undefined && selectedTest.zeroSpecimens !== true) return;`
- **Effect**: Zero-specimen tests bypass the receiptedOnUtc guard, reaching `labelPrintService.autoPrintLabelsForReceiptedTest`.
- **Downstream chain**: SaveMiddleware → LabelPrintService → LabelRulesService.getAllLabelsForTest → createNonSpecimenLabels → pushes **AdditionalPaperwork** label (only). `createSpecimenLabels` returns `[]` for zero-specimen tests.

### Testing Patterns Observed

- **Test runner**: `npx nx test specimen-accessioning-orders-ui --testPathPattern=save.middleware`
- **Framework**: Jest + jest-preset-angular, fakeAsync/tick for async flows
- **Mock style**: Module-level `const` objects with `jest.fn()`, cast via `as unknown as Service`
- **Assertion style**: `toHaveBeenCalledTimes`, `toHaveBeenCalledWith(expect.objectContaining(...))`, AAA comments
- **Cleanup**: `jest.clearAllMocks()` + `jest.restoreAllMocks()` in afterEach

### hasZeroSpecimens Three-Way Check (label-rules.service.ts)

```typescript
private hasZeroSpecimens(test: TestModel): boolean {
  return (
    test.zeroSpecimens === true ||
    test.numOfSpecimens === '0' ||
    test.specimens.some(s => s.triageReasons?.includes('xZero Samples Receipted'))
  );
}
```

## Change 4727830 — QA Validation Results

_Validated: 2025-07-15_

### QA Summary (AC1: Print Paperwork Label for Zero Specimens)

- **Status**: PASSED
- **Validation approach**: Code-path review of save.middleware.ts guard change, downstream service review (LabelPrintService, LabelRulesService), targeted middleware tests, full project test suite.
- **Guard change validated**: `save.middleware.ts` line 315 — when `zeroSpecimens === true` and `receiptedOnUtc === undefined`, the guard no longer blocks; auto-print path is reached.
- **Downstream confirmed**: `LabelPrintService.autoPrintLabelsForReceiptedTest` → `LabelRulesService.getAllLabelsForTest` → `createNonSpecimenLabels` generates **AdditionalPaperwork** label for zero-specimen cases.
- **Test results**:
  - Targeted (save.middleware.spec.ts): **47/47 passed**
  - Full project: **1353 passed, 6 skipped, 0 failed**
- **Regression**: None detected
- **Evidence**: `agent-context/4727830/qa/evidence/`

## Change 4908156 — QA Validation Results (Triage Worklist)

_Validated: 2025-07-18_

### QA Summary

- **AC1–AC3**: PASSED — Validated via code-path review and test execution.
- **AC4 (Pipeline Wiring)**: Pipeline infrastructure present, but **pagination offset inconsistency found** (classified as medium bug).
- **Shared component regression**: Passed (primemcs-table, multi-select components).
- **Final recommendation**: REJECT pending remediation of QA-4908156-001.

### Issue QA-4908156-001 — Pagination Offset Inconsistency (Medium Bug)

- **File**: `libs/shared/data-access/orders-data-access/src/lib/services/triage-worklist.service.ts`
- **Problem**: `_first` is computed as `pageNumber * pageSize`, but `pageNumber` is 1-based. This means the first page sends `_first = pageSize` (skipping the first page of results) instead of `_first = 0`.
- **Expected**: For 1-based `pageNumber`, `_first` should be `(pageNumber - 1) * pageSize`.
- **Severity**: Medium — causes incorrect data offset on every page load.
- **Classification**: Bug (QA-4908156-001)

### Key Files Reviewed

- `libs/shared/data-access/orders-data-access/src/lib/services/triage-worklist.service.ts` — data service with pagination bug
- `libs/pearls/specimen-accessioning/features/triage-worklist-feat/src/lib/components/triage-worklist-feat/triage-worklist-feat.component.ts` — feature component wiring
- `libs/shared/ui/design-system/src/lib/components/primemcs-table/primemcs-table.component.html` — shared table component
- `agent-context/4908156/qa/qa_report.yaml` — full QA report

### Evidence

- QA report: `agent-context/4908156/qa/qa_report.yaml`

## Change 4908156 — Post-Fix Re-Verification Results (Triage Worklist)

_Re-verified: 2025-07-18_

### Re-Verification Summary

- **Status**: PASSED — Post-fix re-verification approved.
- **Bug fixed**: QA-4908156-001 (pagination offset inconsistency) — `_first` formula in `TriageWorklistService` corrected to `(pageNumber - 1) * pageSize`.
- **AC4 re-verification**: Now passes with explicit offsets: page1=0, page2=5, page3=10 (pageSize=5).
- **Tests**: All requested tests and build succeeded.
- **Final recommendation**: Approved.
- **Build notes**: Pre-existing warnings present but no blocking failures.

### Key Files

- `libs/shared/data-access/orders-data-access/src/lib/services/triage-worklist.service.ts` — corrected `_first` formula
- `agent-context/4908156/qa/qa_report.yaml` — QA report
- `agent-context/4908156/qa/evidence/test_output/ac4_pagination_offset_reverify.log` — AC4 pagination offset re-verification log
- `agent-context/4908156/qa/evidence/test_output/test_orders-data-access_reverify.log` — orders-data-access test log
- `agent-context/4908156/qa/evidence/test_output/test_specimen-accessioning-triage-worklist-ui_reverify.log` — triage-worklist-ui test log
- `agent-context/4908156/qa/evidence/test_output/build_rls-accession-portal-ui_reverify.log` — build log

### Evidence

- Re-verification logs: `agent-context/4908156/qa/evidence/test_output/`

## UI Container Runtime & Health Endpoint Discovery (CHG-UI-HEALTH-CRN-001)

_Discovered: 2026-03-05 by reference-librarian via information-explorer_

### Runtime Serving Architecture

- **Container runtime** is **Node + Express**, not NGINX.
- **Docker runtime path**:
  - `Dockerfile` uses `FROM node:lts-alpine`
  - `COPY ./out/apps/web-server ./`
  - `COPY ./out/apps/${APP_NAME}/browser ./public`
  - `ENTRYPOINT ["node", "./main.js"]`
- **Server entrypoint**: `apps/web-server/src/main.ts`
  - Serves static files from `./public` via `express.static(...)`
  - Uses SPA catch-all (`app.all(/(.*)/, ...)`) to send `/`

### Health Endpoint Findings

- No `/startup`, `/readiness`, or `/liveness` routes in `apps/web-server/src/main.ts`.
- No health middleware patterns found in `apps/web-server`.
- Existing health checks are app/E2E or service-level:
  - `apps/pearls/rls-sendouts-ui-e2e/src/e2e/app-health-check.cy.ts` (`/health-check/full`)
  - `apps/product-catalog/prodcat-nexus-app-e2e/src/e2e/app-health-check.cy.ts` (`/health-check/full`)
  - `libs/shared/core/src/lib/services/print.service.ts` (`/healthcheck` for PrintGremlin)

### Server Config and Logging Pattern

- Env handling in server layer is direct `process.env` usage (no schema validation):
  - `NODE_PORT` parse in `apps/web-server/src/main.ts`
  - `NODE_HOST` defaulting to `0.0.0.0`
  - env selection `process.env.env || process.env.NODE_ENV || 'dev'`
- Runtime conf mutation pattern:
  - `apps/web-server/src/utils.ts` updates `conf*.json` values recursively.
- Logging in server layer uses `console.log` / `console.error` (no dedicated logger library in web-server).

### Minimal code example (current server shape)

```ts
const app: core.Express = express();
app.use('/', express.static(appDir, staticOptions));
app.all(/(.*)/, (_req, res) => res.sendFile('/', staticOptions));
```

## Change WI-4938096 — Canceled Test Hover Behavior

_Discovered: 2026-03-06 by reference-librarian via information-explorer_

### Key Findings

- **Primary component paths**:
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.ts`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.html`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.ts`
- **Suppression rule already in code**: canceled-pill hover is only rendered when `test.isCanceled === true` **and** `test.canceledOnUtc !== undefined`. Unsaved canceled tests therefore do **not** render the cancel icon/tooltip; after save populates `canceledOnUtc`, hover text displays normally.
- **State transition source**: `orders.store.ts` `cancelTest(...)` sets `isCanceled`, `canceledReason`, and `canceledBy`, but does **not** set `canceledOnUtc`.
- **Unsaved cancel tracking**: `tests.middleware.ts` treats `test.isCanceled === true && test.canceledOnUtc === undefined` as a pending cancel state via `setIsPendingCancel()`.
- **Visual distinction**: `test-pill-helper.ts` uses different colors for saved canceled vs pending unsaved cancel states (saved canceled = red, pending cancel = gray).

### Call Chain

- User cancels test → `orders.store.ts: cancelTest(...)` mutates local test state (`isCanceled=true`, reason/by set, timestamp absent).
- Middleware recomputes pending cancel via `tests.middleware.ts: setIsPendingCancel()`.
- Test-pill computed state checks `isCanceled && canceledOnUtc !== undefined`.
- Template in `test-pill.component.html` only renders the tooltip trigger/template inside `@if (tst.isCanceled)`.
- After save returns persisted `canceledOnUtc`, the computed flag becomes true and the tooltip appears.

### Relevant Test Targets

- `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.cy.ts`
- `apps/pearls/rls-specimen-accessioning-e2e/src/e2e/tests-canceling.cy.ts`

