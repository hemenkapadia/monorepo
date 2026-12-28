# infra/ AGENTS.md

Domain-scoped instructions extending root [AGENTS.md](../AGENTS.md) for all work under `infra/` (OpenTofu/Terraform, Ansible, and Packer).

> **IaC CLI standard**: `infra/terraform/` standardizes on **OpenTofu (`tofu`)** as the CLI while retaining the `infra/terraform/` directory path and `tf-kvm` commit scope. `.terraform.lock.hcl` is tracked only in root environments (`infra/terraform/environments/`) and gitignored in reusable modules (`infra/terraform/modules/`).

## Non-Destructive Safety Boundary

This directory defines real homelab infrastructure (local/baremetal KVM virtualization and physical Raspberry Pi / baremetal hosts). **Never execute state-mutating or live host-modifying commands autonomously.**

### Allowed Autonomously
- Editing HCL, YAML, templates, inventories (example/structure changes), and documentation
- Static formatting, linting, and security validation:
  - `pre-commit run --all-files`
  - `tofu fmt -check`, `tofu validate`, `tflint`, `trivy`
  - `packer fmt -check`, `packer validate`
  - `ansible-lint --project-dir infra/ansible --config infra/ansible/.ansible-lint.yml`
- Read-only local dry-runs (when local environment supports it):
  - `tofu plan` in an already initialized human-selected workspace (Do not run `./terraform-org-deploy.sh` autonomously)
  - `ansible-playbook ... --check --diff`

### Prohibited Without Explicit Human Execution / Approval
- Do not run `./terraform-org-deploy.sh` autonomously; it selects or creates workspaces and runs `tofu apply`.
- `tofu apply`, `tofu destroy`, `tofu import`, or any `tofu state` (or `terraform`) mutation
- Live `ansible-playbook` runs (without `--check`) or `bootstrap/bootstrap-ansible-user.yml`
- Direct SSH commands that modify homelab nodes or hypervisors
- Rotating, generating, or editing real SSH keys in `~/.ssh/`

When an infrastructure change is ready for rollout, include the exact human-run command(s) and expected blast radius in the Pull Request description.

## Secrets, State & Inventory Hygiene

- Never commit Terraform state files (`*.tfstate`, `*.tfstate.*`, `terraform.tfstate.d/`), private keys, or environment-specific variable files containing real secrets (`*.tfvars`, except `*.tfvars.example`).
- Treat live host IPs, credentials, and SSH key paths in Ansible inventories carefully; prefer placeholders/examples for documentation and never expose private key material.

## Domain References

- Terraform workflow & workspaces: [terraform/README.md](terraform/README.md)
- Ansible homelab overview & bootstrap: [ansible/README.md](ansible/README.md)
- Packer templates: [packer/README.md](packer/README.md)
- Commit scopes: `tf-kvm`, `ansible`, `packer`
