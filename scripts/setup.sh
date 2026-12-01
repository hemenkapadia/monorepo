#!/bin/bash

# Uncomment to debug
# set -x

# Exit on error
set -e

# Exit if OS is not Ubuntu 24.04
if [ "$(lsb_release -rs)" != "24.04" ]; then
    echo "Error: This script is only for Ubuntu 24.04."
    exit 1
fi

echo "Installing pre-commit hooks..."

# Check if pip is installed
if ! command -v pipx &>/dev/null; then
    echo "pipx is not installed. Installing pipx..."
    sudo apt-get update
    sudo apt-get install -y python3-full python3-venv pipx direnv curl git build-essential
    echo "Error: Could not install pipx. Please install pipx manually."
    exit 1
fi

# Install pre-commit and pre-commit-hooks
pipx install --user pre-commit
pipx install --user shellcheck-py
pipx install --user conventional-pre-commit

# Initialize pre-commit
if [ -f ".pre-commit-config.yaml" ]; then
    pre-commit install
    echo "Pre-commit hooks installed successfully!"
else
    echo "Error: .pre-commit-config.yaml not found. Please create one first."
    exit 1
fi

# Check if $HOME/.local/bin is in PATH and add it if not
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo "Adding $HOME/.local/bin to PATH..."
    export PATH="$HOME/.local/bin:$PATH"
    # Add to .bashrc if it exists
    if [ -f "$HOME/.bashrc" ]; then
        # shellcheck disable=SC2016
        echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$HOME/.bashrc"
    fi
    # Add to .zshrc if it exists
    if [ -f "$HOME/.zshrc" ]; then
        # shellcheck disable=SC2016
        echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$HOME/.zshrc"
    fi
fi

# Add binaries needed for terraform and agentic pre-commit hooks
# jq
if ! command -v jq &>/dev/null; then
    echo "jq is not installed. Installing jq..."
    mkdir -p "${HOME}/.local/bin"
    download_url=$(curl -sSf https://api.github.com/repos/jqlang/jq/releases/latest | grep -o -E -m 1 "https://.+?-linux-amd64")
    curl -sSfL "${download_url}" -o jq
    chmod u+x jq
    mv jq "${HOME}/.local/bin"
    unset download_url
fi
# tflint
if ! command -v tflint &>/dev/null; then
    echo "tflint is not installed. Installing tflint..."
    mkdir -p "${HOME}/.local/bin"
    download_url="$(curl -sSf https://api.github.com/repos/terraform-linters/tflint/releases/latest | grep -o -E -m 1 "https://.+?_linux_amd64.zip")"
    curl -sSfL "${download_url}" -o tflint.zip
    unzip -o tflint.zip
    rm -f tflint.zip
    mv tflint "${HOME}/.local/bin"
    unset download_url
fi
# trivy
if ! command -v trivy &>/dev/null; then
    echo "trivy is not installed. Installing trivy..."
    mkdir -p "${HOME}/.local/bin"
    download_url="$(curl -sSf https://api.github.com/repos/aquasecurity/trivy/releases/latest | grep -o -E -i -m 1 "https://.+?/trivy_.+?_Linux-64bit.tar.gz")"
    curl -sSfL "${download_url}" -o trivy.tar.gz
    tar -xzf trivy.tar.gz trivy
    rm -f trivy.tar.gz
    mv trivy "${HOME}/.local/bin"
    unset download_url
fi
# beans
if ! command -v beans &>/dev/null; then
    echo "beans is not installed. Installing beans..."
    mkdir -p "${HOME}/.local/bin"
    download_url="$(curl -sSf https://api.github.com/repos/hmans/beans/releases/latest | grep -o -E -m 1 "https://.+?_Linux_x86_64.tar.gz")"
    curl -sSfL "${download_url}" -o beans.tar.gz
    tar -xzf beans.tar.gz beans
    rm -f beans.tar.gz
    mv beans "${HOME}/.local/bin"
    unset download_url
fi
# jactionlint
if ! command -v jactionlint &>/dev/null; then
    echo "jactionlint is not installed. Installing jactionlint..."
    mkdir -p "${HOME}/.local/bin"
    download_url="$(curl -sSf https://api.github.com/repos/jdx/jactionlint/releases/latest | grep -o -E -m 1 "https://.+?_linux_amd64.tar.gz")"
    curl -sSfL "${download_url}" -o jactionlint.tar.gz
    tar -xzf jactionlint.tar.gz jactionlint
    rm -f jactionlint.tar.gz
    mv jactionlint "${HOME}/.local/bin"
    unset download_url
fi
# # tfupdate
# download_url="$(curl -s https://api.github.com/repos/minamijoyo/tfupdate/releases/latest | grep -o -E -m 1 "https://.+?_linux_amd64.tar.gz")"
# curl -L "${download_url}" >tfupdate.tar.gz && tar -xzf tfupdate.tar.gz tfupdate && rm tfupdate.tar.gz && mv tfupdate "${HOME}"/.local/bin
# unset download_url
# # hcledit
# download_url="$(curl -s https://api.github.com/repos/minamijoyo/hcledit/releases/latest | grep -o -E -m 1 "https://.+?_linux_amd64.tar.gz")"
# curl -L "${download_url}" >hcledit.tar.gz && tar -xzf hcledit.tar.gz hcledit && rm hcledit.tar.gz && mv hcledit "${HOME}"/.local/bin
# # terraform-docs
# download_url="$(curl -s https://api.github.com/repos/terraform-docs/terraform-docs/releases/latest | grep -o -E -m 1 "https://.+?-linux-amd64.tar.gz")"
# curl -L "${download_url}" >terraform-docs.tgz && \
#     tar -xzf terraform-docs.tgz terraform-docs && \
#     rm terraform-docs.tgz && chmod +x terraform-docs && \
#     mv terraform-docs "${HOME}"/.local/bin
# unset download_url
