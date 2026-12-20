---
# monorepo-meaa
title: 'Core Platform, Monitoring & Backup (P5-P10): Twingate, PKI, Prometheus, Kanidm, OpenBao & Restic'
status: todo
type: epic
priority: high
tags:
    - homelab
    - ansible
created_at: 2026-12-20T05:11:50Z
updated_at: 2026-12-20T05:11:50Z
parent: monorepo-pp5t
blocked_by:
    - monorepo-iszd
---

Source: GitHub Issue #7 (https://github.com/hemenkapadia/monorepo/issues/7)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Deploy remote access, two-tier internal PKI, early observability (to empirically measure 1 GB Raspberry Pi usage), centralized identity, Vault-compatible secrets research (OpenBao), and tested encrypted Restic backups to `hemen-dell-3350`.

## Planned Scope (to be broken into per-phase issues/tasks)
- [ ] P5: Provision Twingate Connector on `rpi-node4` via Ansible (`twingate_connector` role; client installed manually on `hemen-dell-3350`) with resource-scoped access
- [ ] P6: Establish offline Root CA runbook and deploy `step-ca` (`rpi-node1`) + `ca_trust` across homelab hosts
- [ ] P7: Deploy Prometheus, Grafana, and `nvidia-smi` GPU telemetry collector on `dl12` with RPi/Supermicro/DNS/GPU dashboards
- [ ] P8: Deploy Kanidm on `rpi-node2` (TLS via `step-ca`, read-only LDAP, OIDC, initial 4 groups & 4 users)
- [ ] P9: Deploy single-node OpenBao (Raft, manual Shamir unseal, `disable_mlock = true`) on `rpi-node3` with scoped KV policies
- [ ] P10: Configure encrypted Restic backups to `hemen-dell-3350` and execute documented restore drills (Kanidm DB, OpenBao Raft snapshot, `step-ca` config)
