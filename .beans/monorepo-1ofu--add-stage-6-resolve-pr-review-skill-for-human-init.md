---
# monorepo-1ofu
title: Add Stage 6 resolve-pr-review skill for human-initiated PR review loop
status: completed
type: feature
priority: normal
created_at: 2026-12-01T08:52:19Z
updated_at: 2026-12-01T08:56:29Z
parent: monorepo-f3lh
---

Add an on-demand Stage 6 skill (.agents/skills/resolve-pr-review/SKILL.md) enabling a human-initiated loop to inspect PR review feedback (e.g. from GitHub Copilot), critically evaluate each suggestion, implement approved fixes, re-verify, and push updates while leaving thread resolution to the human in the GitHub UI.

## Checklist
- [x] Create .agents/skills/resolve-pr-review/SKILL.md with GraphQL thread inspection, public-repo trust guardrails, human approval gate, and human-only thread resolution
- [x] Update .agents/skills/create-pr/SKILL.md with handoff to resolve-pr-review
- [x] Update AGENTS.md, docs/adr/0001-agentic-development-workflow.md, and docs/README.md to document the 6-stage pipeline
- [x] Verify beans check, check-agent-docs.py, and check-sensitive-files.py pass

## Summary of Changes

- Added Stage 6 skill `.agents/skills/resolve-pr-review/SKILL.md` using `gh api graphql` to inspect unresolved PR review threads, enforce public-repo untrusted-input triage, require explicit human approval before implementing or pushing fixes, and leave GitHub thread resolution strictly to the human in the UI.
- Updated `.agents/skills/create-pr/SKILL.md`, `AGENTS.md`, `docs/adr/0001-agentic-development-workflow.md`, and `docs/README.md` to reflect the 6-stage pipeline.
