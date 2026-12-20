# Spec: Homelab Infrastructure Architecture & Phased Implementation Plan

- **Bean ID**: `monorepo-pp5t` (design task: `monorepo-y0i7`)
- **Status**: Approved
- **Date**: 2026-12-19
- **Affected Domains**: `infra/ansible`, `infra/terraform`, `infra/packer`, `scripts`, `docs`
- **Related Issue / ADR**: `#7` / [ADR-0002: Homelab Infrastructure Architecture & Security Boundaries](../adr/0002-homelab-architecture.md)

## Context & Problem Statement

The monorepo currently contains initial scaffolding for Ansible ([infra/ansible/README.md](../../infra/ansible/README.md)) and Terraform KVM provisioning ([infra/terraform/README.md](../../infra/terraform/README.md)), plus the agentic development workflow ([ADR-0001](../adr/0001-agentic-development-workflow.md)). We now need a cohesive, dependency-ordered implementation plan to stand up the complete personal homelab across 4 Raspberry Pi 3B+ nodes (`rpi-node1`..`rpi-node4`, DietPi 9.20.1 / Debian `trixie` ARM64) and 3 Supermicro SYS-7038Ai servers (`dl12`, `dl14`, `dl15`, Ubuntu Server 24.04 LTS), governed by `hemen-dell-3350` without exposing secrets in this public repository or coupling household Internet availability to the homelab.

This spec captures the technical feasibility assessment, authoritative network plan, ARM64/Debian `trixie`/hardware constraints, security boundaries, dependency-corrected implementation roadmap, modular Terraform/Ansible breakdown, and verification/rollback gates required before breaking implementation phases into individual GitHub issues and `beans` tasks.

## Goals

- Automate physical host baselines, core services, and lifecycle management (`install`, `uninstall`, `enable`, `disable`, data-preserving defaults) with idempotent Ansible roles.
- Standardize repeatable KVM/libvirt VM provisioning across `dl12`, `dl14`, and `dl15` using Terraform (`dmacvicar/libvirt` `0.9.x`).
- Deliver centralized internal DNS (`hemen.home.arpa` via Blocky), two-tier PKI (offline Root CA + `step-ca`), identity (Kanidm), tiered secrets (`gopass`/`age`, `SOPS`/`age`, single-node OpenBao), resource-scoped remote access (Twingate), and baseline observability (Prometheus + Grafana + GPU telemetry).
- Enable native Ubuntu GPU LLM inference (`llama.cpp`, optional Ollama, central Bifrost gateway on `dl12`), Kubernetes experimentation (individual single-node Ubuntu + k0s clusters across `dl12`, `dl14`, and `dl15` with OpenEBS, disjoint MetalLB pools, `cert-manager`, and OpenBao; plus separate 3-VM Rook/Ceph and Talos learning clusters), and a strictly isolated AI-agent execution sandbox on `dl15`.
- Establish tested encrypted Restic backup/restore procedures for critical state to `hemen-dell-3350`.

## Non-Goals

- High availability, multi-node Raft/DB clustering, UPS integration, NAS/shared storage, or production SLAs.
- Network hardware upgrades, VLANs, OPNsense/firewall appliances, or routing household devices through homelab DNS.
- Unbound DNS, Vaultwarden server, or premature centralized logging/tracing/IDS stacks (Loki, Alloy, OpenTelemetry, Tempo, Wazuh) before metrics baselines stabilize.
- Autonomous execution of live infrastructure mutations by AI agents (all live runs follow [infra/AGENTS.md](../../infra/AGENTS.md)).

## Proposed Approach

### 1. Feasibility Assessment & Existing Repository Gaps

The target architecture in [ADR-0002](../adr/0002-homelab-architecture.md) is technically feasible without adding new hardware or products, subject to five concrete findings against the current repository:

