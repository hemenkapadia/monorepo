# Infrastructure Management using Ansible

This directory contains the Ansible configuration, roles, and playbooks used to manage the homelab infrastructure.

## High-Level Overview

The code in this directory manages:

**Static Infrastructure**
- 4 Raspberry Pi 3 Model B+ nodes (`rpi-node1`..`rpi-node4`) running DietPi v10.9.3 (Debian `trixie` ARM64)
- 3 Supermicro baremetal servers (`dl12`, `dl14`, `dl15`) running Ubuntu Server 24.04.5 LTS

**Dynamic Infrastructure**
- KVM-based virtual machines running on the Supermicro servers (bridged / isolated NAT networking)
- Local KVM-based development virtual machines

## Directory Layout

```text
infra/ansible/
├── ansible.cfg                 # Core Ansible settings, roles/collections paths, privilege escalation, SSH pipelining
├── .ansible-lint.yml           # Enforced ansible-lint configuration (profile: basic)
├── collections/
│   └── requirements.yml        # Required Ansible Galaxy collections (ansible.posix)
├── inventories/
│   └── homelab/
│       ├── group_vars/         # Shared & group variables (including bootstrap_ansible_allowed_ips)
│       └── hosts.yml           # Static homelab inventory (rpi, supermicro, dietpi, kvm_hosts)
├── playbooks/
│   ├── bootstrap.yml           # Day-0 ansible user bootstrap + connectivity/sudo verification
│   ├── homelab-base.yml        # Primary base infrastructure playbook
│   └── chezmoi.yml             # User dotfiles lifecycle playbook
└── roles/
    ├── base/                   # Baseline OS packages & host configuration
    ├── bootstrap_ansible/      # Hardened ansible service account, SSH restrictions & validated sudoers
    ├── chezmoi/                # Dotfiles install/apply/cleanup
    ├── kvm_domains/            # Dynamic KVM domain configuration
    └── kvm_host/               # Supermicro KVM/libvirt host setup
```

## Prerequisites

The control node is the primary workstation (`hemen-dell-3550`, `192.168.114.16`). Ansible runs locally in push mode against the managed hosts.

### 1. Managed Node Prerequisites

Each managed node must be bootstrapped with the dedicated `ansible` service user before running operational playbooks (see Section 5 below). For Day-0 bootstrapping, each freshly installed node only needs:

- OpenSSH server (`openssh-server`) running (do not use Dropbear on DietPi, as OpenSSH is required for SFTP and `authorized_keys` `from=` restrictions)
- An existing local user (`hemen`) with `sudo` capability and key-based SSH login configured

`python3`, `python3-apt`, `acl`, and `sudo` are checked and installed automatically by `playbooks/bootstrap.yml` (no `pip3` installation is required).

### 2. Install Ansible & Required Collections (on Control Node)

