---
_organized: true
change_id: '4676250'
story_title: Keyboard Population Sex Field
topics:
- keyboard
- accessibility
- sex-field
- dropdown
- keyboard-shortcut
- wcag
- specimen-accessioning
- order-entry
- ui-component
- first-letter
domain: specimen-accessioning
components_affected: []
date: '2026-01-15'
log_type: workflow-summary
agent: orchestrator
verdict: in-progress
ac_count: 4
type: "Work Item"
change_ids: ["4676250"]
---

# Story 4676250 — Keyboard Population Sex Field

## Title
Enable First-Letter Keyboard Selection for Sex Field

## Context
Users currently must use mouse/touch to select values from the sex field (e.g., "Male", "Female", "Other", "Unknown") in specimen accessioning and order entry workflows. This creates friction in data-entry scenarios where users are already typing and expect keyboard-only interaction to be seamless. Accessibility standards (WCAG 2.1) and modern UX best practices recommend supporting keyboard shortcuts for single-character field population, especially in clinical workflows where hands-free or rapid data entry is common.

The sex field appears in multiple applications across the mcs-products-mono-ui monorepo (specimen accessioning, order entry, etc.) and uses a dropdown or select-like component.

## Goal
Allow users to type a single letter (case-insensitive) while the sex field is in focus to immediately select the matching option, reducing keyboard-to-mouse context switches and improving accessibility.

## Non-Goals
- Modify the underlying data model or API contracts
- Change the visual appearance or styling of the sex field component
- Implement custom keyboard shortcuts beyond first-letter selection (e.g., arrow keys, Escape)
- Support multi-character search or fuzzy matching
- Apply this pattern to other select/dropdown fields (this story is sex-field-specific)

## Scope
**UI/Component Changes:**
- Sex field select component (likely in `libs/pearls/` or a shared form library)
- Keyboard event handler to intercept alphanumeric key presses
- Logic to match first character (case-insensitive) to option labels

**Surfaces Affected:**
- Specimen accessioning app (rls-specimen-accessioning)
- Order entry/viewer apps (rls-order-system-viewer-app, rls-sendouts-ui)
- Any other form that includes a sex field

**Files Likely to be Touched:**
- Sex field component (selector/input/dropdown in libs)
- Unit tests for the sex field component
- Integration tests in relevant E2E test files
- Changelog / release notes

## Requirements
1. When the sex field is in focus and receives a keyboard key press, the component SHALL listen for alphanumeric input (A–Z, case-insensitive).
2. The component SHALL match the pressed character against the first letter of each available option.
3. If exactly one option matches (e.g., "M" for "Male"), the option SHALL be immediately selected and the field value SHALL update.
4. If multiple options match the same first letter (e.g., "F" for both "Female" and "Future"), no automatic selection occurs (or the first match is selected, per accessibility guidelines); document the behavior clearly.
5. The selection event SHALL fire as if the user had clicked/touched the option (consistent with existing option selection).
6. Non-alphanumeric keys (Tab, Shift, Ctrl, etc.) SHALL NOT trigger selection logic.
7. The behavior SHALL work across all supported browsers (Chrome, Firefox, Safari, Edge).
8. Keyboard selection SHALL be logged/observable for debugging (if applicable to the logging framework).

## Acceptance Criteria

**Given** the sex field dropdown is rendered with options ("Male", "Female", "Other", "Unknown")  
**When** the field is in focus and the user presses the key "M"  
**Then** the "Male" option is immediately selected and the field displays "Male"

**Given** the sex field is in focus with options available  
**When** the user presses "F"  
**Then** one of the "F"-starting options is selected (define priority: alphabetical, DOM order, or explicit configuration)

**Given** the sex field is in focus  
**When** the user presses a non-letter key (e.g., Tab, Space, Enter, number)  
**Then** no selection occurs and focus behavior follows standard browser defaults

**Given** the sex field has been updated via keyboard selection  
**When** a form submission event is triggered  
**Then** the selected value is included in the form payload as expected

**Given** the sex field component is in multiple apps (accession, order, sendouts)  
**When** the story is complete  
**Then** the keyboard selection works identically across all instances

## Implementation Notes

**Proposed Approach:**
- Add a `@HostListener` (or `on-keydown` handler) to the sex field select component
- In the handler, check if the pressed key is alphanumeric (use `event.key` for modern browsers; fallback to `event.keyCode` if supporting older browsers)
- Filter available options by first character (case-insensitive comparison)
- If exactly one match exists, trigger option selection (call existing selection method)
- If zero or multiple matches exist, optionally select the first match or log a warning; document the chosen behavior

