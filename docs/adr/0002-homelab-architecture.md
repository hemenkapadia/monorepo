# ADR-0002: Homelab Infrastructure Architecture & Security Boundaries

- **Status**: Accepted
- **Date**: 2026-12-19
- **Related Bean ID**: `monorepo-pp5t` (design task: `monorepo-y0i7`)
- **Related Spec**: [Homelab Infrastructure Implementation Plan](../specs/2026-12-19-homelab-infrastructure-plan.md)
- **Related Issue**: `#7`

## Context

We are building a low-cost, self-managed homelab for personal infrastructure engineering, Kubernetes experimentation, local LLM inference, AI-agent security research, and application development—**not** production workloads or high availability.

Key hardware, network, and operational constraints:

- **Compute & storage**: Four Raspberry Pi 3 Model B+ nodes (`rpi-node1`..`rpi-node4`, ARM64 Cortex-A53, 1 GB RAM, DietPi 9.20.1 on Debian `trixie`, 32 GB USB OS storage, plus a 5 TB external USB drive on `rpi-node1`) and three Supermicro SYS-7038Ai servers (`dl12`, `dl14`, `dl15`; dual Xeon E5-2630 v4, 128–256 GB RAM, Ubuntu Server 24.04 LTS, local NVMe/HDD only—no NAS or shared storage; `dl12` and `dl14` each have 2 × GTX 1080 Ti 11 GB in Slots 3 [CPU 1] and 5 [CPU 2], while `dl15` has 1 × RTX 3060 12 GB in Slot 3 [CPU 1] only).
- **Power & uptime**: Single household 15 A circuit and no UPS. `dl12` is the primary usually-on Supermicro host; `dl14` and `dl15` run on demand.
- **Network**: Flat home LAN behind an eero 6+ router and unmanaged switches; no VLANs, no dedicated firewall appliance (no OPNsense), and no network hardware upgrades planned. Normal household devices must remain completely independent of homelab availability.
- **Public repository**: All infrastructure-as-code and docs live in a public GitHub monorepo, requiring strict separation of configuration from secrets, private keys, recovery material, and Terraform state.
- **Single operator**: One human administrator operating from `hemen-dell-3350` (Ubuntu Desktop 24.04), minimizing operational sprawl and maintenance burden.

## Decision

1. **Flat LAN with household isolation & homelab-scoped DNS (`hemen.home.arpa`)**:
   - Household devices continue using eero Wi-Fi and Cloudflare DNS directly; homelab nodes, VMs, and Kubernetes pods explicitly target **Blocky** on `rpi-node1` forwarding via DNS-over-TLS to Cloudflare Family (`1.1.1.3` / `1.0.0.3`). Do not deploy Unbound.
   - Ansible inventory is the single source of truth for hostnames, IP addresses, and custom DNS records; eero DHCP reservations remain manually managed.
   - Authoritative LAN subnet (`192.168.114.0/24`) allocation:
     - `192.168.114.11`–`.99`: Static physical hosts (`rpi-node1` = `.31`, `rpi-node2` = `.32`, `rpi-node3` = `.33`, `rpi-node4` = `.34`, `dl15` = `.35`, `dl14` = `.36`, `dl12` = `.37`).
     - `192.168.114.100`–`.191`: eero 6+ DHCP pool (household + dynamic clients).
     - `192.168.114.192`–`.223` (`/27`): Bridged KVM VM instances.
     - `192.168.114.224`–`.239` (`/28`): MetalLB L2 load balancer pools, split into disjoint `/30` sub-ranges per cluster (`dl12`: `.224–.227`, `dl14`: `.228–.231`, `dl15`: `.232–.235`, experimental clusters: `.236–.239`) to prevent L2 ARP collisions across clusters on the flat LAN.
   - Naming scheme: `<host>.hemen.home.arpa` (physical/RPi), `<vm>.<host>.hemen.home.arpa` (VMs), `k8s-<name>.<host>.hemen.home.arpa` (clusters).

2. **Intentional Raspberry Pi service allocation (measure before moving)**:
   - `rpi-node1`: Samba (5 TB external USB data drive kept separate from OS USB), Blocky DNS, `step-ca`, Node Exporter.
   - `rpi-node2`: Kanidm (read-only LDAP + OIDC + WebAuthn), Node Exporter.
   - `rpi-node3`: OpenBao (single-node integrated Raft, manual Shamir unseal), Node Exporter.
   - `rpi-node4`: Twingate Connector (planned deployment via Ansible playbook; resource-scoped remote access; no inbound public ports; no whole-LAN CIDR publishing), Node Exporter. The Twingate client on `hemen-dell-3350` is installed manually by the maintainer.
   - Do not redistribute services preemptively due to 1 GB RAM; collect Prometheus/Node Exporter measurements first and intervene only on documented bottlenecks.

