---
# monorepo-5kd0
title: 'P1: Authoritative Ansible inventory and read-only discovery script'
status: todo
type: task
priority: high
tags:
    - homelab
    - ansible
created_at: 2026-12-20T08:04:52Z
updated_at: 2026-12-20T08:04:52Z
parent: monorepo-iszd
---

Source: GitHub Issue #9 (https://github.com/hemenkapadia/monorepo/issues/9)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Bring `infra/ansible/inventories/homelab/` into alignment with the authoritative `192.168.114.0/24` IP plan (adding `dl12` `192.168.114.37`), fix `apt_packages` shadowing in `group_vars/`, and provide a read-only discovery script to verify target hosts before OS/service configuration.

## Checklist
- [ ] Update `infra/ansible/inventories/homelab/hosts.yml` to add `dl12` (`192.168.114.37`), remove placeholder comments on `.31–.36`, and encode `hemen.home.arpa` DNS metadata
- [ ] Refactor `group_vars/all.yml`, `rpi.yml`, and `supermicro.yml` so group-specific package lists do not shadow `all.yml`
- [ ] Create read-only `scripts/validation/inventory-check.sh` to check SSH reachability, OS/Debian `trixie` APT repo availability (Kanidm OBS, Twingate), RAM/disks, GPU PCIe slots, and `rpi-node1` 5 TB external USB `UUID`/filesystem/Samba shares
- [ ] Validate with `ansible-lint`, `ansible-inventory --list`, and `shellcheck`