1. **Inventory drift**: `infra/ansible/inventories/homelab/hosts.yml` currently omits `dl12` (`192.168.114.37`, the primary usually-on Supermicro host). `P1` will add `dl12` and standardize authoritative inventory metadata (`192.168.114.31–37`) and DNS variables.
2. **Terraform `dmacvicar/libvirt` `0.8.x` -> `0.9.x` breaking upgrade**: `infra/terraform/environments/dev/kvm/versions.tf` currently pins `~> 0.8.3`. Provider `0.9.x` introduces breaking schema changes; modules under `infra/terraform/modules/kvm/` (`domain`, `volume`, `network`, `storage`, `cluster`, plus new `cloud_init`) must be refactored and validated for `0.9.x` before VM-based workloads begin.
3. **Monorepo path alignment (confirmed)**: Keep existing top-level `docs/` and `scripts/` plus `infra/ansible/inventories/homelab/` rather than duplicating `infra/docs/` or `infra/scripts/`. Extend `infra/terraform/environments/` with per-host KVM directories (`dl12`, `dl14`, `dl15`) and `*.tfvars.example` templates.
4. **Mixed GPU architectures & 15 A power envelope**: Confirmed hardware topology—`dl12` and `dl14` each carry `2 × GTX 1080 Ti 11 GB` (Pascal, `SM 6.1`) in Slot 3 (CPU 1) and Slot 5 (CPU 2); `dl15` carries `1 × RTX 3060 12 GB` (Ampere, `SM 8.6`) in Slot 3 (CPU 1) only.
   - *Driver constraint*: NVIDIA's `nvidia-open` kernel module does **not** support Pascal; `dl12`/`dl14` must use a proprietary NVIDIA driver branch compatible with Ubuntu 24.04 and Pascal, while `dl15` supports modern Ampere branches.
   - *Build & telemetry constraint*: Compile `llama.cpp` with per-host `CMAKE_CUDA_ARCHITECTURES` (`61` vs `86`); NVIDIA DCGM does not support consumer GTX 1080 Ti cards, validating the decision to start with `nvidia-smi` / lightweight Prometheus exporters.
   - *Power constraint*: Dual Xeon + 2× GTX 1080 Ti can draw ~600–850 W under load; enforce documented `nvidia-smi -pl` caps and avoid simultaneous full-load runs across all three Supermicro servers on a 15 A (~1,440 W continuous) circuit.
5. **Sensitive-file guard expansion**: Extend `scripts/check-sensitive-files.py` and `.gitignore` during the Secrets phase to block `age` private keys (`*.agekey`, `keys.txt`), CA private keys (`*.p12`, `*.pfx`, `*ca_key*`), and plaintext secret staging files, while permitting verified SOPS-encrypted files (`*.sops.yaml` / `*.sops.yml`).

### 1.1 Authoritative Network & IP Allocation (`192.168.114.0/24`)

| Range | CIDR / Size | Purpose & Assignments |
| :--- | :--- | :--- |
| `192.168.114.11` – `.99` | 89 IPs | Static physical hosts: `rpi-node1` (`.31`), `rpi-node2` (`.32`), `rpi-node3` (`.33`), `rpi-node4` (`.34`), `dl15` (`.35`), `dl14` (`.36`), `dl12` (`.37`) |
| `192.168.114.100` – `.191` | 92 IPs | eero 6+ DHCP pool (household devices & dynamic clients) |
| `192.168.114.192` – `.223` | `/27` (32 IPs) | Bridged KVM VM instances across Supermicro hosts |
| `192.168.114.224` – `.239` | `/28` (16 IPs) | MetalLB L2 load balancer pools, split into disjoint `/30` sub-ranges to prevent ARP collisions across concurrent clusters: `dl12` (`.224–.227`), `dl14` (`.228–.231`), `dl15` (`.232–.235`), experimental 3-VM/Talos labs (`.236–.239`) |

### 2. ARM64 (Debian `trixie`) Compatibility, Binary Policy & RPi 1 GB Measurement Plan

**Unified Binary & Package Installation Policy**:
- Always prefer installing pinned Go single-binary services via a **unified Ansible role/module** (`go_binary_install`) that handles version-pinned, checksum-verified downloads, architecture detection (`arm64`/`amd64`), atomic placement, and systemd integration across defined inventory hosts.
- Fall back to the OS package manager (APT) only when no single-binary release exists (e.g., Samba, Kanidm, Twingate Connector) or when the distro package manager already ships the latest required version.

All assigned Raspberry Pi services support Linux `arm64`/`aarch64` on DietPi 9.20.1 (Debian `trixie` / Debian 13) without emulation:

