# Modern Cloud-Native Application Monorepo

This repository serves as a template and learning project for building a complete cloud-native application using modern DevOps practices and tools. It demonstrates how to structure a monorepo containing multiple application components with independent build cycles while maintaining deployment cohesion.

## Repository Structure

```bash
monorepo/
│
├── infra/                    # Base cloud infrastructure setup
│   ├── packer/               # Packer scripts for building images
│   │   ├── image-1/          # Packer scripts for building image-1
│   │   └── README.md         # Documentation for Packer usage
│   ├── terraform/            # Infrastructure-as-Code (Terraform scripts)
│   │   ├── modules/          # Reusable Terraform modules
│   │   ├── environments/     # Environment-specific configurations (dev/staging/prod)
│   │   └── main.tf           # Entry point for Terraform
│   └── README.md             # Documentation for infrastructure setup
│
├── cicd/                     # CI/CD configurations
│   ├── github-actions/       # GitHub Actions workflows
│   │   └── workflows/        # YAML files for workflows
│   ├── selective-build.sh    # Script for selective builds based on file changes
│   └── README.md             # Documentation for CI/CD setup
│
├── helm/                     # Helm chart for Kubernetes deployment
│   ├── Chart.yaml            # Helm chart metadata
│   ├── templates/            # Kubernetes YAML templates
│   ├── values.yaml           # Default configuration values
│   └── README.md             # Documentation for Helm usage
│
├── apps/                     # Application components
│   ├── component-1/          # Example application component
│   │   ├── src/              # Application source code
│   │   ├── Dockerfile        # Dockerfile for building the container
│   │   ├── tests/            # Unit and integration tests
│   │   ├── build.sh          # Custom build script
│   │   └── README.md         # Component-specific documentation
│   ├── component-2/          # Another application component
│   │   ├── src/              
│   │   ├── Dockerfile        
│   │   ├── tests/            
│   │   ├── build.sh          
│   │   └── README.md         
│   └── README.md             # General guidelines for application components
│
├── docs/                     # Project documentation
│   ├── architecture.md       # High-level architecture design
│   ├── dev-guide.md          # Developer guidelines
│   ├── contributing.md       # Contribution guidelines
│   └── README.md             # Overview of the monorepo
│
├── scripts/                  # Utility scripts
│   ├── setup.sh              # Script to set up local environment
│
└── README.md                 # Root-level documentation
```

## Getting Started

1. Clone the repository
2. Run `./scripts/setup.sh` to set up the local environment

> **Note on current vs. planned layout**: `infra/` (Terraform, Ansible, Packer), `scripts/`, `docs/`, `.beans/`, `.agents/`, and `.github/` are currently active. `apps/`, `helm/`, and `cicd/` are planned roadmap directories — follow [.agents/skills/onboard-domain/SKILL.md](.agents/skills/onboard-domain/SKILL.md) when introducing them.

## Agentic Development & Work Tracking

This repository is set up for structured, safe agentic software development:

- **Canonical agent instructions**: [AGENTS.md](AGENTS.md) and [infra/AGENTS.md](infra/AGENTS.md) (with thin adapters for Claude Code in [CLAUDE.md](CLAUDE.md) and GitHub Copilot in [.github/copilot-instructions.md](.github/copilot-instructions.md)).
- **Operating workflow & templates**: [ADR-0001: Agentic Development Workflow](docs/adr/0001-agentic-development-workflow.md) and [docs/README.md](docs/README.md) (spec-lite planning, ADRs, and live-infrastructure safety boundaries).
- **Work tracking with `beans`**: Milestones, epics, features, tasks, and bugs are tracked in `.beans/` via the `beans` CLI:
  ```bash
  beans prime             # Print agent instructions and CLI reference
  beans list --ready      # Show unblocked work ready to start
  beans tui               # Open interactive terminal UI
  beans roadmap           # Generate Markdown roadmap from milestones/epics
  beans check             # Validate .beans.yml and link integrity
  ```
