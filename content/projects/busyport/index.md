---
title: "Busyport"
summary: "A multi-arch Docker image that turns any host into a terminal-first dev environment."
status: "active"
period: "Nov 2026 – present"
languages: ["Shell", "Dockerfile", "Lua"]
repo: "https://github.com/busymoood/Busyport"
demo: null
cover: "./cover.png"
---

## Overview

Busyport is the Docker image I use as my development environment. It ships the whole terminal stack I work in — NeoVim with LazyVim, aichat, tmux, zsh, LazyGit, OpenCode and the Docker CLI — on top of Ubuntu 24.04, built for both amd64 and arm64, and published to GHCR.

The same image runs as a Dev Container on a laptop, or as a long-lived container on a VPS or a Raspberry Pi.

## Why

For some time now, I've been able to shape a terminal-first development environment that I like, but I've been hitting a wall when it comes to making it the norm across many environments.

Reconfiguring everything every time my environment changes is really annoying, whether I start a new project and create a new devcontainer, or move to another server (a Raspberry Pi or a VPS).

Busyport was born out of that. The configs must live in the image rather than be fetched at startup, and the image must behave the same on a laptop and on an ARM server. In the same way, all my SSH keys must be available wherever I start working.

## How it works

The image is built on Ubuntu 24.04 and bundles the tools I use every day: NeoVim with LazyVim, aichat, tmux, zsh, LazyGit, OpenCode, the Docker CLI and a few command-line utilities and modern ai tools. It is built for both amd64 and arm64, so the same image runs on a laptop, a VPS or a Raspberry Pi.

My personal configs are copied into the image at build time. The container therefore starts with everything already in place, without cloning a dotfiles repository or reinstalling the toolchain. What changes between sessions (editor plugins, language servers, credentials) is kept in Docker volumes, so it survives when the container is recreated.

A small startup script smooths out the differences between hosts: it prepares those volumes, makes the forwarded SSH agent available and connects the container to the host's Docker daemon. The image provides the tools, the volumes preserve the state, and the script adapts to the machine it lands on.

CI rebuilds and publishes the image to GHCR for both architectures, so a new version is always one `docker pull` away.

You can test it out today if you want so! 
## Running it

In a project, the image is referenced from `.devcontainer/devcontainer.json`, with named volumes for tool state and Docker credentials, plus the host socket mounted in. On a remote host, the same image runs as a `docker run` container that you enter with `docker exec`.

Everything is documented in the project's readme.
