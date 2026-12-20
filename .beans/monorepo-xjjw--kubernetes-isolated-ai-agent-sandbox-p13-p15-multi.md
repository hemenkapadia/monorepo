---
# monorepo-xjjw
title: 'Kubernetes & Isolated AI-Agent Sandbox (P13-P15): Multi-Host k0s, Labs & dl15 NAT Agent VM'
status: todo
type: epic
priority: normal
tags:
    - homelab
    - kubernetes
    - security
created_at: 2026-12-20T05:11:50Z
updated_at: 2026-12-20T05:11:50Z
parent: monorepo-pp5t
blocked_by:
    - monorepo-meaa
    - monorepo-fp9b
---

Source: GitHub Issue #7 (https://github.com/hemenkapadia/monorepo/issues/7)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Stand up individual single-node `k0s` clusters across `dl12`, `dl14`, and `dl15` with non-overlapping MetalLB `/30` pools, build experimental 3-VM Rook/Ceph and Talos labs, and build the strictly isolated `dl15` AI-agent sandbox VM with mandatory denial testing.

## Planned Scope (to be broken into per-phase issues/tasks)
- [ ] P13: Deploy individual single-node `k0s` clusters on `dl12` (`.224–.227`), `dl14` (`.228–.231`), and `dl15` (`.232–.235`) with OpenEBS LocalPV, MetalLB, ingress, `cert-manager` + `step-ca`, and OpenBao auth/CSI
- [ ] P14: Build experimental 3-VM `k0s` + Rook/Ceph cluster (virtual OSD disks) and separate Talos learning cluster using lab MetalLB pool (`.236–.239`)
- [ ] P15: Provision isolated `dl15` NAT AI-agent VM, host-side `nftables` egress allowlist (Bifrost, broker, DNS/NTP, approved external APIs only), allowlisted tool broker, and mandatory `test-agent-isolation.sh` denial suite
