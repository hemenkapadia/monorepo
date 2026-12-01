---
# monorepo-1o6u
title: Add GitHub templates, CODEOWNERS, local beans pre-commit hook, and CI gates
status: completed
type: task
priority: normal
created_at: 2026-11-29T09:29:19Z
updated_at: 2026-11-29T09:34:39Z
parent: monorepo-f3lh
---

Standardize PR verification checklists, optional GitHub issue intake, ownership, local beans check hook, and path-filtered static CI gates.

## Checklist
- [x] Add .github/PULL_REQUEST_TEMPLATE.md
- [x] Add optional .github/ISSUE_TEMPLATE/ intake forms and config.yml
- [x] Add .github/CODEOWNERS
- [x] Add local beans check hook to .pre-commit-config.yaml
- [x] Add .github/workflows/ci-quality-gates.yml

## Summary of Changes

- Added `.github/PULL_REQUEST_TEMPLATE.md`, optional intake forms under `.github/ISSUE_TEMPLATE/`, `.github/CODEOWNERS`, and path-filtered `.github/workflows/ci-quality-gates.yml`.
- Added local `beans-check` hook to `.pre-commit-config.yaml`.
