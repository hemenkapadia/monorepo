---
# monorepo-n8jo
title: 'P2a: Unified version-pinned Go binary installer Ansible role (go_binary_install)'
status: todo
type: task
priority: high
tags:
    - homelab
    - ansible
created_at: 2026-12-20T08:04:52Z
updated_at: 2026-12-20T08:04:52Z
parent: monorepo-iszd
blocked_by:
    - monorepo-5kd0
---

Source: GitHub Issue #10 (https://github.com/hemenkapadia/monorepo/issues/10)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Implement the unified Ansible role (`go_binary_install`) required by ADR-0002 so all Go single-binary services (Node Exporter, Blocky, `step-ca`, OpenBao, Prometheus, etc.) install pinned versions cleanly across `arm64` and `amd64` inventory hosts.

## Checklist
- [ ] Create `infra/ansible/playbooks/roles/go_binary_install/` supporting `arm64`/`amd64` architecture mapping, pinned version variables, SHA256 checksum verification, and atomic binary placement
- [ ] Support full lifecycle states (`install`, `uninstall`, `enable`, `disable`) with data-preservation defaults and systemd unit templating
- [ ] Add role defaults/README documenting invocation contract and fallback criteria (APT when no single binary exists or APT ships latest)
- [ ] Validate with `ansible-lint` and YAML checks
