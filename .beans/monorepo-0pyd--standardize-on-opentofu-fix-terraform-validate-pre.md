---
# monorepo-0pyd
title: Standardize on OpenTofu, fix terraform_validate pre-commit parity, and harden scripts/setup.sh
status: completed
type: bug
priority: normal
tags:
    - precommit
    - opentofu
    - scripts
created_at: 2026-12-28T19:38:00Z
updated_at: 2026-12-28T21:05:05Z
---

## Context
Local `pre-commit run --all-files` failed on `terraform_validate` in `infra/terraform/environments/dev/kvm` and `infra/terraform/modules/kvm/cluster` due to an OpenTofu (`tofu`) vs. HashiCorp Terraform (`registry.terraform.io`) lockfile/cache mismatch and tracked `.terraform.lock.hcl` files inside reusable modules. Auditing `scripts/setup.sh` and `.pre-commit-config.yaml` also revealed local-vs-CI parity gaps and broken single-binary downloads (`curl | grep -m 1` SIGPIPE under `pipefail`, `hadolint` lowercase asset rename, `jdx/jactionlint` -> `jdx/arbitre` rename, missing `tofu`/`packer` installs, and `gitleaks` Go source build vs. `gitleaks-system`).

## Checklist
- [x] Add `infra/terraform/modules/**/.terraform.lock.hcl` to `.gitignore`, untrack the 5 module lockfiles, and normalize `volume/versions.tf` provider source
- [x] Clean stale `.terraform/{modules,providers}` caches and migrate `infra/terraform/environments/dev/kvm/.terraform.lock.hcl` to OpenTofu (`registry.opentofu.org`)
- [x] Update `.pre-commit-config.yaml` (`tofu` hooks + retry-once-with-cleanup, `*.tf(vars)?`, `terraform_trivy` parity flags, `gitleaks-system`, `arbitre-system`)
- [x] Update `.github/workflows/ci-quality-gates.yml` to `opentofu/setup-opentofu` (v2.0.2), `tofu fmt`, and `tofu validate`
- [x] Overhaul `scripts/setup.sh` to reliably install all single-binary tools (`jq` helper, `mktemp -d`, `hadolint`, `arbitre`, `tofu`, `packer`, `shellcheck`) and update `terraform-org-deploy.sh` + docs/skills
- [x] Run `scripts/setup.sh`, `pre-commit run --all-files` (twice to confirm clean `git status`), `tofu validate` (`-lockfile=readonly`), `arbitre`, `beans check`, and policy scripts


## Summary of Changes

- Standardized `infra/terraform/` on OpenTofu (`tofu`): migrated `infra/terraform/environments/dev/kvm/.terraform.lock.hcl` to `registry.opentofu.org` (preserving `dmacvicar/libvirt` `0.8.3` and `hashicorp/null` `3.2.4`), normalized `infra/terraform/modules/kvm/volume/versions.tf` provider source to `hashicorp/null`, untracked the 5 reusable module `.terraform.lock.hcl` files, and added `infra/terraform/modules/**/.terraform.lock.hcl` to `.gitignore`.
- Hardened `.pre-commit-config.yaml` for OpenTofu and local-vs-CI parity: pinned `terraform_fmt` and `terraform_validate` to `--tf-path=tofu`, added `--retry-once-with-cleanup=true` (ordered first for `pre-commit-terraform` v1.96.3) to `terraform_validate`, expanded `terraform_fmt`/`terraform_tflint`/`terraform_trivy` to `*.tf(vars)?`, added `--severity=HIGH,CRITICAL` and `--exit-code=1` to `terraform_trivy`, scoped `trivy-config-non-tf` to `--misconfig-scanners dockerfile,helm,kubernetes .` with `pass_filenames: false`, switched `gitleaks` -> `gitleaks-system` (`pass_filenames: false`), and migrated `jactionlint-system` -> `arbitre-system`.
- Updated `.github/workflows/ci-quality-gates.yml` (`terraform-static`) to SHA-pinned `opentofu/setup-opentofu` (`v2.0.2`), `tofu fmt -check -recursive`, and `tofu validate` (`-lockfile=readonly` for `environments/dev/kvm` and `init -backend=false` for `modules/kvm/*`).
- Overhauled `scripts/setup.sh` to use a `mktemp -d` staging directory with `EXIT` cleanup, `jq`-based GitHub release parsing (eliminating `curl | grep -m 1` SIGPIPE failures under `set -euo pipefail`), fixed `hadolint` lowercase Linux asset matching, migrated `jactionlint` -> `arbitre`, and added standalone single-binary installs for `shellcheck`, `tofu`, and `packer` into `~/.local/bin/`.
- Updated `infra/terraform/environments/dev/kvm/terraform-org-deploy.sh`, `infra/AGENTS.md`, `infra/terraform/README.md`, `.agents/skills/verify-pr-readiness/SKILL.md`, and `.agents/skills/resolve-pr-review/SKILL.md`.
- Verified end-to-end: `bash scripts/setup.sh`, `pre-commit run --all-files`, repeat `pre-commit run terraform_validate --all-files` (zero stray lockfile diffs), CI-equivalent `tofu init -backend=false -lockfile=readonly` + `tofu validate`, `arbitre .github/workflows/ci-quality-gates.yml`, `beans check`, `scripts/check-sensitive-files.py`, and `scripts/check-agent-docs.py`.