| Node | Assigned Services | Packaging Strategy (ARM64 / Debian `trixie`) | Expected Baseline RSS | Tuning & Bottleneck Guardrails |
| :--- | :--- | :--- | :--- | :--- |
| `rpi-node1` (`192.168.114.31`) | Samba, Blocky DNS, `step-ca`, Node Exporter | Blocky, `step-ca`, and Node Exporter via unified `go_binary_install` Ansible module (pinned `linux_arm64` Go binaries, codename-independent); Samba via Debian `trixie` APT | ~150–300 MB | Conservative Blocky blocklist & bounded query-log retention; `step-ca` BadgerDB `FileIO` mode if RSS grows; 5 TB USB mounted via `UUID=`/`PARTUUID=` with `nofail,noatime`, isolated from 32 GB OS USB; watch shared USB 2.0/Ethernet I/O wait |
| `rpi-node2` (`192.168.114.32`) | Kanidm, Node Exporter | Kanidm (`kanidmd` + `kanidm` CLI) via APT (verify Debian `trixie` `arm64` OpenSUSE OBS repo availability during `P1`; document container/binary fallback if upstream `trixie` packaging lags); Node Exporter via `go_binary_install` | ~80–180 MB | Hard dependency on Blocky DNS + `step-ca` TLS certs before service start; conservative SQLite/ARC cache sizing |
| `rpi-node3` (`192.168.114.33`) | OpenBao, Node Exporter | OpenBao and Node Exporter via unified `go_binary_install` Ansible module (pinned `linux_arm64` Go binaries, codename-independent) | ~120–270 MB | Hard dependency on `step-ca` TLS certs; single-node Raft, manual Shamir unseal, `disable_mlock = true` to avoid OOM pressure on 1 GB RAM; monitor USB fsync latency |
| `rpi-node4` (`192.168.114.34`) | Twingate Connector (planned via Ansible), Node Exporter | `twingate-connector` via official `arm64` Debian APT/systemd package (verify `trixie` repo compatibility in `P1`, avoiding Docker RAM overhead on 1 GB); Node Exporter via `go_binary_install`. Twingate client on `hemen-dell-3350` is installed manually. | ~70–150 MB | Single-user resource-scoped routes only; verify CPU/RAM under active SSH/HTTPS tunnel |

**Empirical Acceptance & Rebalancing Criteria** (do not relocate services unless breached):
- Sustained available RAM `< 15%` (or RSS + page cache pressure causing active swap thrashing > 50 pages/sec over 15 minutes), OR
- Sustained 5-minute load average `> 3.5` or USB I/O wait `> 25%` causing DNS/TLS timeouts (`> 100 ms` p95 DNS latency) or Raft leader-election warnings.
- Any observed breach must be documented with Prometheus graphs before proposing the smallest corrective adjustment (config tuning first; service move only if tuning is insufficient).

### 3. Security Boundaries, Trust Zones & Network Flows

Without VLANs or an edge firewall appliance, boundaries are enforced via host firewalls (`nftables`), service authentication, and libvirt NAT isolation:

```text
[Household LAN Devices] ──▶ eero 6+ ──▶ Cloudflare DNS (zero homelab dependency)

[Admin Control: hemen-dell-3350]
  │  (Holds offline Root CA, gopass, age keys, SSH keys, Restic backups, Twingate client)
  ├── SSH (restricted ansible user) ──▶ All RPi & Supermicro hosts
  ├── Twingate (resource-scoped) ────▶ rpi-node4 Connector ──▶ Approved SSH / Web UIs only
  └── LAN HTTPS/API ─────────────────▶ Grafana/Bifrost (dl12), Kanidm (rpi-node2), OpenBao (rpi-node3)

[Homelab Hosts / Bridged VMs / k0s Pods]
  ├── UDP/TCP 53 ────────────────────▶ Blocky DNS (rpi-node1) ──DoT 853──▶ 1.1.1.3 / 1.0.0.3
  ├── TCP 443/ACME ──────────────────▶ step-ca (rpi-node1)
  ├── TCP 443/636 (selected apps) ───▶ Kanidm (rpi-node2)
  ├── TCP 8200 (scoped K8s/clients) ─▶ OpenBao (rpi-node3)
  └── Metrics scrape (from dl12) ────▶ Node Exporter / Blocky / GPU exporters (restricted to dl12 IP)

[Untrusted AI-Agent Sandbox VM on dl15 (Isolated libvirt NAT Subnet)]
  ├── ALLOW (host-side nftables) ────▶ Bifrost API (dl12), Approved Tool Broker, DNS/NTP, Approved External APIs
  └── DENY  (default drop) ──────────▶ Household LAN, RFC1918 hosts, OpenBao, Samba, K8s APIs, host SSH/mgmt
```

**Secret-Handling Rules**:
- Public GitHub never receives plaintext secrets, SSH/CA/`age` private keys, recovery shares, or Terraform state.
- SOPS + `age` encrypts only operational config secrets with acceptable confidentiality lifetime; high-impact long-lived keys (Root CA, Shamir shares, master recovery keys) stay offline on `hemen-dell-3350` in `gopass` and separate high-entropy symmetric archival backups.
- Ansible decrypts per-host secrets transiently in memory/restricted temp files (`0600`), never logs secret values (`no_log: true`), and strips secrets from CLI arguments and Terraform state.

