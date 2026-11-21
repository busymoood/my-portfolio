#!/usr/bin/env bash
# scripts/devbox-up.sh — start the dev container with the optional devbox image.
#
# The devcontainers CLI does not read .env files for image-based dev containers:
# it substitutes ${localEnv:VAR} from the shell environment. This wrapper sources
# .env.devbox (gitignored) when present and exports its variables before calling
# `devcontainer up`:
#   - DEVBOX_BASE_IMAGE : devbox image (default below)
#   - DEVBOX_SSH_AUTH_SOCK : SSH agent socket inside the container
#   - DEVBOX_SSH_RELAY_TARGET : optional host relay target (Docker Desktop)
# Without .env.devbox the pinned default below applies. Launch through this
# wrapper (bare `devcontainer up` only has the untagged devcontainer.json
# default and would use :latest).
#
# Updating lazygit/NeoVim/configs = publish/pull a new devbox image, then:
#   docker pull ghcr.io/busymoood/docker-ide:dev-jfi
#   ./scripts/devbox-up.sh --remove-existing-container
#
# Usage: ./scripts/devbox-up.sh [devcontainer up args]
#   e.g. ./scripts/devbox-up.sh --remove-existing-container
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env.devbox ]]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env.devbox
  set +a
fi

# Devbox base image: keep in sync with the devcontainer.json fallback.
: "${DEVBOX_BASE_IMAGE:=ghcr.io/busymoood/docker-ide:dev-jfi}"
export DEVBOX_BASE_IMAGE

exec devcontainer up --workspace-folder . "$@"
