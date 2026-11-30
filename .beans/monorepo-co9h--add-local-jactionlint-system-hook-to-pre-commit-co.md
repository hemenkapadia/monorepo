---
# monorepo-co9h
title: Add local jactionlint-system hook to .pre-commit-config.yaml
status: completed
type: task
priority: normal
created_at: 2026-11-30T07:16:33Z
updated_at: 2026-11-30T07:19:09Z
parent: monorepo-f3lh
---

Add a repo: local pre-commit hook with id jactionlint-system to lint GitHub Actions workflows, composite actions, and Dependabot configs using the locally installed jactionlint binary.

## Checklist
- [x] Add jactionlint-system local hook to .pre-commit-config.yaml
- [x] Update .agents/skills/verify-pr-readiness/SKILL.md to list jactionlint-system
- [x] Validate .pre-commit-config.yaml syntax, beans check, and check-agent-docs.py

## Summary of Changes
- Added `jactionlint-system` local hook under `repo: local` in `.pre-commit-config.yaml` matching GitHub workflows, composite actions, and Dependabot YAML files.
- Updated `.agents/skills/verify-pr-readiness/SKILL.md` to include `jactionlint-system` in the pre-commit hook list.
