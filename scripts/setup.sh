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

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

# Ensure base system prerequisites are installed (only invokes sudo if missing)
missing_apt_pkgs=()
for req_cmd in pipx curl git unzip tar gzip; do
  if ! command -v "${req_cmd}" &> /dev/null; then
    case "${req_cmd}" in
      pipx) missing_apt_pkgs+=(python3-full python3-venv pipx direnv build-essential) ;;
      *) missing_apt_pkgs+=("${req_cmd}") ;;
    esac
  fi
done
if [ "${#missing_apt_pkgs[@]}" -gt 0 ]; then
  echo "Installing missing system packages: ${missing_apt_pkgs[*]}..."
  sudo apt-get update
  sudo apt-get install -y "${missing_apt_pkgs[@]}"
fi

# Ensure $HOME/.local/bin and $HOME/go/bin are in PATH
ensure_path_entry() {
  local dir="$1"
  local export_line="$2"
  if [[ ":${PATH}:" != *":${dir}:"* ]]; then
    export PATH="${dir}:${PATH}"
    if [ -f "${HOME}/.bashrc" ] && ! grep -Fq "${export_line}" "${HOME}/.bashrc"; then
      echo "${export_line}" >> "${HOME}/.bashrc"
    fi
    if [ -f "${HOME}/.zshrc" ] && ! grep -Fq "${export_line}" "${HOME}/.zshrc"; then
      echo "${export_line}" >> "${HOME}/.zshrc"
    fi
  fi
}

# shellcheck disable=SC2016
ensure_path_entry "${HOME}/.local/bin" 'export PATH="$HOME/.local/bin:$PATH"'
# shellcheck disable=SC2016
ensure_path_entry "${HOME}/go/bin" 'export PATH="$HOME/go/bin:$PATH"'

# Install pre-commit and uv via pipx (pre-commit manages its own Python hook venvs)
pipx install pre-commit || pipx upgrade pre-commit
pipx install uv || pipx upgrade uv

# Initialize pre-commit hooks (pre-commit + commit-msg via default_install_hook_types)
if [ -f ".pre-commit-config.yaml" ]; then
  pre-commit install
  echo "Pre-commit hooks installed successfully!"
else
  echo "Error: .pre-commit-config.yaml not found. Please create one first."
  exit 1
fi

# Python-only CLI tools for Zed & local linting (managed via uv tool)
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

# Standalone single-binary tools in ~/.local/bin
# jq is installed first so subsequent GitHub API queries parse JSON cleanly without SIGPIPE.
if ! command -v jq &> /dev/null; then
  echo "jq is not installed. Installing jq..."
  curl -sSfL https://api.github.com/repos/jqlang/jq/releases/latest -o "${TMP_DIR}/jq-release.json"
  download_url="$(grep -o -E -m 1 'https://[^"]+-linux-amd64' "${TMP_DIR}/jq-release.json" || true)"
  if [ -z "${download_url}" ]; then
    echo "Error: Could not find jq linux-amd64 release asset." >&2
    exit 1
  fi
  curl -sSfL "${download_url}" -o "${HOME}/.local/bin/jq"
  chmod u+x "${HOME}/.local/bin/jq"
  unset download_url
fi

github_latest_asset_url() {
  local repo="$1"
  local pattern="$2"
  local url
  url="$(curl -sSfL "https://api.github.com/repos/${repo}/releases/latest" \
    | jq -r --arg re "${pattern}" '[.assets[].browser_download_url | select(test($re))] | first // empty')"
  if [ -z "${url}" ]; then
    echo "Error: No GitHub release asset in '${repo}' matched '${pattern}'." >&2
    return 1
  fi
  printf '%s\n' "${url}"
}

install_direct_binary() {
  local bin_name="$1"
  local repo="$2"
  local pattern="$3"
  if command -v "${bin_name}" &> /dev/null; then
    return 0
  fi
  echo "${bin_name} is not installed. Installing ${bin_name}..."
  local url
  url="$(github_latest_asset_url "${repo}" "${pattern}")"
  curl -sSfL "${url}" -o "${HOME}/.local/bin/${bin_name}"
  chmod u+x "${HOME}/.local/bin/${bin_name}"
}

