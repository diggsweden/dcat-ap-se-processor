# SPDX-FileCopyrightText: 2022 Agency for Digital Government
#
# SPDX-License-Identifier: CC0-1.0

# Quality checks and automation for DCAT-AP-SE Processor
# Run 'just' to see available commands

# Color variables
CYAN_BOLD := "\\033[1;36m"
GREEN := "\\033[1;32m"
BLUE := "\\033[1;34m"
MAGENTA := "\\033[1;35m"
NC := "\\033[0m"

# ==================================================================================== #
# DEFAULT - Show available recipes
# ==================================================================================== #

# Display available recipes
default:
    @printf "{{ CYAN_BOLD }} DCAT-AP-SE Processor{{ NC }}\n"
    @printf "\n"
    @printf "Quick start: {{ GREEN }}just setup-devtools{{ NC }} | {{ BLUE }}just verify{{ NC }} | {{ MAGENTA }}just lint-all{{ NC }}\n"
    @printf "\n"
    @just --list --unsorted

# ==================================================================================== #
# SETUP - Development environment setup
# ==================================================================================== #

# ▪ Setup devtools (clone or update from XDG_DATA_HOME)
[group('setup')]
setup-devtools:
    @mise install

# Check required tools are installed
[group('setup')]
check-tools:
    @mise exec -- nanolinter check-tools --required-for-plan

# Install tools via mise (alias for tools-install)
[group('setup')]
install: tools-install

# Install tools via mise
[group('setup')]
tools-install: _install-apt-tools
    #!/usr/bin/env bash
    set -euo pipefail
    printf '%s\n' "Install development tools" "mise install"
    mise install

# Update tools via mise
[group('setup')]
tools-update: _install-apt-tools
    #!/usr/bin/env bash
    set -euo pipefail
    printf '%s\n' "Update development tools" "mise upgrade && mise install"
    mise upgrade
    mise install

# Install packages with apt
[group('setup')]
_install-apt-tools:
    #!/usr/bin/env bash
    set -euo pipefail
    printf '%s\n' "Install apt tools" "apt-get update && apt-get install libxml2-utils"
    if ! command -v xmllint &>/dev/null; then   
        sudo apt-get update -qq
        sudo apt-get install -y -qq libxml2-utils
    fi

# ==================================================================================== #
# VERIFY - Quality assurance
# ==================================================================================== #

# ▪ Run linting and tests
[group('verify')]
verify:
    @just lint
    @just test

# ==================================================================================== #
# LINT - Code quality checks
# ==================================================================================== #

# ▪ Run all linters (override in project justfile to customize)
[group('lint')]
lint: lint-all

[group('lint')]
lint-all:
    @mise exec -- nanolinter verify

# Validate version control
[group('lint')]
lint-version-control:
    @mise exec -- nanolinter lint version-control

# Validate commit messages (gommitlint)
[group('lint')]
lint-commits:
    @mise exec -- nanolinter lint commits

# Scan for secrets (gitleaks)
[group('lint')]
lint-secrets:
    @mise exec -- nanolinter lint secrets

# Lint YAML files (yamlfmt)
[group('lint')]
lint-yaml:
    @mise exec -- nanolinter lint yaml

# Lint markdown files
[group('lint')]
lint-markdown:
    @mise exec -- nanolinter lint markdown

# Lint shell scripts (shellcheck)
[group('lint')]
lint-shell:
    @mise exec -- nanolinter lint shell

# Check shell formatting (shfmt)
[group('lint')]
lint-shell-fmt:
    @mise exec -- nanolinter lint shell-format

# Lint GitHub Actions (actionlint)
[group('lint')]
lint-actions:
    @mise exec -- nanolinter lint actions

# Validate reusable workflow contracts
[group('lint')]
lint-workflow-contracts:
    @./scripts/validate/workflow-input-defaults.sh

# Check license compliance
[group('lint')]
lint-license:
    @mise exec -- nanolinter lint license

# Lint containers
[group('lint')]
lint-container:
    @mise exec -- nanolinter lint container

# Lint XML files
[group('lint')]
lint-xml:
    @mise exec -- nanolinter lint xml

# ==================================================================================== #
# LINT-FIX - Auto-fix linting violations
# ==================================================================================== #

# ▪ Fix all auto-fixable issues
[group('lint-fix')]
lint-fix: lint-yaml-fix lint-markdown-fix lint-shell-fmt-fix
    #!/usr/bin/env bash
    set -euo pipefail
    printf '%s\n' "All auto-fixes completed"

# Fix YAML formatting
[group('lint-fix')]
lint-yaml-fix:
    @mise exec -- nanolinter lint yaml --fix

# Fix markdown formatting
[group('lint-fix')]
lint-markdown-fix:
    @mise exec -- nanolinter lint markdown --fix

# Fix shell formatting
[group('lint-fix')]
lint-shell-fmt-fix:
    @mise exec -- nanolinter lint shell-format --fix

# ==================================================================================== #
# TEST - Run tests
# ==================================================================================== #

# ==================================================================================== #
# INTERNAL
# ==================================================================================== #
