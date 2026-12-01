---
name: onboard-domain
description: >-
  Use this skill when introducing a new top-level monorepo domain (such as
  apps/, helm/, or cicd/) so agent context, beans tracking, pre-commit hooks,
  CI path filters, and ownership stay consistent.
---

# New Monorepo Domain Onboarding Checklist

Follow this playbook whenever activating a new domain planned in [README.md](../../../README.md) (for example `apps/`, `helm/`, or `cicd/`).

## Steps

1. **Create a Tracking Epic in `beans`**:
   - Create an epic (`beans create --json "Onboard <domain> domain" -t epic -s in-progress`) and child tasks for scaffolding, tooling, and verification.
   - If the domain introduces significant architecture choices, draft a spec/ADR using [create-spec-adr](../create-spec-adr/SKILL.md).

2. **Add Domain-Scoped Agent Context**:
   - Create `<domain>/AGENTS.md` describing the domain's layout, allowed autonomous commands (build/test/lint), human-gated commands (deploys/releases), and secrets hygiene.
   - Add the domain to the Repository Map in root [AGENTS.md](../../../AGENTS.md).

3. **Register Conventional Commit Scope**:
   - Add the domain scope (e.g., `apps`, `helm`, or specific service/chart name) to the canonical scope list in root [AGENTS.md](../../../AGENTS.md).

4. **Wire Local & Remote Quality Gates**:
   - Add domain-appropriate linters/formatters to [.pre-commit-config.yaml](../../../.pre-commit-config.yaml) scoped with `files: ^<domain>/...`.
   - Add a path-filtered validation job in [.github/workflows/ci-quality-gates.yml](../../../.github/workflows/ci-quality-gates.yml) so PRs touching `<domain>/**` run automatically without slowing unrelated domains.

5. **Update Ownership & Documentation**:
   - Uncomment or add the `<domain>/` entry in [.github/CODEOWNERS](../../../.github/CODEOWNERS).
   - Add the domain to the index in [docs/README.md](../../../docs/README.md) and update its status in root [README.md](../../../README.md).
   - Add any domain-specific ignores (build outputs, caches, local secrets) to [.gitignore](../../../.gitignore).

6. **Verify & Submit**:
   - Run [verify-pr-readiness](../verify-pr-readiness/SKILL.md) (`beans check`, security/link guards, and `pre-commit run --all-files`) before opening a PR via [create-pr](../create-pr/SKILL.md).
