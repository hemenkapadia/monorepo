---
# monorepo-38oz
title: Add on-demand gh CLI GitHub issue intake and triage skill
status: completed
type: feature
priority: normal
created_at: 2026-11-29T21:51:28Z
updated_at: 2026-11-30T07:18:53Z
parent: monorepo-f3lh
---

Add an on-demand agent skill using the GitHub CLI (gh) that accepts an explicit GitHub issue number/URL, inspects it safely as untrusted public-repo input, deduplicates against .beans/, converts it into the appropriate bean entity after user confirmation, and starts implementation only on explicit user go-ahead.

## Checklist
- [x] Create .agents/skills/github-issue-intake/SKILL.md with explicit-input and public-repo prompt-injection guardrails
- [x] Reference github-issue-intake skill and gh safety policy in AGENTS.md
- [x] Reference github-issue-intake skill in docs/agentic-workflow.md and .agents/skills/beans-workflow/SKILL.md
- [x] Verify beans check and markdown link integrity

## Summary of Changes

- Added on-demand `.agents/skills/github-issue-intake/SKILL.md` using `gh` CLI with explicit issue-number input, public-repo untrusted-input/author checks, bean deduplication, human confirmation gates before bean creation/GitHub writes/execution, and complexity-based routing.
- Updated `AGENTS.md`, `docs/agentic-workflow.md`, and `.agents/skills/beans-workflow/SKILL.md` to reference the skill and enforce zero unattended GitHub issue polling.
