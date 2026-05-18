---
type: "Work Note"
_organized: true
related_to: []
---

# Fix: Calendar Icon Clipping in Date Fields After PrimeNG 19 Upgrade

## Actions
- Ran `/troubleshoot` multi-agent pipeline to investigate calendar icon clipping in DOB and Collected fields of CORE Specimen Accessioning
- Used Playwright to visually confirm the bug and inspect computed CSS / DOM structure at runtime
- Applied SCSS fix to `datepicker.component.scss` in `Mine/mcs-products-mono-ui` (the active dev server repo) and also `Code/mcs-products-mono-ui`
- Visually confirmed fix via Playwright screenshot — both icons now render at 20×20px with all custom styles applied

## Decisions
- Fixed by removing the extra `.p-datepicker { }` nesting level from the `::ng-deep` SCSS block — not by adjusting pixel dimensions
- Merged the two `&:focus` handlers (one had `--border-color`, one had `--mayo-blue`) into a single `--mayo-blue` rule since they now target the same element

## Discoveries
- **PrimeNG 18 → 19 breaking CSS change**: In PrimeNG 18, the datepicker rendered an inner `<div class="p-datepicker">` inside the `<p-datepicker>` host element. In PrimeNG 19, the host element itself gets class `p-datepicker` — no inner wrapper div exists.
- The original selector `p-datepicker .p-datepicker .p-datepicker-input-icon-container` required an inner `.p-datepicker` that no longer exists in PrimeNG 19, so `querySelectorAll` returned 0 matches — all custom styles in that block were silently dead.
- The first attempted fix (changing `18px → $icon-width/height`) was applied to the wrong repo (`Code/mcs-products-mono-ui`) while the dev server runs from `Mine/mcs-products-mono-ui`.
- The visual "partial character" icon appearance was PrimeNG's own unstyled default rendering when no custom CSS was overriding the container layout.
- Confirmed via `getComputedStyle`: before fix — `display: block, width: 22px, zIndex: 50`; after fix — `display: flex, width: 20px, zIndex: 999`.

## Errors & Fixes
- Initial multi-agent pipeline produced wrong root cause (blamed 18px vs 20px size mismatch) — the real cause was the selector never matching due to PrimeNG 19 DOM restructuring.
- Edited wrong repo file first; discovered the active dev server runs from `Mine/mcs-products-mono-ui`, not `Code/mcs-products-mono-ui`.

## Future Ideas
- Any other `::ng-deep p-datepicker .p-datepicker { ... }` selectors across the monorepo are likely broken for the same reason and should be audited.
- Consider linting for stale `::ng-deep` selectors after major PrimeNG upgrades.
