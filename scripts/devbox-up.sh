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
# Bare `devcontainer up` uses the same default but skips .env.devbox.
#
# Updating lazygit/NeoVim/configs = publish/pull a new devbox image, then:
#   docker pull ghcr.io/busymoood/docker-ide:2.2.0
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

# Leave the default in devcontainer.json. Split overrides at the last colon
# only when it follows the last slash (the registry may include a port).
if [[ -n "${DEVBOX_BASE_IMAGE:-}" ]]; then
  if [[ "${DEVBOX_BASE_IMAGE##*/}" == *:* ]]; then
    export DEVBOX_IMAGE_REPO="${DEVBOX_BASE_IMAGE%:*}"
    export DEVBOX_IMAGE_TAG="${DEVBOX_BASE_IMAGE##*:}"
  else
    export DEVBOX_IMAGE_REPO="$DEVBOX_BASE_IMAGE"
    export DEVBOX_IMAGE_TAG=latest
  fi
fi

exec devcontainer up --workspace-folder . "$@"
