---
# monorepo-5qvi
title: Epic 1 Functional & Static Validation (P1-P4)
status: todo
type: task
priority: high
tags:
    - homelab
    - validation
created_at: 2026-12-20T08:04:52Z
updated_at: 2027-01-02T07:36:20Z
parent: monorepo-iszd
blocked_by:
    - monorepo-5kd0
    - monorepo-n8jo
    - monorepo-6df7
    - monorepo-6umi
    - monorepo-slm6
    - monorepo-8md0
    - monorepo-3pqj
---

Source: GitHub Issues #9, #10, #11, #12 (Parent Milestone #7)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Cross-bean integration and static validation gate for Epic 1 (`monorepo-iszd`) once all `P1`–`P4` implementation tasks are complete.

## Checklist
- [ ] Verify `ansible-lint`, `shellcheck`, `check-sensitive-files.py` (with negative tests), `check-agent-docs.py`, `beans check`, and `pre-commit` all pass across Epic 1 changes
- [ ] Verify `ansible-inventory --list` renders authoritative `.31–.37` hosts and `hemen.home.arpa` DNS variables cleanly
- [ ] Document and confirm human-run dry-run verification (`ansible-playbook ... --check --diff`) and post-rollout checks (SSH safety, Blocky DNS resolution, household DNS independence, 5 TB USB mount & data preservation)
