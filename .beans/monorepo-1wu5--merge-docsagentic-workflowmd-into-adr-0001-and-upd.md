---
# monorepo-1wu5
title: Merge docs/agentic-workflow.md into ADR-0001 and update references
status: completed
type: task
priority: normal
created_at: 2026-11-30T04:49:18Z
updated_at: 2026-11-30T07:19:13Z
parent: monorepo-f3lh
---

Consolidate the 5-stage operating workflow from docs/agentic-workflow.md into docs/adr/0001-agentic-development-workflow.md, remove docs/agentic-workflow.md, and update all references.

## Checklist
- [x] Merge workflow stages and gate table into docs/adr/0001-agentic-development-workflow.md
- [x] Delete docs/agentic-workflow.md
- [x] Update all references across the repository
- [x] Run check-agent-docs.py and beans check

## Summary of Changes

- Merged the 5-stage operating workflow and verification gates table from `docs/agentic-workflow.md` into `docs/adr/0001-agentic-development-workflow.md`.
- Deleted `docs/agentic-workflow.md`.
- Updated all active references in `AGENTS.md`, `README.md`, and `docs/README.md` to point to `docs/adr/0001-agentic-development-workflow.md`.
