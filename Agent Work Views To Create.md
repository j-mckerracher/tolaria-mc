---
type: "Work Note"
_organized: true
status: Needs Review
---

# Agent Work Views To Create

Create these Tolaria custom views manually or after confirming the view schema:

## Recent Agent Work
Filter: `type = Conversation`, recent date or modified date.
Sort: newest first.

## Agent Notes Needing Review
Filter: `type = Conversation`, `status = Needs Review`.
Sort: newest first.

## Agent Work By Repo
Filter: `type = Conversation`.
Visible columns: date, status, agent, tool, repo, branch, outcome, change_ids, touched_paths.

## Blocked Or Partial Agent Sessions
Filter: `type = Conversation`, outcome/status indicates Partial, Blocked, Error, or Needs Review.

## Recent Decisions
Filter: `type = Decision`, recent date.
Sort: newest first.
