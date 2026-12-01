---
# monorepo-csrj
title: Align .gitignore and root README for agentic workflow
status: completed
type: task
priority: normal
created_at: 2026-11-29T09:29:20Z
updated_at: 2026-11-29T09:34:39Z
parent: monorepo-f3lh
---

Ensure local agent overrides and secrets are ignored while .beans/ and .agents/ stay tracked, and link the new workflow from README.md.

## Checklist
- [x] Update .gitignore for local agent state, secrets, and Terraform state/tfvars
- [x] Update README.md with Agentic Development & Work Tracking section

## Summary of Changes

- Updated `.gitignore` for local agent overrides, secrets, and Terraform state/tfvars while keeping `.beans/`, `.beans.yml`, and `.agents/` tracked.
- Added Agentic Development & Work Tracking section and active-vs-planned note to root `README.md`.
