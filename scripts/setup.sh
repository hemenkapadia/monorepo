#!/bin/bash

# Uncomment to debug
# set -x

# Exit on error
set -euo pipefail

# Exit if OS is not Ubuntu 24.04
if [ "$(lsb_release -rs)" != "24.04" ]; then
  echo "Error: This script is only for Ubuntu 24.04."
  exit 1
fi

echo "Installing pre-commit hooks and local developer tools..."

mkdir -p "${HOME}/.local/bin"

# Check if pipx is installed
if ! command -v pipx &> /dev/null; then
  echo "pipx is not installed. Installing pipx..."
  sudo apt-get update
  sudo apt-get install -y python3-full python3-venv pipx direnv curl git build-essential unzip
fi

# Install pre-commit and core Python hooks via pipx
pipx install pre-commit || pipx upgrade pre-commit
pipx install shellcheck-py || pipx upgrade shellcheck-py
pipx install conventional-pre-commit || pipx upgrade conventional-pre-commit
pipx install uv || pipx upgrade uv

# Initialize pre-commit
if [ -f ".pre-commit-config.yaml" ]; then
  pre-commit install
  echo "Pre-commit hooks installed successfully!"
else
  echo "Error: .pre-commit-config.yaml not found. Please create one first."
  exit 1
fi

# Ensure $HOME/.local/bin and $HOME/go/bin are in PATH
ensure_path_entry() {
  local dir="$1"
  local export_line="$2"
  if [[ ":$PATH:" != *":${dir}:"* ]]; then
    export PATH="${dir}:$PATH"
    if [ -f "$HOME/.bashrc" ] && ! grep -Fq "${export_line}" "$HOME/.bashrc"; then
      echo "${export_line}" >> "$HOME/.bashrc"
    fi
    if [ -f "$HOME/.zshrc" ] && ! grep -Fq "${export_line}" "$HOME/.zshrc"; then
      echo "${export_line}" >> "$HOME/.zshrc"
    fi
  fi
}

# shellcheck disable=SC2016
ensure_path_entry "$HOME/.local/bin" 'export PATH="$HOME/.local/bin:$PATH"'
# shellcheck disable=SC2016
ensure_path_entry "$HOME/go/bin" 'export PATH="$HOME/go/bin:$PATH"'

# Python CLI tools for Zed & local linting (managed via uv tool)
if command -v uv &> /dev/null; then
  for py_tool in ruff yamllint ansible-lint; do
    if ! command -v "${py_tool}" &> /dev/null; then
      echo "Installing ${py_tool} via uv tool..."
      uv tool install "${py_tool}"
    fi
  done
fi

# Go CLI tools for Zed & local linting (gopls, golangci-lint)
if command -v go &> /dev/null; then
  if ! command -v gopls &> /dev/null; then
    echo "Installing gopls via go install..."
    go install golang.org/x/tools/gopls@latest
  fi
  if ! command -v golangci-lint &> /dev/null; then
    echo "Installing golangci-lint via go install..."
    go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest
  fi
fi

