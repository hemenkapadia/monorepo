---
name: verify-pr-readiness
description: >-
  Use this skill before committing or opening a pull request to run all local
  quality, security, branch hygiene, commit convention, beans integrity,
  pre-commit, and static validation checks without creating the PR.
---

# Verify Pre-Commit & PR Readiness (`verify-pr-readiness`)

Stage 4 of the agentic workflow. Run every local verification gate and assemble a clean readiness report. **This skill validates readiness only — it does NOT push or create a Pull Request.**

## 1. Branch & Scope Hygiene

Verify you are on a feature/fix branch and no out-of-scope or stray files are modified:

```bash
git branch --show-current
git status -sb
git diff --stat main...HEAD
```

- Fail if current branch is `main`.
- Flag any modified or untracked files outside the active bean's scope (for example stray `.terraform.lock.hcl`, scratch directories, or unrelated edits) before staging.

## 2. Sensitive File & Secret Guard

Run the repository sensitive-file guard (also enforced automatically in [.pre-commit-config.yaml](../../../.pre-commit-config.yaml)):

```bash
python3 scripts/check-sensitive-files.py
```

Confirm zero `*.tfstate*`, real `*.tfvars`, `.env*`, `*.pem`, `*.key`, or SSH private keys are staged or committed.

## 3. Beans Completeness & Integrity Audit

1. Run integrity validation:
   ```bash
   beans check
   ```
2. Verify every bean touched on this branch:
   - Has zero unchecked `- [ ]` items before marking `completed`
   - Includes `## Summary of Changes` (or `## Reasons for Scrapping`)
   - Has its `.beans/` file staged/committed alongside the corresponding code/doc changes

## 4. Agent Docs, Skill Frontmatter & Relative Link Check

Validate all `.agents/skills/*/SKILL.md` frontmatters (lowercase kebab-case `name` matching directory + `description`) and relative Markdown links across agent/process docs:

```bash
python3 scripts/check-agent-docs.py
```

## 5. Run Pre-Commit Hooks & Domain Static Checks

Run the full pre-commit suite (includes `no-commit-to-branch`, YAML/JSON/TOML/XML checks, secret detectors, ShellCheck, Terraform, Packer, Ansible, `beans-check`, `block-sensitive-files`, `check-agent-docs`, and `jactionlint-system`):

```bash
pre-commit run --all-files
```

- If `pre-commit` is unavailable in the current shell, run the individual validators directly (YAML check, `beans check`, `scripts/check-sensitive-files.py`, `scripts/check-agent-docs.py`, `jactionlint`, and applicable domain linters) and explicitly report that `pre-commit` needs to be run locally.
- If `infra/` changed and local environment supports it, run **read-only** dry-runs (`terraform plan`, `ansible-playbook ... --check --diff`). Never run `apply`, `destroy`, or live playbooks.

## 6. Commit History Convention Check (`main..HEAD`)

Verify every commit on the branch matches `<type>(<scope>): <summary>` with allowed types (`feat`, `fix`, `refactor`, `test`, `docs`, `build`, `ops`, `chore`) and canonical scopes from [AGENTS.md](../../../AGENTS.md):

```bash
git log --oneline main..HEAD
```

## 7. Produce Readiness Report

Output a concise verification summary containing:
- Pass/fail table of every check run
- Linked `monorepo-xxxx` Bean ID(s) and optional Spec/ADR/GitHub Issue references
- Confirmation no live infrastructure or state was mutated and no secrets are included
- Any exact post-merge commands the human operator must run manually

Once all checks pass and changes are committed cleanly, proceed to [create-pr](../create-pr/SKILL.md).
