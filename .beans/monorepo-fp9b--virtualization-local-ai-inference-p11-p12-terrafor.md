---
# monorepo-fp9b
title: 'Virtualization & Local AI Inference (P11-P12): Terraform libvirt 0.9.x, GPUs, llama.cpp & Bifrost'
status: todo
type: epic
priority: normal
tags:
    - homelab
    - terraform
    - ai
created_at: 2026-12-20T05:11:50Z
updated_at: 2026-12-20T05:11:50Z
parent: monorepo-pp5t
blocked_by:
    - monorepo-iszd
---

Source: GitHub Issue #7 (https://github.com/hemenkapadia/monorepo/issues/7)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Upgrade KVM virtualization modules to `dmacvicar/libvirt` `0.9.x` across `dl12`, `dl14`, and `dl15` (bridged pool `192.168.114.192–223` + isolated NAT support), then configure mixed-architecture NVIDIA GPUs, `llama.cpp` inference, and the central Bifrost LLM gateway on `dl12`.

## Planned Scope (to be broken into per-phase issues/tasks)
- [ ] P11: Refactor `infra/terraform/modules/kvm/` (`domain`, `volume`, `network`, `storage`, `cloud_init`, `cluster`) to `dmacvicar/libvirt` `0.9.x` and create per-host environments for `dl12`, `dl14`, `dl15` + `kvm_host` Ansible alignment
- [ ] P12: Implement `nvidia_gpu` role (Pascal `SM 6.1` proprietary drivers on `dl12`/`dl14` vs Ampere `SM 8.6` on `dl15`, `nvidia-smi -pl` 15 A power caps), `llama_cpp` (per-arch CUDA builds), optional `ollama`, and `bifrost` gateway on `dl12`