# Add standalone binaries needed for Zed formatters, Terraform/Packer, security & agentic hooks
# jq
if ! command -v jq &> /dev/null; then
  echo "jq is not installed. Installing jq..."
  download_url=$(curl -sSf https://api.github.com/repos/jqlang/jq/releases/latest | grep -o -E -m 1 "https://.+?-linux-amd64")
  curl -sSfL "${download_url}" -o "${HOME}/.local/bin/jq"
  chmod u+x "${HOME}/.local/bin/jq"
  unset download_url
fi

# shfmt
if ! command -v shfmt &> /dev/null; then
  echo "shfmt is not installed. Installing shfmt..."
  download_url="$(curl -sSf https://api.github.com/repos/mvdan/sh/releases/latest | grep -o -E -m 1 "https://.+?/shfmt_v.+?_linux_amd64")"
  curl -sSfL "${download_url}" -o "${HOME}/.local/bin/shfmt"
  chmod u+x "${HOME}/.local/bin/shfmt"
  unset download_url
fi

# gitleaks
if ! command -v gitleaks &> /dev/null; then
  echo "gitleaks is not installed. Installing gitleaks..."
  download_url="$(curl -sSf https://api.github.com/repos/gitleaks/gitleaks/releases/latest | grep -o -E -m 1 "https://.+?/gitleaks_.+?_linux_x64\.tar\.gz")"
  curl -sSfL "${download_url}" -o gitleaks.tar.gz
  tar -xzf gitleaks.tar.gz gitleaks
  rm -f gitleaks.tar.gz
  mv gitleaks "${HOME}/.local/bin/"
  unset download_url
fi

# taplo (TOML formatter & linter)
if ! command -v taplo &> /dev/null; then
  echo "taplo is not installed. Installing taplo..."
  download_url="$(curl -sSf https://api.github.com/repos/tamasfe/taplo/releases/latest | grep -o -E -m 1 "https://.+?/taplo-linux-x86_64\.gz")"
  curl -sSfL "${download_url}" -o taplo.gz
  gunzip -f taplo.gz
  chmod u+x taplo
  mv taplo "${HOME}/.local/bin/"
  unset download_url
fi

# hadolint (Dockerfile linter)
if ! command -v hadolint &> /dev/null; then
  echo "hadolint is not installed. Installing hadolint..."
  download_url="$(curl -sSf https://api.github.com/repos/hadolint/hadolint/releases/latest | grep -o -E -m 1 "https://.+?/hadolint-Linux-x86_64")"
  curl -sSfL "${download_url}" -o "${HOME}/.local/bin/hadolint"
  chmod u+x "${HOME}/.local/bin/hadolint"
  unset download_url
fi

# tflint
if ! command -v tflint &> /dev/null; then
  echo "tflint is not installed. Installing tflint..."
  download_url="$(curl -sSf https://api.github.com/repos/terraform-linters/tflint/releases/latest | grep -o -E -m 1 "https://.+?_linux_amd64.zip")"
  curl -sSfL "${download_url}" -o tflint.zip
  unzip -o tflint.zip
  rm -f tflint.zip
  mv tflint "${HOME}/.local/bin/"
  unset download_url
fi

# trivy
if ! command -v trivy &> /dev/null; then
  echo "trivy is not installed. Installing trivy..."
  download_url="$(curl -sSf https://api.github.com/repos/aquasecurity/trivy/releases/latest | grep -o -E -i -m 1 "https://.+?/trivy_.+?_Linux-64bit.tar.gz")"
  curl -sSfL "${download_url}" -o trivy.tar.gz
  tar -xzf trivy.tar.gz trivy
  rm -f trivy.tar.gz
  mv trivy "${HOME}/.local/bin/"
  unset download_url
fi

# beans
if ! command -v beans &> /dev/null; then
  echo "beans is not installed. Installing beans..."
  download_url="$(curl -sSf https://api.github.com/repos/hmans/beans/releases/latest | grep -o -E -m 1 "https://.+?_Linux_x86_64.tar.gz")"
  curl -sSfL "${download_url}" -o beans.tar.gz
  tar -xzf beans.tar.gz beans
  rm -f beans.tar.gz
  mv beans "${HOME}/.local/bin/"
  unset download_url
fi

# jactionlint
if ! command -v jactionlint &> /dev/null; then
  echo "jactionlint is not installed. Installing jactionlint..."
  download_url="$(curl -sSf https://api.github.com/repos/jdx/jactionlint/releases/latest | grep -o -E -m 1 "https://.+?_linux_amd64.tar.gz")"
  curl -sSfL "${download_url}" -o jactionlint.tar.gz
  tar -xzf jactionlint.tar.gz jactionlint
  rm -f jactionlint.tar.gz
  mv jactionlint "${HOME}/.local/bin/"
  unset download_url
fi

# HashiCorp APT tools reminder (terraform & packer)
for hc_tool in terraform packer; do
  if ! command -v "${hc_tool}" &> /dev/null; then
    echo "Note: '${hc_tool}' not found in PATH. Install via HashiCorp APT repo: https://developer.hashicorp.com/install"
  fi
done
