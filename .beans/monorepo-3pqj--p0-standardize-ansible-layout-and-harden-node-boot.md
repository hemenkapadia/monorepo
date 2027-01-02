---
# monorepo-3pqj
title: 'P0: Standardize Ansible layout and harden node bootstrap role/playbook'
status: completed
type: task
priority: high
tags:
    - homelab
    - ansible
created_at: 2027-01-02T07:36:09Z
updated_at: 2027-01-02T07:41:10Z
parent: monorepo-iszd
---

Design: docs/adr/0002-homelab-architecture.md, docs/specs/2026-12-19-homelab-infrastructure-plan.md

## Context
Standardize the `infra/ansible/` project layout before P1–P15 roles are authored, add `dl12` (`192.168.114.37`) to `inventories/homelab/hosts.yml` so all 4 RPi (DietPi v10.9.3) and 3 Supermicro (Ubuntu 24.04.5) hosts can be bootstrapped immediately, and replace the standalone `bootstrap/bootstrap-ansible-user.yml` with a hardened, verification-backed `bootstrap_ansible` role and `playbooks/bootstrap.yml`.

## Checklist
- [x] Move existing roles from `infra/ansible/playbooks/roles/` to `infra/ansible/roles/`, fix `ansible.cfg` (`[privilege_escalation]`, `[ssh_connection]` pipelining, clean paths), tighten `.ansible-lint.yml` (`profile: basic`), and ignore `infra/ansible/.ansible/`
- [x] Add `dl12` (`192.168.114.37`) and clean placeholder comments in `infra/ansible/inventories/homelab/hosts.yml`, and add `bootstrap_ansible_allowed_ips` in `group_vars/all.yml`
- [x] Create `infra/ansible/roles/bootstrap_ansible/` (defaults, OpenSSH/package checks, key option normalization, hardened user/home, atomic `visudo`-validated Jinja2 sudoers) and `infra/ansible/playbooks/bootstrap.yml` (with Play 2 SSH + passwordless sudo verification), and remove legacy `bootstrap/`
- [x] Update `infra/ansible/README.md`, `AGENTS.md`, `infra/AGENTS.md`, and Epic 1 bean references (`infra/ansible/roles/`, `playbooks/homelab-base.yml`)
- [x] Validate with `ansible-inventory`, `ansible-playbook --syntax-check`, `ansible-lint`, `yamllint`, key-normalization check, `beans check`, `check-sensitive-files.py`, `check-agent-docs.py`, and `pre-commit`


## Summary of Changes
- Relocated Ansible roles from `infra/ansible/playbooks/roles/` to `infra/ansible/roles/` and updated `ansible.cfg` (`roles_path`, `collections_path`, `[privilege_escalation]`, `[ssh_connection]` pipelining), `.ansible-lint.yml` (removed `warn_list: [all]`), and `.gitignore` (`infra/ansible/.ansible/`).
- Added `dl12` (`192.168.114.37`) and removed placeholder IP comments in `infra/ansible/inventories/homelab/hosts.yml`, and configured `bootstrap_ansible_allowed_ips: [192.168.114.16]` in `inventories/homelab/group_vars/all.yml`.
- Replaced legacy `infra/ansible/bootstrap/bootstrap-ansible-user.yml` with `infra/ansible/roles/bootstrap_ansible/` and `infra/ansible/playbooks/bootstrap.yml` featuring raw Python/`python3-apt` pre-checks, OpenSSH verification, `acl`/`sudo` package checks, declarative SSH `authorized_keys` restrictions (`from=`, `no-pty`, `no-agent-forwarding`, `no-X11-forwarding`, `no-port-forwarding`, `exclusive: true`), atomic `visudo -cf %s`-validated Jinja2 sudoers, and Play 2 SSH + passwordless `sudo -n` verification.
- Updated `infra/ansible/README.md`, `AGENTS.md`, `infra/AGENTS.md`, and Epic 1 beans (`monorepo-iszd`, `monorepo-5kd0`, `monorepo-5qvi`, `monorepo-n8jo`, `monorepo-6df7`, `monorepo-slm6`, `monorepo-8md0`).
- Verified with `ansible-inventory`, `ansible-playbook --syntax-check`, `ansible-lint`, `yamllint`, key-normalization/template assertions, `beans check`, `check-sensitive-files.py`, `check-agent-docs.py`, and `pre-commit run --all-files` (all passing).