### 4. Dependency-Corrected Implementation Sequence

Compared to the initial draft sequence, three dependency adjustments improve safety and observability without changing any architecture choice:
1. **Promote Secrets Workflows (`gopass`/`age`/`SOPS` + repo guards) to Phase 3** — before Twingate, `step-ca`, Kanidm, and OpenBao so every generated credential/key has an approved custody path from day one.
2. **Allow Monitoring Baseline (Prometheus + Grafana on `dl12`) immediately after DNS + PKI** — running in parallel with Kanidm/OpenBao so Raspberry Pi RAM/swap/CPU metrics are recorded *as* core services come online.
3. **Add an explicit Backup & Recovery Baseline stage** after Core Platform (PKI, Identity, OpenBao, Samba) and before higher compute/cluster tiers.

```mermaid
flowchart TD
  P1["P1: Inventory & Discovery"] --> P2["P2: OS Baseline, Firewall & Node Exporter"]
  P2 --> P3["P3: Secrets Custody (gopass, age, SOPS & Repo Guards)"]
  P2 --> P4["P4: Blocky DNS & Samba Hardening (rpi-node1)"]
  P3 --> P5["P5: Remote Access (Twingate on rpi-node4)"]
  P4 --> P5
  P3 --> P6["P6: Two-Tier PKI (Offline Root + step-ca)"]
  P4 --> P6
  P6 --> P7["P7: Monitoring Baseline (Prometheus/Grafana on dl12)"]
  P6 --> P8["P8: Identity (Kanidm on rpi-node2)"]
  P6 --> P9["P9: OpenBao (rpi-node3)"]
  P7 --> P10["P10: Backup & Recovery Drills (Restic -> laptop)"]
  P8 --> P10
  P9 --> P10
  P2 --> P11["P11: Virtualization (libvirt + Terraform 0.9.x)"]
  P4 --> P11
  P7 --> P12["P12: GPU Inference (llama.cpp) & Bifrost (dl12)"]
  P6 --> P12
  P9 --> P13["P13: Primary Kubernetes (Single-node k0s)"]
  P11 --> P13
  P10 --> P13
  P13 --> P14["P14: Experimental Clusters (3-VM Rook/Ceph & Talos)"]
  P11 --> P15["P15: Isolated AI-Agent Sandbox & Broker (dl15)"]
  P12 --> P15
  P13 --> P16["P16: Advanced Observability (Deferred)"]
  P15 --> P16
```

### 5. Modular Backlog Breakdown (Ansible Roles, Terraform Modules & Scripts)

