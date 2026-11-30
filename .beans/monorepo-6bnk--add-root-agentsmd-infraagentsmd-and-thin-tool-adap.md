---
# monorepo-6bnk
title: Add root AGENTS.md, infra/AGENTS.md, and thin tool adapters
status: completed
type: task
priority: high
created_at: 2026-11-29T09:29:19Z
updated_at: 2026-11-29T09:32:57Z
parent: monorepo-f3lh
---

Create the canonical tool-agnostic agent instructions and thin adapters for Claude Code and GitHub Copilot.

## Checklist
- [x] Create root AGENTS.md with repo map, beans workflow, safety matrix, and commit standards
- [x] Create infra/AGENTS.md with non-destructive infrastructure boundaries
- [x] Create CLAUDE.md and .github/copilot-instructions.md thin adapters

## Summary of Changes

- Added root `AGENTS.md` covering repository map, mandatory `beans` workflow, spec-lite planning, non-destructive infra safety matrix, scoped Conventional Commits, and pre-PR verification.
- Added `infra/AGENTS.md` scoping non-destructive infrastructure and secret/state hygiene rules.
- Added thin adapters in `CLAUDE.md` and `.github/copilot-instructions.md`.
