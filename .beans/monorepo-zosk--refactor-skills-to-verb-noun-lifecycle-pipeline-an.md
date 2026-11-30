---
# monorepo-zosk
title: Refactor skills to verb-noun lifecycle pipeline and harden pre-commit checks
status: completed
type: feature
priority: high
created_at: 2026-11-30T02:10:10Z
updated_at: 2026-11-30T07:18:50Z
parent: monorepo-f3lh
---

Standardize all agent skills to cross-tool-safe lowercase verb-noun naming with clean pipeline separation, add create-pr and manage-beans skills, harden pre-commit security and integrity hooks, and clean working tree.

## Checklist
- [x] Clean stray infra/terraform working tree changes
- [x] Create verb-noun skills: create-spec-adr, intake-github-issue, implement-bean, manage-beans, verify-pr-readiness, create-pr (and align onboard-domain)
- [x] Add pre-commit hooks for no-commit-to-branch, sensitive file blocking, and agent docs/skills/links verification
- [x] Update AGENTS.md, docs/, CLAUDE.md, .github/ templates, and README.md cross-references
- [x] Run full verification suite (beans check, new pre-commit check scripts, YAML/link/frontmatter validation)

## Summary of Changes

- Reverted 7 stray modified files under `infra/terraform/` to keep `feat-agentic-setup` clean.
- Standardized all 7 workspace skills to cross-tool-safe lowercase `verb-noun` naming (`create-spec-adr`, `intake-github-issue`, `implement-bean`, `manage-beans`, `verify-pr-readiness`, `create-pr`, `onboard-domain`) with decoupled planning, execution, verification, and PR submission stages.
- Added `no-commit-to-branch`, `block-sensitive-files` (`scripts/check-sensitive-files.py`), and `check-agent-docs` (`scripts/check-agent-docs.py`) to `.pre-commit-config.yaml` and mirrored the script checks in `.github/workflows/ci-quality-gates.yml`.
- Updated `AGENTS.md`, `docs/agentic-workflow.md`, `docs/README.md`, `docs/adr/0001-agentic-development-workflow.md`, and `.github/PULL_REQUEST_TEMPLATE.md`.
