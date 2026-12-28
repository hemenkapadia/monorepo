---
# monorepo-k8vr
title: Configure Zed global/project settings, uniform 2-space style configs, and expanded pre-commit hooks
status: completed
type: task
priority: normal
tags:
    - workflow
    - precommit
    - zed
created_at: 2026-12-27T03:45:41Z
updated_at: 2026-12-27T20:02:52Z
---

## Context
Configure layered Zed editor settings (global `~/.config/zed/settings.json` + committed `.zed/settings.json` and `.zed/tasks.json`), enforce uniform 2-space indentation across languages (except hard-tab formats Go, Makefile, TSV), establish shared linter/formatter configs, and expand local pre-commit checks and `scripts/setup.sh`.

## Checklist
- [x] Update global `~/.config/zed/settings.json` with extensions, save hygiene, 2-space defaults, hard-tab exceptions, and LSP configs
- [x] Add committed `.zed/settings.json` and `.zed/tasks.json` for repo-specific overrides and on-demand security/lint tasks
- [x] Add shared style & linter configs (`.editorconfig`, `.shellcheckrc`, `ruff.toml`, `.yamllint.yml`, `.taplo.toml`)
- [x] Update `.pre-commit-config.yaml` (`shfmt`, expanded `shellcheck`, `gitleaks`, `ruff`, `yamllint`, `taplo`, `hadolint`, `trivy-config-non-tf`) and `scripts/setup.sh`
- [x] Reformat existing repo scripts (`scripts/setup.sh`, `scripts/check-*.py`, `terraform-org-deploy.sh`) to 2 spaces and resolve any linter findings
- [x] Verify JSON validity, `beans check`, policy checks, and all runnable `pre-commit` hooks across `--all-files`


## Summary of Changes

- Updated global `~/.config/zed/settings.json` with `ensure_final_newline_on_save`, `remove_trailing_whitespace_on_save`, `auto_install_extensions` (`ansible`, `dockerfile`, `helm`, `jinja2`, `marksman`, `terraform`, `toml`), uniform 2-space language defaults (with hard-tab exceptions for Go and Makefile), non-destructive save behavior for YAML/Ansible/Markdown/Dockerfile/Helm/Jinja2, and LSP tuning (`ruff` with `filesystemFirst` + `indent-width: 2`, `basedpyright` in `standard` mode, `gopls` with `staticcheck`, `yaml-language-server`).
- Added committed `.zed/settings.json` (repo `file_types`, Packer `packer fmt -` override, `ansible-language-server` config path, YAML SchemaStore mappings) and `.zed/tasks.json` (on-demand `pre-commit`, `gitleaks`, `trivy`, `tflint`, `ansible-lint`, `beans check`, and policy checks).
- Added single-source-of-truth repo style/linter configs: `.editorconfig`, `.shellcheckrc`, `ruff.toml`, `.yamllint.yml` (aligned with `ansible-lint` requirements), and `.taplo.toml`.
- Expanded `.pre-commit-config.yaml` with `gitleaks`, `shfmt` (`-i 2 -ci -bn -sr -w`), expanded `shellcheck` (`types: [shell]`), `ruff-check`/`ruff-format`, `yamllint`, `taplo-format`/`taplo-lint` (`--no-schema`), `hadolint-system`, and `trivy-config-non-tf`.
- Updated `scripts/setup.sh` with idempotent install blocks for missing local CLI tools and reformatted `scripts/setup.sh`, `infra/terraform/environments/dev/kvm/terraform-org-deploy.sh`, `scripts/check-sensitive-files.py` (with scoped `# noqa: S603`), and `scripts/check-agent-docs.py` to 2 spaces.
- Verified JSON validity, `beans check`, policy scripts, and all runnable `pre-commit` hooks (`--all-files`, skipping only `terraform_fmt`/`terraform_validate`/`packer_fmt`/`packer_validate` until HashiCorp binaries are installed locally).