3. **Two-tier PKI, selective identity, and tiered secrets custody**:
   - **PKI**: Offline Root CA retained on `hemen-dell-3350`; online Intermediate CA in `step-ca` on `rpi-node1` issuing short-lived (~90-day) internal TLS/ACME certificates, independent of Kanidm.
   - **Identity**: Kanidm on `rpi-node2` for centralized OIDC/LDAP where appropriate; do not force OIDC onto native SSH, Linux, or Samba authentication.
   - **Secrets (three distinct tiers)**:
     - *Human/interactive & recovery*: `gopass` + `age` on `hemen-dell-3350` (no Vaultwarden server at this stage).
     - *Version-controlled config & K8s secrets*: SOPS + `age` (private `age` keys never enter Git; high-impact long-lived archival secrets stay outside public Git history due to harvest-now-decrypt-later risk on non-post-quantum X25519).
     - *Dynamic/K8s secrets research*: OpenBao on `rpi-node3` with narrowly scoped policies and machine identities (never exposed to experimental AI agents).

4. **Clear IaC & configuration-management boundary**:
   - **Terraform** (`dmacvicar/libvirt` `0.9.x`, per-host environments for `dl12`, `dl14`, `dl15`) exclusively provisions KVM/libvirt VMs, volumes, networks, and cloud-init. VMs bridge to the LAN by default, except the AI-agent VM which uses an isolated libvirt NAT network.
   - **Ansible** (push mode from `hemen-dell-3350`) manages all OS baselines, native systemd services, upgrades, and lifecycle operations (`install`, `uninstall`, `enable`, `disable`) with data-preservation defaults and explicit approval gates for destructive actions.
   - **Binary & package installation policy**: Always prefer installing pinned Go single-binary services (e.g., Blocky, `step-ca`, OpenBao, Node Exporter, Prometheus, Grafana/Bifrost where distributed as single binaries) via a unified Ansible role/module that manages version-pinned, checksum-verified installation across target inventory hosts (`arm64`/`amd64`). Use the OS package manager (APT) when no single-binary distribution is available or when the distro package manager already ships the latest required version; avoid unnecessary Node.js dependencies.
   - **Repository layout**: Keep `docs/` and `scripts/` at the monorepo root (do not duplicate under `infra/`).

5. **Observability, GPU inference, Kubernetes, and isolated AI-agent boundaries**:
   - **Observability**: Start with Prometheus + Grafana on `dl12`, Node Exporter on all physical hosts and relevant VMs, and `nvidia-smi`/lightweight GPU metrics (validating before DCGM, especially on Pascal GTX 1080 Ti). Defer Loki, Alloy, Tempo, OpenTelemetry, Wazuh, and IDS until baseline metrics stabilize.
   - **GPU & LLM gateway**: Native Ubuntu GPU inference with `llama.cpp` as primary baseline (Ollama optional; vLLM/Strata evaluated only where justified). Account for Pascal (`SM 6.1`, GTX 1080 Ti) vs Ampere (`SM 8.6`, RTX 3060) architectural differences. Centralize OpenAI-compatible routing through **Bifrost** on `dl12` (`local-fast`, `local-reasoning`, `local-coder`, `local-moe`, `cloud-reasoning`).
   - **Kubernetes**: Ubuntu Server 24.04 + **k0s** (individual single-node `k0s` clusters planned on all three Supermicro hosts `dl12`, `dl14`, and `dl15`; OpenEBS LocalPV; default k0s networking without Calico/Cilium until justified; MetalLB using the disjoint `/30` sub-ranges of `192.168.114.224–239`; one ingress controller; `cert-manager` + `step-ca`; OpenBao integration). Separate 3-VM k0s + Rook/Ceph cluster and Talos deployments are explicitly scoped as learning experiments, not HA storage.
   - **Untrusted AI-agent sandbox**: Dedicated KVM/Firecracker VM on `dl15` attached only to an isolated libvirt NAT network with host-side `nftables` egress allowlists (Bifrost on `dl12`, approved tool broker, DNS/NTP, approved external APIs only). Zero host mounts, sockets, SSH-agent forwarding, LAN/household access, or secrets-control-plane credentials; verified by mandatory denial tests.
   - **Backups**: Occasional encrypted Restic backups of critical state only (Kanidm DB, OpenBao Raft snapshots, `step-ca` config/keys, Samba metadata, recovery keys, Terraform state, Twingate config) to `hemen-dell-3350`. The 5 TB Samba drive is primary data, not a backup.

