---
# monorepo-slm6
title: 'P4a: Blocky DNS role on rpi-node1 with inventory-generated records'
status: todo
type: task
priority: high
tags:
    - homelab
    - ansible
    - dns
created_at: 2026-12-20T08:04:52Z
updated_at: 2026-12-20T08:04:52Z
parent: monorepo-iszd
blocked_by:
    - monorepo-6df7
---

Source: GitHub Issue #12 (https://github.com/hemenkapadia/monorepo/issues/12)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Deploy homelab-scoped internal DNS (`hemen.home.arpa`) on `rpi-node1` using Blocky while keeping all household devices independent on eero/Cloudflare DNS.

## Checklist
- [ ] Create `infra/ansible/playbooks/roles/blocky/` installing pinned `linux_arm64` Blocky via `go_binary_install`
- [ ] Template Blocky config with DoT upstream to Cloudflare Family (`1.1.1.3`/`1.0.0.3`), inventory-generated `*.hemen.home.arpa` custom DNS mappings, conservative initial blocklist, and bounded query-log retention
- [ ] Expose Prometheus metrics endpoint restricted to `dl12` (`192.168.114.37`) and add matching `nftables` allow rules
- [ ] Support `install`/`uninstall`/`enable`/`disable` lifecycle and validate with `ansible-lint`
