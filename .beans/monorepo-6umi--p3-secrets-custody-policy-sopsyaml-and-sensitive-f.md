---
# monorepo-6umi
title: 'P3: Secrets custody policy, .sops.yaml, and sensitive-file guard expansion'
status: todo
type: task
priority: high
tags:
    - homelab
    - security
created_at: 2026-12-20T08:04:52Z
updated_at: 2026-12-20T08:04:52Z
parent: monorepo-iszd
blocked_by:
    - monorepo-6df7
---

Source: GitHub Issue #11 (https://github.com/hemenkapadia/monorepo/issues/11)
Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Establish tiered secret-custody rules (`gopass`/`age`, `SOPS`/`age`, offline archival custody) and harden repository pre-commit/CI guards before deploying Twingate, `step-ca`, Kanidm, and OpenBao.

## Checklist
- [ ] Create `docs/security/secrets-policy.md` documenting human (`gopass`/`age`), versioned config (`SOPS`/`age`), offline archival (post-quantum harvest-now-decrypt-later mitigation), and OpenBao secret boundaries
- [ ] Add `.sops.yaml` configuration template (no private keys committed)
- [ ] Extend `scripts/check-sensitive-files.py` and `.gitignore` to block `age` private keys (`*.agekey`, `keys.txt`) and CA private keys (`*.p12`, `*.pfx`, `*ca_key*`) while permitting verified `*.sops.yaml`/`*.sops.yml`
- [ ] Add automated negative tests verifying `scripts/check-sensitive-files.py` blocks synthetic `*.agekey` and CA key paths and passes `check-agent-docs.py`
