# Documentation Index

This directory holds process documentation, lightweight design specifications, and Architecture Decision Records (ADRs) for the monorepo.

## Quick Links

- [ADR-0001: Agentic Development Workflow](adr/0001-agentic-development-workflow.md) — Foundational process decisions and 6-stage human + agent operating guide (`create-spec-adr` -> `intake-github-issue` -> `implement-bean` -> `verify-pr-readiness` -> `create-pr` -> `resolve-pr-review`)
- [ADR-0002: Homelab Infrastructure Architecture & Security Boundaries](adr/0002-homelab-architecture.md) — Hardware/network allocation (`192.168.114.0/24`), security boundaries, PKI/identity/secrets tiers, unified Go binary installation policy, and non-HA design decisions
- [Spec: Homelab Infrastructure Implementation Plan](specs/2026-12-19-homelab-infrastructure-plan.md) — Dependency-ordered implementation roadmap (`P1`–`P16`), ARM64/Debian `trixie` measurement plan, modular Ansible/Terraform breakdown, and verification/rollback gates
- [Root Agent Instructions](../AGENTS.md) — Canonical rules and skill pipeline for AI coding agents
- [Infrastructure Agent Instructions](../infra/AGENTS.md) — Non-destructive boundaries for `infra/`
- [Spec Template](specs/TEMPLATE.md) — Lightweight spec template for non-trivial changes
- [ADR Template](adr/TEMPLATE.md) — Template for durable architectural decisions

## When to Use Beans, Specs, and ADRs

| Artifact | Location | Use When |
| :--- | :--- | :--- |
| **Bean** | `.beans/` (via `beans` CLI) | **Every unit of work** — milestones, epics, features, tasks, bugs, dependencies, and roadmaps (`beans roadmap`) |
| **Spec** | `docs/specs/YYYY-MM-DD-<slug>.md` | Multi-file features, cross-domain workflow changes, or onboarding a new domain where design alignment is needed before implementation |
| **ADR** | `docs/adr/NNNN-<slug>.md` | Durable architectural, tooling, or security-boundary decisions where future contributors need to know *why* a choice was made |

Specs and ADRs should always link to their corresponding `beans` ID (`monorepo-xxxx`) and be linked back from the bean body.

## Active & Planned Domain Docs

- **Infrastructure** (Active): [Terraform](../infra/terraform/README.md) · [Ansible](../infra/ansible/README.md) · [Packer](../infra/packer/README.md)
- **Future Domains** (Planned): `apps/`, `helm/`, `cicd/` — see [.agents/skills/onboard-domain/SKILL.md](../.agents/skills/onboard-domain/SKILL.md) when introducing a new domain.
