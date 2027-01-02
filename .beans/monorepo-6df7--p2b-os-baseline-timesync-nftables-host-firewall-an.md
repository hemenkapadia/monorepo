---
# monorepo-6df7
title: 'P2b: OS baseline, timesync, nftables host firewall, and node_exporter roles'
status: todo
type: task
priority: high
tags:
    - homelab
    - ansible
    - security
created_at: 2026-12-20T08:04:52Z
updated_at: 2027-01-02T07:36:20Z
parent: monorepo-iszd
blocked_by:
    - monorepo-n8jo
---

Source: GitHub Issue #10 (https://github.com/hemenkapadia/monorepo/issues/10)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Establish hardened OS baselines, accurate time synchronization, default-deny host firewalls (`nftables`), and Prometheus Node Exporter across all Raspberry Pi and Supermicro hosts.

## Checklist
- [ ] Extend `infra/ansible/roles/base/` for group-aware package management, SSH hardening, and unattended security update configuration
- [ ] Create `timesync` role ensuring consistent NTP synchronization across Ubuntu 24.04 and DietPi Debian `trixie`
- [ ] Create `host_firewall` (`nftables`) role enforcing default-deny ingress, scoped SSH/service allowlists, and a timed rollback safeguard against SSH lockout
- [ ] Create `node_exporter` role using `go_binary_install` with `:9100/metrics` restricted to `dl12` (`192.168.114.37`) and wire roles into `playbooks/homelab-base.yml`
- [ ] Validate with `ansible-lint` and document human-run `--check --diff` verification command
