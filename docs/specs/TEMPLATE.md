# Spec: <Short Title>

- **Bean ID**: `monorepo-xxxx`
- **Status**: Draft | In Review | Approved | Implemented
- **Date**: YYYY-MM-DD
- **Affected Domains**: e.g., `infra/terraform`, `infra/ansible`, `scripts`, `apps`
- **Related Issue / ADR**: Optional `#<github-issue>` / `docs/adr/NNNN-...md`

## Context & Problem Statement

Briefly describe what problem this solves and why now.

## Goals

- Goal 1
- Goal 2

## Non-Goals

- Explicitly state what is out of scope for this change.

## Proposed Approach

High-level design, affected components, and key trade-offs (keep concise; avoid pasting full source files).

## Safety, Secrets & Rollback Considerations

- Blast radius and non-destructive dry-run strategy
- Secrets/state handling (confirm nothing sensitive is committed)
- Rollback plan if a post-merge live rollout fails

## Acceptance & Verification Criteria

- [ ] Criterion 1
- [ ] `beans check` and `pre-commit run --all-files` pass
- [ ] Relevant domain static checks / dry-runs verified
