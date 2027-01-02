---
# monorepo-iszd
title: 'Homelab Foundation (P1-P4): Inventory, OS Baseline, Secrets Custody, DNS & Samba'
status: todo
type: epic
priority: high
tags:
    - homelab
    - ansible
created_at: 2026-12-20T05:11:50Z
updated_at: 2027-01-02T07:41:10Z
parent: monorepo-pp5t
---

Source: GitHub Issue #7 (Milestone) — Phase Issues: #9 (P1), #10 (P2), #11 (P3), #12 (P4)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Establish the physical host inventory, baseline hardening, unified pinned Go binary installation framework, tiered secrets custody, internal DNS (`hemen.home.arpa`), and data-preserving Samba configuration without affecting household LAN DNS.

## Planned Scope (to be broken into per-phase issues/tasks)
- [x] P0: Standardize `infra/ansible/` layout (`roles/`), add `dl12` (`192.168.114.37`) to `hosts.yml`, and harden node bootstrapping (`roles/bootstrap_ansible/` + `playbooks/bootstrap.yml`) (`monorepo-3pqj`)
- [ ] P1: Complete authoritative `infra/ansible/inventories/homelab/hosts.yml` DNS metadata (`hemen.home.arpa`), fix `group_vars/` shadowing, verify Debian `trixie` APT repos (Kanidm OBS, Twingate), and inspect `rpi-node1` 5 TB USB `UUID`/filesystem/shares
- [ ] P2: Implement Ansible `base`, unified version-pinned `go_binary_install` (`arm64`/`amd64`), `host_firewall` (`nftables`), `node_exporter`, and `timesync` roles
- [ ] P3: Establish `gopass`/`age`/`SOPS` custody docs (`.sops.yaml`, `docs/security/secrets-policy.md`) and extend `scripts/check-sensitive-files.py` + `.gitignore` for `age`/CA keys
- [ ] P4: Implement `blocky` (`rpi-node1`, DoT to `1.1.1.3`/`1.0.0.3`, inventory-generated records) and data-preserving `samba` role (5 TB USB mounted by `UUID`)