## Consequences

### Positive

- **Zero household blast radius**: Homelab maintenance, reboots, or power-off of Supermicro servers never disrupts household Internet or DNS.
- **Minimal technology sprawl**: Consolidates on DietPi/Ubuntu, systemd, Terraform, Ansible, Blocky, `step-ca`, Kanidm, OpenBao, Prometheus/Grafana, k0s, `llama.cpp`, and Bifrost—avoiding premature HA, VLAN, NAS, or logging stacks.
- **Defense-in-depth without network hardware**: Host firewalls (`nftables`), resource-scoped Twingate, offline Root CA, tiered secrets custody, and an isolated NAT + brokered AI-agent VM enforce strict security boundaries on a flat LAN.
- **Evidence-driven capacity management**: Measuring actual 1 GB Raspberry Pi utilization prevents premature complexity while providing clear criteria for tuning or rebalancing.

### Trade-offs / Risks

- **No high availability or UPS**: Power loss or a host failure interrupts homelab services and risks unclean shutdowns of Raft/SQLite/USB disks. *Mitigation*: Tested Restic backup/restore procedures for critical state, conservative write tuning on USB OS drives, and explicit non-HA expectations.
- **1 GB RAM ceiling on Raspberry Pi 3B+**: Concurrent services on `rpi-node1` (Samba + Blocky + `step-ca` + Node Exporter) and Rust/Go daemons on `rpi-node2`/`rpi-node3` could hit memory pressure under spikes. *Mitigation*: Early Prometheus/Node Exporter monitoring, conservative cache/blocklist/BadgerDB/mlock tuning, and documented measurement thresholds before any service relocation.
- **Flat LAN lacks L2 segmentation**: Without VLANs, lateral movement relies on host firewalls and service authentication rather than router ACLs. *Mitigation*: Host-level `nftables`/`ufw` on every node, strict host-side NAT egress filtering for the untrusted AI-agent VM, and least-privilege service credentials.
- **Breaking Terraform provider upgrade (`0.8.x` -> `0.9.x`) & mixed GPU generations**: Existing dev KVM modules target `dmacvicar/libvirt` `~> 0.8.3`, and Pascal GPUs (`SM 6.1`) require different NVIDIA driver/CUDA settings than Ampere (`SM 8.6`). *Mitigation*: Dedicated Terraform `0.9.x` module refactor phase and per-architecture GPU driver/build matrices validated before inference rollout.
- **Public repository secret exposure risk**: Committing SOPS ciphertext carries long-term harvest-now-decrypt-later exposure against X25519 `age`. *Mitigation*: Enforce `scripts/check-sensitive-files.py` (extended for `age`/CA keys), keep high-impact long-lived keys offline in `gopass`/separate symmetric backups, and commit only appropriately scoped encrypted configs.

## Alternatives Considered

- **OPNsense firewall + managed VLAN switches**: Rejected due to cost, hardware churn, and risk of coupling household network stability to homelab infrastructure.
- **Redistributing RPi services onto Supermicro hosts immediately**: Rejected because `dl12`..`dl15` are constrained by the 15 A circuit and on-demand operation, whereas the 4 Pis provide low-power, always-on core services; changes will only follow empirical telemetry.
- **Replacing OpenBao with SOPS/`age` alone (or deploying Vaultwarden)**: Rejected because OpenBao is explicitly required for learning Vault-compatible dynamic secrets and Kubernetes integration, while `gopass`+`age` satisfies single-operator human password management without running another server.
- **Unbound for recursive DNS, Calico/Cilium for initial k0s CNI, or full Loki/Tempo/Wazuh stack on day one**: Rejected to minimize ongoing maintenance until core services and baseline metrics are stable.
- **Talos Linux as primary Kubernetes OS**: Retained only as a secondary learning experiment; Ubuntu Server 24.04 + k0s keeps OS management, Ansible tooling, and GPU/host debugging uniform.
