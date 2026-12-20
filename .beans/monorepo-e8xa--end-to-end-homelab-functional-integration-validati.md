---
# monorepo-e8xa
title: End-to-End Homelab Functional & Integration Validation
status: todo
type: task
priority: normal
tags:
    - homelab
    - validation
created_at: 2026-12-20T05:11:50Z
updated_at: 2026-12-20T05:11:50Z
parent: monorepo-pp5t
blocked_by:
    - monorepo-iszd
    - monorepo-meaa
    - monorepo-fp9b
    - monorepo-xjjw
---

Source: GitHub Issue #7 (https://github.com/hemenkapadia/monorepo/issues/7)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Final cross-epic integration and acceptance verification once Epics 1–4 are complete, confirming empirical Raspberry Pi capacity, household network independence, PKI/OIDC/OpenBao/k0s end-to-end flows, backup restorability, and AI-agent sandbox isolation.

## Checklist
- [ ] Verify Prometheus baselines confirm all 4 Raspberry Pi 3B+ nodes meet 1 GB RAM/swap/load thresholds
- [ ] Verify household LAN devices remain unaffected when homelab services are restarted
- [ ] Verify end-to-end TLS (`step-ca`), OIDC (`Kanidm`), secret retrieval (`OpenBao` -> `k0s`), and Bifrost routing
- [ ] Verify Restic restore drill succeeds for Kanidm DB, OpenBao Raft snapshot, and `step-ca` config
- [ ] Verify mandatory AI-agent isolation denial test suite passes with zero unauthorized LAN/host/secret access
