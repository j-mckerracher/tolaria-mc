---
type: Type
_organized: true
_icon: ticket
_color: green
_sidebar_label: Work Items
_order: 20
_pinned_properties:
  - status
  - change_ids
  - change_id
  - repo
  - branch
  - date
  - belongs_to
  - related_to
---

# Work Item

A Work Item is the primary note for a change, story, or tracked implementation effort.

## Search rule

Use `change_ids` as the canonical searchable field. Store IDs as bare numeric strings:

```yaml
change_ids: ["<work-item-id>"]
```

Keep older fields such as `change_id` or `ado_work_item_id` when they already exist, but use `change_ids` for cross-note search and views.
