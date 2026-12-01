# syntax=docker/dockerfile:1
# Built and published by CI (.github/workflows/agent-images.yml). One file, one stage
# per image; pick with --target (base, claude, claude-rust, codex, opencode) or build them all
# with docker-bake.hcl. custom/ builds on the claude stage. See
# docs/design/agent-images.md.

# The OS + Node image the agent-free base starts from.
# Pin a tag or @sha256 digest here once the design is final.
ARG NODE_IMAGE=node:26-trixie-slim
# What the agent stages build on: the `base` stage below by default. CI sets it to the
# cbox-agent-base it just published, so all four images share one base. A customize
# image is a separate Dockerfile with its own `ARG BASE_IMAGE=cbox-agent-claude:dev`.
ARG BASE_IMAGE=base
# What claude-rust builds on: the `claude` stage by default. CI sets it to the cbox-agent-claude it
# just published. (A FROM can only use an ARG declared before the first FROM.)
ARG CLAUDE_IMAGE=claude

# ---------------------------------------------------------------------------
# base: OS, shell, git, runtimes, the non-root user, common tooling. NO agent.
# Same as base/Dockerfile minus Claude Code, its wrapper and the `cc` link, plus yq,
# procps (Codex needs `ps`) and the sandbox-agent launcher.
# ---------------------------------------------------------------------------
FROM ${NODE_IMAGE} AS base
RUN apt update \
    && apt upgrade -y \
    && apt install -y --no-install-recommends sudo git curl wget ca-certificates python3 python3-pip just unzip jq yq procps bash-completion lazygit \
    && rm -rf /var/lib/apt/lists/*

# Non-login shells skip /etc/profile.d, so source our own file from bash.bashrc.
COPY base/bashrc.d/boxlite.sh /etc/bashrc.d/boxlite.sh
RUN echo '[ -f /etc/bashrc.d/boxlite.sh ] && . /etc/bashrc.d/boxlite.sh' >> /etc/bash.bashrc

# What `cbox up` runs by default: starts whichever agent the image has (see the design doc).
COPY --chmod=0755 base/sandbox-agent /usr/local/bin/sandbox-agent

# The apt key is checked against a pinned sha256, so a swapped key fails the build. If GitHub
# rotates it the build fails here: re-download the key, check it, and update the hash.
ARG GH_KEYRING_SHA256=6084d5d7bd8e288441e0e94fc6275570895da18e6751f70f057485dc2d1a811b
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && echo "$GH_KEYRING_SHA256  /etc/apt/keyrings/githubcli-archive-keyring.gpg" | sha256sum -c - \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
    && apt update \
    && apt install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

# Shared themes path: root's cache is unreadable by sandbox-user.
ENV POSH_THEMES_PATH=/usr/local/share/oh-my-posh/themes
# The binary and the themes come from the pinned GitHub release, each checked against a
# sha256, not from the ohmyposh.dev install script (unpinned code run as root, and it
# fetches the themes from `latest`). Only an interactive `oh-my-posh init` uses the themes;
# the Claude status line uses its own theme file. A version bump must update the three
# hashes: the binaries' are in the release's checksums.txt, themes.zip's is not (hash it).
# renovate: datasource=github-releases depName=JanDeDobbeleer/oh-my-posh
ARG OH_MY_POSH_VERSION=v33.2.0
ARG OMP_SHA256_AMD64=85c3ae3f5cb74db0b1df55b3797b8a19f4cc64bc2da961a3e0e649bb4035d89f
ARG OMP_SHA256_ARM64=6c59a56bf8fc451febdf32568487aa49e1dbc85264ce5b4592ad762451e0b4cd
ARG OMP_THEMES_SHA256=c6ebd84e5b74eca8fb27aabb03d768922589b81bcf1a8d87a84f3a74cbbd498e
RUN set -eu; \
    arch=$(dpkg --print-architecture); \
    url=https://github.com/JanDeDobbeleer/oh-my-posh/releases/download/$OH_MY_POSH_VERSION; \
    case "$arch" in \
        amd64) sum=$OMP_SHA256_AMD64 ;; \
        arm64) sum=$OMP_SHA256_ARM64 ;; \
        *) echo "oh-my-posh: unsupported architecture $arch" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "$url/posh-linux-$arch" -o /usr/local/bin/oh-my-posh; \
    echo "$sum  /usr/local/bin/oh-my-posh" | sha256sum -c -; \
    chmod 0755 /usr/local/bin/oh-my-posh; \
    curl -fsSL "$url/themes.zip" -o /tmp/themes.zip; \
    echo "$OMP_THEMES_SHA256  /tmp/themes.zip" | sha256sum -c -; \
    mkdir -p "$POSH_THEMES_PATH"; \
    unzip -q /tmp/themes.zip -d "$POSH_THEMES_PATH"; \
    chmod -R a+rX "$POSH_THEMES_PATH"; \
    rm -f /tmp/themes.zip

# renovate: datasource=pypi depName=uv
ARG UV_VERSION=0.13.9
RUN pip install --no-cache-dir --break-system-packages "uv==${UV_VERSION}"

# uv tool venv keeps pre-commit's deps away from Debian's; shared dirs for sandbox-user.
# renovate: datasource=pypi depName=pre-commit
ARG PRE_COMMIT_VERSION=4.7.0
RUN UV_TOOL_DIR=/opt/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin \
    uv tool install --no-cache "pre-commit==${PRE_COMMIT_VERSION}"

# Rename the node image's uid-1000 user; passwordless sudo for apt and the like.
RUN usermod -l sandbox-user -d /home/sandbox-user -m node \
    && groupmod -n sandbox-user node \
    && echo 'sandbox-user ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/sandbox-user \
    && chmod 0440 /etc/sudoers.d/sandbox-user \
    && install -d -o sandbox-user -g sandbox-user /workspace

USER sandbox-user
WORKDIR /workspace

# ---------------------------------------------------------------------------
# claude: base + Claude Code + its default user-scope config, including the cbox
# iTerm2 hook, the status line and the agentgateway MCP entry (see the design doc).
# ---------------------------------------------------------------------------
FROM ${BASE_IMAGE} AS claude
USER root
# https://code.claude.com/docs/en/setup#install-with-npm
# renovate: datasource=npm depName=@anthropic-ai/claude-code
ARG CLAUDE_CODE_VERSION=2.1.333
RUN npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
    && npm cache clean --force \
    && rm -rf /tmp/node-compile-cache

# Pre-approves ANTHROPIC_API_KEY in ~/.claude.json, so fresh boxes skip the prompt.
COPY --chmod=0755 claude/claude-wrapper.sh /usr/local/bin/claude-wrapper
RUN mv /usr/local/bin/claude /usr/local/bin/claude-real \
    && ln -sf /usr/local/bin/claude-wrapper /usr/local/bin/claude \
    && ln -sf /usr/local/bin/claude-wrapper /usr/local/bin/cc

# Forwards Claude Code hook events to cbox on the host (iTerm2 integration),
# wired up as hooks in settings.json below.
COPY --chmod=0755 claude/cbox-hook.sh /usr/local/bin/cbox-hook

USER sandbox-user
# User scope: the lowest-precedence settings, so anything above can override them.
COPY --chown=sandbox-user:sandbox-user claude/claude.json /home/sandbox-user/.claude.json
COPY --chown=sandbox-user:sandbox-user claude/settings.json /home/sandbox-user/.claude/settings.json
# The status line in settings.json runs oh-my-posh (in base) with this theme.
COPY --chown=sandbox-user:sandbox-user claude/mojada-claude.omp.json /home/sandbox-user/mojada-claude.omp.json

# ---------------------------------------------------------------------------
# claude-rust: claude + what building cbox itself needs, a Rust toolchain and protoc
# (boxlite's build.rs requires protoc >= 3.12). Replaces base-rust/; build custom/ on it
# with CBOX_BASE_IMAGE=ghcr.io/the-mentor/cbox-agent-claude-rust:latest just build.
# CI builds it FROM the claude image it just pushed (CLAUDE_IMAGE), so it is exactly
# cbox-agent-claude plus Rust.
# ---------------------------------------------------------------------------
FROM ${CLAUDE_IMAGE} AS claude-rust
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential pkg-config protobuf-compiler rustup \
    && rm -rf /var/lib/apt/lists/*

# The claude stage links /usr/local/bin/cc to Claude Code as a shorthand, shadowing the C
# compiler rustc links through and the cc crate compiles with; use gcc by name.
ENV CC=gcc \
    CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=gcc \
    CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=gcc

# Installed as sandbox-user into its own ~/.rustup and ~/.cargo (rustup's defaults), so
# cargo and rustup never need sudo. apt's rustup puts the cargo/rustc proxies in /usr/bin;
# ~/.cargo/bin is for `cargo install`. Same pinned version as ci.yml's RUST_VERSION and
# base-rust/Dockerfile's (same depName, so Renovate bumps all in one PR).
USER sandbox-user
ENV PATH=/home/sandbox-user/.cargo/bin:$PATH
# renovate: datasource=github-releases depName=rust-lang/rust
ARG RUST_VERSION=1.100.1
RUN rustup toolchain install "$RUST_VERSION" --profile minimal -c rustfmt -c clippy \
    && rustup default "$RUST_VERSION"

# ---------------------------------------------------------------------------
# codex: base + OpenAI Codex CLI + user-scope config (update check off, /workspace trusted).
# ---------------------------------------------------------------------------
FROM ${BASE_IMAGE} AS codex
USER root
# https://github.com/openai/codex#quickstart (npm install -g @openai/codex)
# renovate: datasource=npm depName=@openai/codex
ARG CODEX_VERSION=0.172.0
RUN npm install -g "@openai/codex@${CODEX_VERSION}" \
    && npm cache clean --force \
    && rm -rf /tmp/node-compile-cache
USER sandbox-user
# User scope: Codex's user file outranks the system one, so a customize image replaces it.
COPY --chown=sandbox-user:sandbox-user codex/config.toml /home/sandbox-user/.codex/config.toml

# ---------------------------------------------------------------------------
# opencode: base + opencode CLI + global config (update checks off).
# ---------------------------------------------------------------------------
FROM ${BASE_IMAGE} AS opencode
USER root
# https://opencode.ai/docs/ (npm install -g @opencode/cli)
# renovate: datasource=npm depName=@opencode/cli
ARG OPENCODE_VERSION=2.4.3
RUN npm install -g "@opencode/cli@${OPENCODE_VERSION}" \
    && npm cache clean --force \
    && rm -rf /tmp/node-compile-cache
USER sandbox-user
# Global config, the lowest-precedence opencode file (https://opencode.ai/docs/config).
COPY --chown=sandbox-user:sandbox-user opencode/opencode.json /home/sandbox-user/.config/opencode/opencode.json