Follow the [official Ansible documentation](https://docs.ansible.com/projects/ansible/latest/installation_guide/installation_distros.html#installing-ansible-on-ubuntu) to install Ansible on Ubuntu 24.04, then install the required collections from `infra/ansible/`:

```bash
cd infra/ansible
ansible-galaxy collection install -r collections/requirements.yml
```

### 3. Create SSH Keys for the `ansible` User (on Control Node)

Generate a dedicated ED25519 SSH keypair on the control node if you have not already:

```bash
mkdir -p ~/.ssh/ansible
chmod 700 ~/.ssh/ansible
ssh-keygen -t ed25519 -f ~/.ssh/ansible/id_ed25519 -C "ansible@hemen-dell-3550-2026-01"
```

Keep `~/.ssh/ansible/id_ed25519.pub` as a standard public key without hand-edited inline options. The `bootstrap_ansible` role declaratively applies OpenSSH [authorized_keys restrictions](https://man.openbsd.org/OpenBSD-current/man8/sshd.8#AUTHORIZED_KEYS_FILE_FORMAT) using `bootstrap_ansible_allowed_ips` (configured in `inventories/homelab/group_vars/all.yml`) and `bootstrap_ansible_key_restrictions`:

- `from="<allowed IPs>"`: restricts SSH access for `ansible` to the listed control-node IP(s)
- `no-pty`: prevents interactive shell allocation
- `no-agent-forwarding`, `no-X11-forwarding`, `no-port-forwarding`: disables SSH forwarding channels
- `exclusive: true`: ensures no unmanaged keys remain in `/var/lib/ansible/.ssh/authorized_keys`

### 4. Verify the Ansible Inventory

The homelab inventory lives at `infra/ansible/inventories/homelab/hosts.yml`:

```yaml
all:
  children:
    supermicro:
      hosts:
        dl12:
          ansible_host: 192.168.114.37
        dl14:
          ansible_host: 192.168.114.36
        dl15:
          ansible_host: 192.168.114.35
    rpi:
      hosts:
        rpi-node1:
          ansible_host: 192.168.114.31
        rpi-node2:
          ansible_host: 192.168.114.32
        rpi-node3:
          ansible_host: 192.168.114.33
        rpi-node4:
          ansible_host: 192.168.114.34
```

### 5. Bootstrap the `ansible` User on Managed Nodes

Run `playbooks/bootstrap.yml` from `infra/ansible/`. Play 1 connects as `hemen` (using `bootstrap_connect_key`), validates OpenSSH, installs missing management packages (`python3-apt`, `acl`, `sudo`), creates the hardened `ansible` system user, installs the restricted SSH public key, and deploys an atomic `visudo`-validated `/etc/sudoers.d/90-ansible` file. Play 2 automatically reconnects as the `ansible` user using `~/.ssh/ansible/id_ed25519` and verifies SSH ping plus passwordless `sudo -n` to `root` and `hemen`.

Always test a single node with `--check --diff` first if desired, then bootstrap each group:

```bash
cd infra/ansible

# Bootstrap all 4 Raspberry Pi nodes (or limit to a single host, e.g. --limit rpi-node1)
ansible-playbook -i inventories/homelab/hosts.yml playbooks/bootstrap.yml \
  -e bootstrap_connect_key=~/.ssh/RPi/id_ed25519_hemen \
  --limit rpi \
  --ask-become-pass

# Bootstrap all 3 Supermicro nodes (dl12, dl14, dl15)
ansible-playbook -i inventories/homelab/hosts.yml playbooks/bootstrap.yml \
  -e bootstrap_connect_key=~/.ssh/supermicro/id_ed25519_hemen \
  --limit supermicro \
  --ask-become-pass
```

Verify connectivity across the full inventory afterward:

```bash
ansible -i inventories/homelab/hosts.yml all -m ansible.builtin.ping
```

To re-run `playbooks/bootstrap.yml` later (for example, after rotating keys or updating `bootstrap_ansible_allowed_ips` in `group_vars/all.yml`), connect directly with the existing `ansible` account (no `--ask-become-pass` required):

```bash
ansible-playbook -i inventories/homelab/hosts.yml playbooks/bootstrap.yml \
  -e bootstrap_connect_user=ansible \
  -e bootstrap_connect_key=~/.ssh/ansible/id_ed25519
```

### 6. Managing the Infrastructure

After bootstrapping the nodes with the `ansible` user, use the playbooks in `playbooks/` to configure and manage the homelab hosts.

`playbooks/homelab-base.yml` is the primary entrypoint for baseline infrastructure configuration. It applies `base` to all hosts and role-specific configurations (such as `kvm_host` for Supermicro servers):

```bash
ansible-playbook -i inventories/homelab/hosts.yml playbooks/homelab-base.yml
```

Target specific groups or individual nodes with `--limit`:

```bash
# Target only the Raspberry Pi cluster
ansible-playbook -i inventories/homelab/hosts.yml playbooks/homelab-base.yml --limit rpi

# Target only a specific Raspberry Pi node
ansible-playbook -i inventories/homelab/hosts.yml playbooks/homelab-base.yml --limit rpi-node1

# Target only the baremetal Supermicro servers
ansible-playbook -i inventories/homelab/hosts.yml playbooks/homelab-base.yml --limit supermicro
```

#### User Environment & Dotfiles (Chezmoi Playbook)

To set up your user environment across managed nodes, use `playbooks/chezmoi.yml`. This installs the `chezmoi` binary into `~/.local/bin` and initializes/applies your dotfiles repository:

```bash
ansible-playbook -i inventories/homelab/hosts.yml playbooks/chezmoi.yml
```

To remove `chezmoi`:

```bash
ansible-playbook -i inventories/homelab/hosts.yml playbooks/chezmoi.yml -e chezmoi_state=absent
```

Use `--limit` to target specific groups or nodes (for example, `--limit rpi-node1`).
