---
# monorepo-8md0
title: 'P4b: Data-preserving Samba role on rpi-node1 for 5 TB external USB'
status: todo
type: task
priority: high
tags:
    - homelab
    - ansible
    - storage
created_at: 2026-12-20T08:04:52Z
updated_at: 2026-12-20T08:04:52Z
parent: monorepo-iszd
blocked_by:
    - monorepo-6df7
---

Source: GitHub Issue #12 (https://github.com/hemenkapadia/monorepo/issues/12)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Manage Samba and persistent mounting of the dedicated 5 TB external USB drive on `rpi-node1` via Ansible without touching the 32 GB OS USB drive or risking existing media data.

## Checklist
- [ ] Create `infra/ansible/playbooks/roles/samba/` installing Debian `trixie` APT `samba`
- [ ] Configure persistent mount using stable `UUID=`/`PARTUUID=` with `nofail,noatime`, strictly separated from the 32 GB OS USB drive (no formatting/partitioning tasks)
- [ ] Configure Samba shares with explicit access controls and `nftables` LAN allow rules
- [ ] Ensure `install`, `upgrade`, `disable`, and `uninstall` preserve all existing data on the 5 TB drive by default and validate with `ansible-lint`
