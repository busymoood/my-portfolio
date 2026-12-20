---
title: "Busyport"
summary: "Lightweight, portable, and customizable terminal IDE powered by Docker."
status: "active"
period: "Nov 2026 – present"
languages: ["Rust", "Dockerfile", "Lua"]
repo: "https://github.com/busymoood/Busyport"
demo: null
cover: "./cover.png"
---

## Overview

Busyport is the repository where I manage all my Docker images. It lets me easily deploy a terminal-based IDE for Rust, C, or other languages, or spin up a minimal working setup for note-taking.

It ships with a CLI manager that makes it easy to handle the Docker images related to my IDE(s), all running in a Docker container that can be installed on whatever OS I'm using — whether that's Windows, WSL2 on Windows, an x86 VPS, or a Raspberry Pi. The only requirement is Docker.

Busygo is the script that can install the image I need, link my AI-related API keys to it, and then get its status, restart, update, or stop the container if needed.

The same image can run as a Dev Container on a laptop or as a long-lived container on a VPS or Raspberry Pi.

## Why

For some time now, I've been able to shape a terminal-first development environment that I like, but I've been hitting a wall when it comes to making it the norm across many environments.

Reconfiguring everything every time my environment changes is really annoying, whether I start a new project and create a new devcontainer, or move to another server (a Raspberry Pi or a VPS).

Busyport was born out of that. The configs must live in the image rather than be fetched at startup, and the image must behave the same on a laptop and on an ARM server. In the same way, all my SSH keys must be available wherever I start working.

## How it works

Everything is built from a single Dockerfile on Ubuntu 24.04, with three profiles sharing the same base stages:

- The default IDE (`latest`),
- A Rust IDE (`rust`) with rustup, Cargo, rust-analyzer, rustfmt and Clippy,
- A minimal Notes environment (`notes`) with a Neovim Markdown/Obsidian workflow and spell checking.

The IDE bundles Neovim/LazyVim, tmux, zsh with Oh My Zsh, LazyGit, AIChat and Busyport AI actions, OpenCode V2, the Docker CLI with Compose and Buildx, and the command-line tools I use daily (`rg`, `fd`, `fzf`, `jq`, `tree-sitter`, `clangd`, …).

My configs are versioned in the repository and baked into the image at build time under `/opt/devbox-config`, then symlinked into `$HOME`. A container therefore starts with its configs already in place: no dotfiles clone or toolchain install at startup.

The host side is BusyGo, a small Rust CLI (`busygo start`, `busygo shell`, `busygo status`, `busygo update`, `busygo recreate`). It creates and replaces the containers, bind-mounts your project folder at `/workspace` (or your notes at `/notes`), plus a host share at `/host-home` for the IDE profiles, and passes the optional env file.

An idempotent startup script runs on every container start. It fixes ownership of freshly created volumes, seeds persistent Git config and known hosts, picks up the forwarded SSH agent, and aligns the group ID of the mounted Docker socket so `dev` can use it without `sudo`.

CI builds the images natively on AMD64 and ARM64 runners, runs integration tests against the candidate digests, then assembles the multi-platform indexes and publishes them to GHCR.

## Running it

To download the Busygo CLI and try out Busyport, here is the install command:

```bash
curl -fsSL https://github.com/busymoood/Busyport/releases/latest/download/install.sh | sh
```

Then start the default image with:

```bash
busygo start
```

Finally, enter it with:

```bash
busygo shell
```

For more information, take a look at the Busyport GitHub Pages website: [Busyport](https://busymoood.github.io/Busyport/)