| Phase | Target Modules / Roles / Scripts | Key Pre-Deploy & Post-Deploy Acceptance Checks |
| :--- | :--- | :--- |
| **P1: Inventory & Discovery** | `infra/ansible/inventories/homelab/hosts.yml` (add `dl12` `192.168.114.37`, authoritative IPs `.31–.37`, DNS vars), `scripts/validation/inventory-check.sh` | Verify SSH reachability, Debian `trixie` APT repo availability (Kanidm OBS, Twingate), RAM/disks, 5 TB USB `UUID`/filesystem/shares on `rpi-node1`, GPU PCIe slots |
| **P2: OS Baseline & Binary Installer** | Ansible roles/modules: `base`, `go_binary_install` (unified version-pinned Go binary installer for `arm64`/`amd64`), `host_firewall` (`nftables`), `node_exporter`, `timesync` | `ansible-lint`, `--check --diff`; post-deploy verify SSH hardening, NTP sync, firewall default-deny + allowed ports, `go_binary_install` checksum/version idempotency, `:9100/metrics` reachable only from `dl12` |
| **P3: Secrets Custody** | `docs/security/secrets-policy.md`, `.sops.yaml`, `scripts/check-sensitive-files.py` (extend for `age`/CA keys) | Verify `gopass`/`age`/`sops` round-trip encryption on laptop; negative test confirming `check-sensitive-files.py` blocks fake `*.agekey` and `*.key` |
| **P4: DNS & Samba** | Ansible roles: `blocky`, `samba` (data-preserving mount + share ACLs) | Verify Blocky DoT to `1.1.1.3`/`1.0.0.3`, inventory-generated `*.hemen.home.arpa` A/PTR records, restricted metrics endpoint, household device unaffected; verify 5 TB USB mounts by `UUID` with existing files intact |
| **P5: Remote Access** | Ansible role: `twingate_connector` (`rpi-node4`; newly provisioned via Ansible, while `hemen-dell-3350` client is installed manually) | Verify zero inbound router ports, resource-scoped access from `hemen-dell-3350` only, blocked access to unexposed LAN IPs, Pi RAM/CPU baseline |
| **P6: Two-Tier PKI** | Offline Root CA runbook (`docs/security/pki-runbook.md`), Ansible role: `step_ca` (`rpi-node1`), `ca_trust` (all homelab hosts) | Verify Root CA private key exists only offline; `step-ca` issues 90-day ACME cert for test host; all homelab hosts trust internal Root CA |
| **P7: Monitoring Baseline** | Ansible roles: `prometheus`, `grafana`, `gpu_exporter` (`nvidia-smi` collector) on `dl12` | Verify all 4 Pis + Supermicro hosts + Blocky metrics scrape cleanly; dashboards render Pi RAM/swap, disk health, DNS, and host load |
| **P8: Identity** | Ansible role: `kanidm` (`rpi-node2`) | Verify TLS via `step-ca`, read-only LDAP bind, OIDC test login, initial 4 groups & 4 users, WebAuthn registration, Pi RAM/swap within thresholds |
| **P9: OpenBao** | Ansible role: `openbao` (`rpi-node3`) | Verify TLS via `step-ca`, Raft initialization, manual Shamir unseal, `kv/{infrastructure,kubernetes,applications,ai}/` policy isolation, Raft snapshot + test restore |
| **P10: Backup & Recovery** | Ansible role/script: `restic_backup`, `docs/disaster-recovery/restore-runbook.md` | Encrypted backup to `hemen-dell-3350` succeeds; execute non-destructive restore drill verifying Kanidm DB, OpenBao Raft snapshot, and `step-ca` config integrity |
| **P11: Virtualization** | Terraform `dmacvicar/libvirt` `0.9.x` modules (`domain`, `volume`, `network`, `storage`, `cloud_init`, `cluster`), per-host `infra/terraform/environments/dev/{dl12,dl14,dl15}/kvm/`, Ansible role `kvm_host` | `terraform fmt/validate`, `tflint`, `trivy`, `terraform plan`; provision & destroy a disposable test Ubuntu VM on bridged LAN and verify cloud-init + DNS |
| **P12: GPU & Bifrost** | Ansible roles: `nvidia_gpu` (Pascal vs Ampere vars + power limits), `llama_cpp`, `ollama` (optional), `bifrost` (`dl12`) | Verify `nvidia-smi` + GPU Grafana dashboard, benchmark `llama.cpp` per GPU arch, verify Bifrost OpenAI-compatible aliases (`local-*`, `cloud-reasoning`) |
| **P13: Primary Kubernetes** | Ansible roles: `k0s_cluster` (individual single-node `k0s` clusters on `dl12`, `dl14`, and `dl15`), `k8s_platform` (OpenEBS LocalPV, MetalLB with disjoint `/30` pools, ingress, `cert-manager` + `step-ca`, OpenBao auth/CSI) | Verify node Ready on each cluster, PVC provisioning, MetalLB IPs assigned within each host's disjoint `/30` sub-pool (`dl12`: `.224–.227`, `dl14`: `.228–.231`, `dl15`: `.232–.235`), automatic `step-ca` TLS cert via `cert-manager`, pod secret retrieval from OpenBao |
| **P14: Experimental Clusters** | Terraform 3-VM topology + virtual OSD disks; Ansible roles: `k0s_ceph_lab`, `talos_lab` | Verify Ceph health in 3-VM learning cluster; document teardown procedure so resources can be reclaimed |
| **P15: AI-Agent Sandbox** | Terraform isolated NAT VM (`dl15`), Ansible roles: `agent_sandbox_firewall` (host `nftables`), `agent_tool_broker`, `scripts/validation/test-agent-isolation.sh` | Mandatory denial suite proving blocked access to host files, SSH/private keys, Samba, OpenBao, K8s APIs, household LAN, and unapproved egress; allowlisted Bifrost + broker calls succeed with audit logs |
| **P16: Advanced Observability** | Deferred (separate spec once P1–P15 baselines are stable) | Triggered only after operational baseline review |

## Safety, Secrets & Rollback Considerations

