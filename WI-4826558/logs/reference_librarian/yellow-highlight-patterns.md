---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# Yellow Highlight Styling Patterns in MCS Products Mono UI

## Design Tokens (pearls-theme.css)
- `--yellow-700: #a16207` — Bold yellow text color
- `--yellow-500: #eab308` — Brighter yellow for accents
- `--yellow-100: #fef9c3` — Light yellow background
- `--p-tag-warn-background: var(--yellow-100)`
- `--p-tag-warn-color: var(--yellow-700)`

## Existing .gold Class Pattern
Used in test-pill and test-pill-child-specimen components for specimen ID pills:
```scss
.gold {
  color: var(--yellow-500);
  background-color: var(--yellow-100);
  border: 2px solid var(--yellow-500);
}
```
File: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.scss` (lines 89-137)

## Bold Font Patterns
- `.non-preferred` class in select/multiselect uses `font-family: 'MayoClinicSans-Bold' !important`
- `.p-badge` uses `font-weight: 700; font-family: 'MayoClinicSans-Bold'`
- `.orderedTestId` uses `font-weight: 800`

## Warning Box Pattern
File: print-options.component.scss
```scss
.warning-text-box {
  background-color: #fff9c4;
  border: 1px solid #fbc02d;
  padding: 16px;
  border-radius: 4px;
}
```

## PrimeNG Components
- `p-tag severity="warn"` — uses yellow-100 bg + yellow-700 text
- `p-badge` — has built-in bold (700)

## Recommended Approach for 'Multiple' Bold + Yellow Highlight
Combine the `.gold` pattern variables with bold font-weight for the labelOverride display in select/multiselect components.

## Keywords
yellow highlight, bold styling, gold class, warning, design tokens, pearls-theme, p-tag, MayoClinicSans-Bold