**Key Modules / Files Likely Touched:**
- `libs/pearls/{relevant-lib}/components/select.component.ts` (or similar)
- `libs/pearls/{relevant-lib}/components/select.component.spec.ts`
- E2E test files for accession, order, sendouts apps
- README or CHANGELOG if significant

**Edge Cases & Failure Modes:**
- Option labels containing special characters (e.g., "M/F") — match only the first alphabetic character
- Empty option list — no-op; log warning
- Dynamic options (added/removed at runtime) — keyboard listener should always reference current options
- Rapid key presses — debounce or clear selection state after a timeout (e.g., 500ms) to allow multi-character search in future, if needed
- Screen readers — ensure announced state changes are correctly propagated (test with a11y tools)

**Data & State Handling:**
- No new application state required; reuse existing sex field state/model
- Selection via keyboard MUST trigger the same form change detection as mouse selection

**Observability / Logging:**
- Log keyboard selection attempts at DEBUG level (e.g., "User selected 'Male' via keyboard")
- Monitor for non-matching key presses (INFO level) to identify confusing option labels or UX issues

**Performance / Security:**
- Minimal performance impact (event listener + linear scan of options)
- No security risk from keyboard input (options are predefined; user input cannot inject arbitrary values)

## Testing Notes

**Unit Tests:**
- Test that pressing "M" when options include "Male" selects "Male"
- Test that pressing "F" with multiple "F"-starting options handles ambiguity (document behavior)
- Test that pressing Tab, Space, or numbers does NOT trigger selection
- Test case-insensitive matching (e.g., "m" should also select "Male")
- Test with empty option list
- Test keyboard selection fires the same change event as mouse selection
- Test that focus is retained after keyboard selection (accessibility)

**Integration Tests (E2E / Cypress):**
- Mount the sex field component in a test form
- Simulate keyboard input (use Cypress `cy.type()` or native `keydown` event)
- Assert field value changes
- Assert form submission includes correct value
- Test in specimen accessioning and order entry apps

**Manual QA Steps:**
1. Open specimen accessioning form or order entry form (any app with sex field)
2. Click to focus the sex field
3. Press "M" — verify "Male" is selected
4. Click to focus again; press "F" — verify appropriate "F"-option is selected (or behavior per spec)
5. Try pressing numbers, Tab, Shift — verify no selection
6. Press uppercase "M" — verify it still works (case-insensitive)
7. Submit the form — verify the sex field value is correctly submitted
8. Test with screen reader (NVDA, JAWS, VoiceOver) — verify announcements are correct

## Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Users unfamiliar with keyboard shortcuts may not discover the feature | Add tooltip or placeholder text (e.g., "Press first letter to select"); update help docs |
| Ambiguous option labels (multiple start with same letter) create confusion | Document behavior in AC; consider adding a visual indicator; consider cycling through matches on repeated key press (future enhancement) |
| Keyboard selection breaks existing form validation or submission flow | Thorough integration testing; ensure keyboard selection triggers same change event as mouse |
| Accessibility tools misinterpret keyboard selection as user interaction | Verify with a11y testing; ensure all state changes trigger proper ARIA live regions or announcements |
| Performance degradation if option list is very large (unlikely for sex field but potential in future) | Current approach is O(n); acceptable; document performance expectations |
| Browser compatibility issues (older IE, etc.) | Test cross-browser; use polyfills if needed (unlikely for event handling) |

## Rollout / Release Plan

1. **Development Phase:**
   - Implement keyboard listener in sex field component
   - Add unit tests (100% coverage for new logic)
   - Verify E2E tests pass across specimen accessioning and order entry apps

2. **QA / Testing Phase:**
   - Manual testing on Windows, macOS, Linux
   - Accessibility audit (WCAG 2.1 AA compliance check)
   - Cross-browser testing (latest Chrome, Firefox, Safari, Edge)
   - Regression testing on existing form submission workflows

3. **Release:**
   - No feature flag required (non-breaking, additive feature)
   - Include changelog entry documenting keyboard shortcut
   - Deploy with standard mcs-products-mono-ui pipeline

4. **Post-Release Monitoring:**
   - Monitor logs for keyboard selection usage (if instrumented)
   - Gather user feedback (support tickets, analytics)
   - Watch for accessibility-related issues in web a11y tools/feedback

5. **Backout Plan:**
   - If critical issue found, remove keyboard event listener and redeploy (simple rollback)
   - No data migration or breaking changes needed

## Open Questions
None.

---

## Work Plan (by repository)

### mcs-products-mono-ui
- [ ] Implementation: 
- [ ] Unit tests: 
- [ ] Integration tests: 
- [ ] Documentation/Changelog: 

## References
- Azure DevOps: 4676250 — Keyboard Population Sex Field