- **Non-destructive agent boundary**: Per [infra/AGENTS.md](../../infra/AGENTS.md), AI agents only edit code/docs, run static validators (`pre-commit`, `ansible-lint`, `terraform validate`, `tflint`, `trivy`, `shellcheck`), and run read-only dry-runs (`terraform plan`, `ansible-playbook --check --diff`). Human executes all live applies and rollouts.
- **Explicit destructive operations requiring human approval**:
  - Any `terraform destroy` or VM/volume deletion, disk partitioning/formatting (especially near `rpi-node1`'s 5 TB USB drive or Supermicro NVMe/HDDs).
  - Re-initializing or wiping `step-ca` CA state, Kanidm SQLite DB, or OpenBao Raft storage.
  - Modifying host `nftables` SSH rules without a timed rollback safeguard (`at`/systemd rollback timer) that prevents lockout.
  - Running Ansible role `uninstall` with explicit purge flags (default `uninstall` preserves persistent data directories).
- **Rollback strategy**:
  - *Ansible services*: Pin package/binary versions in `group_vars`; take pre-upgrade Restic snapshot of service state; revert git commit and re-run role to restore prior config while preserving data volumes.
  - *Firewall changes*: Apply `nftables` rules with a safety rollback timer or verified out-of-band console check before committing persistently.
  - *Terraform VMs*: Separate per-host workspaces/state files so a failed change on `dl15` cannot impact `dl12`; keep pre-change state backups encrypted offline.
  - *Household network safety*: Because household devices never depend on Blocky or homelab services, rolling back any homelab host has zero impact on household Internet.

## Confirmed Decisions & `P1` Discovery Items

- **Authoritative IP plan (`192.168.114.0/24`)**: Confirmed static host range `.11–.99` (including `dl12` = `192.168.114.37` alongside `rpi-node1..4` `.31–.34`, `dl15` `.35`, `dl14` `.36`), eero DHCP `.100–.191`, bridged KVM VMs `.192–.223`, and MetalLB `.224–.239` split into disjoint `/30` per-cluster sub-ranges (`dl12`: `.224–.227`, `dl14`: `.228–.231`, `dl15`: `.232–.235`, lab: `.236–.239`).
- **DietPi OS & binary policy**: Confirmed Debian `trixie` (`arm64`) on `rpi-node1..4`. Go single-binary services will be installed via a unified version-pinned Ansible module (`go_binary_install`), falling back to APT when no single binary exists or APT ships the latest version.
- **Twingate**: `rpi-node4` does not yet run Twingate Connector; provisioning it is a planned Ansible task (`P5`), while the Twingate client on `hemen-dell-3350` is installed manually.
- **Kubernetes & GPU hardware**: Individual single-node `k0s` clusters are planned on all three Supermicro hosts (`dl12`, `dl14`, `dl15`). Confirmed `dl12`/`dl14` each carry 2 × GTX 1080 Ti (Slots 3 & 5) and `dl15` carries 1 × RTX 3060 (Slot 3 only).
- **Repository layout & issue tracking**: Keep top-level `docs/` and `scripts/`. Track this design finalization under one umbrella Milestone GitHub issue, followed later by individual GitHub issues and `beans` tickets for each implementation phase/task.
- **`P1` Discovery item (non-blocking for design)**: Capture the 5 TB external USB drive's `UUID`/`PARTUUID`, filesystem type, current mount point, and existing Samba share paths directly from `rpi-node1` before authoring the `samba` role so existing data is preserved.

## Acceptance & Verification Criteria

- [x] [ADR-0002](../adr/0002-homelab-architecture.md) and this Spec reviewed and approved by the maintainer (status updated to `Accepted` / `Approved`).
- [x] Blocking design questions resolved and recorded in the Spec/ADR.
- [x] Confirmed umbrella Milestone GitHub issue created via `gh issue create` linking both `docs/adr/0002-homelab-architecture.md` and `docs/specs/2026-12-19-homelab-infrastructure-plan.md`, with issue number (`#7`) backfilled in both headers.
- [x] `python3 scripts/check-agent-docs.py`, `python3 scripts/check-sensitive-files.py`, `beans check`, and targeted `pre-commit run --files ...` pass cleanly.
- [x] Ready to break individual implementation phases (`P1`–`P15`) into follow-up GitHub issues and `beans` tickets via `intake-github-issue` (phased epics seeded under `monorepo-pp5t`: `monorepo-iszd`, `monorepo-meaa`, `monorepo-fp9b`, `monorepo-xjjw`, and validation task `monorepo-e8xa`).