install_gz_binary() {
  local bin_name="$1"
  local repo="$2"
  local pattern="$3"
  if command -v "${bin_name}" &> /dev/null; then
    return 0
  fi
  echo "${bin_name} is not installed. Installing ${bin_name}..."
  local url
  url="$(github_latest_asset_url "${repo}" "${pattern}")"
  curl -sSfL "${url}" -o "${TMP_DIR}/${bin_name}.gz"
  gunzip -f "${TMP_DIR}/${bin_name}.gz"
  install -m 0755 "${TMP_DIR}/${bin_name}" "${HOME}/.local/bin/${bin_name}"
}

install_tar_gz_binary() {
  local bin_name="$1"
  local repo="$2"
  local pattern="$3"
  if command -v "${bin_name}" &> /dev/null; then
    return 0
  fi
  echo "${bin_name} is not installed. Installing ${bin_name}..."
  local url extract_dir bin_path
  url="$(github_latest_asset_url "${repo}" "${pattern}")"
  extract_dir="${TMP_DIR}/${bin_name}"
  mkdir -p "${extract_dir}"
  curl -sSfL "${url}" -o "${TMP_DIR}/${bin_name}.tar.gz"
  tar -xzf "${TMP_DIR}/${bin_name}.tar.gz" -C "${extract_dir}"
  bin_path="$(find "${extract_dir}" -type f -name "${bin_name}" -print -quit)"
  if [ -z "${bin_path}" ]; then
    echo "Error: Binary '${bin_name}' not found inside archive from '${url}'." >&2
    return 1
  fi
  install -m 0755 "${bin_path}" "${HOME}/.local/bin/${bin_name}"
}

install_zip_binary() {
  local bin_name="$1"
  local url="$2"
  if command -v "${bin_name}" &> /dev/null; then
    return 0
  fi
  echo "${bin_name} is not installed. Installing ${bin_name}..."
  local extract_dir bin_path
  extract_dir="${TMP_DIR}/${bin_name}"
  mkdir -p "${extract_dir}"
  curl -sSfL "${url}" -o "${TMP_DIR}/${bin_name}.zip"
  unzip -qo "${TMP_DIR}/${bin_name}.zip" -d "${extract_dir}"
  bin_path="$(find "${extract_dir}" -type f -name "${bin_name}" -print -quit)"
  if [ -z "${bin_path}" ]; then
    echo "Error: Binary '${bin_name}' not found inside archive from '${url}'." >&2
    return 1
  fi
  install -m 0755 "${bin_path}" "${HOME}/.local/bin/${bin_name}"
}

# Shell formatting & linting
install_tar_gz_binary shellcheck koalaman/shellcheck 'shellcheck-v.+\.linux\.x86_64\.tar\.gz$'
install_direct_binary shfmt mvdan/sh 'shfmt_v.+_linux_amd64$'

# Secret scanning, TOML, Dockerfile, GitHub Actions, and beans
install_tar_gz_binary gitleaks gitleaks/gitleaks 'gitleaks_.+_linux_x64\.tar\.gz$'
install_gz_binary taplo tamasfe/taplo 'taplo-linux-x86_64\.gz$'
install_direct_binary hadolint hadolint/hadolint 'hadolint-[Ll]inux-x86_64$'
install_tar_gz_binary arbitre jdx/arbitre 'arbitre_.+_linux_amd64\.tar\.gz$'
install_tar_gz_binary beans hmans/beans 'beans_Linux_x86_64\.tar\.gz$'

# OpenTofu, TFLint, Trivy, and Packer
if ! command -v tofu &> /dev/null; then
  tofu_url="$(github_latest_asset_url opentofu/opentofu 'tofu_.+_linux_amd64\.zip$')"
  install_zip_binary tofu "${tofu_url}"
  unset tofu_url
fi

if ! command -v tflint &> /dev/null; then
  tflint_url="$(github_latest_asset_url terraform-linters/tflint 'tflint_linux_amd64\.zip$')"
  install_zip_binary tflint "${tflint_url}"
  unset tflint_url
fi

install_tar_gz_binary trivy aquasecurity/trivy 'trivy_.+_[Ll]inux-64bit\.tar\.gz$'

if ! command -v packer &> /dev/null; then
  packer_ver="$(curl -sSfL https://checkpoint-api.hashicorp.com/v1/check/packer | jq -r '.current_version // empty')"
  if [ -z "${packer_ver}" ]; then
    echo "Error: Could not resolve latest Packer version." >&2
    exit 1
  fi
  install_zip_binary packer "https://releases.hashicorp.com/packer/${packer_ver}/packer_${packer_ver}_linux_amd64.zip"
  unset packer_ver
fi
