# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.

## What this repo builds

A two-layer Docker image that runs Claude Code inside a [BoxLite](https://boxliteai.com)
microVM, with an MCP config baked in pointing at a host-side
[agentgateway](https://agentgateway.dev) (`http://host.boxlite.internal:15003/mcp`). This repo
covers both halves: the box side (building the image, booting the VM) and the host side
(`agentgateway/`, a docker compose service started with `just gateway-up`), which serves MCP
on `:15003` and two Anthropic routes on `:15002`.

## Commands

```bash
just up-dev            # build custom on the published base (pushed to local registry) and the cbox binary, then boot the box
just up                # boot the box without rebuilding (images and the cbox binary must already be built)
just build              # start the local registry, build custom on the published base, push custom
just build --no-cache   # same, bypassing the Docker layer cache (see below)
just build-local          # build the claude agent image (images/) locally too (the published one is the default), for changing images/ itself
just build-agents         # draft: build images/ (base + claude, codex, opencode) and push the agents to the local registry, see images/README.md
just build-cbox          # build the cbox binary (cbox/target/release/cbox); up/exec/down/list all hard-fail without it
just install-cbox [tag]  # download a prebuilt cbox binary (latest release, or a pinned tag) instead of compiling it
just version            # print the installed cbox binary's version (e.g. `cbox 0.1.1`)
just ci-local           # run the ci workflow's Linux build job locally via nektos/act (needs Docker)
just exec               # open a session in the running box (alias: just shell)
just list               # list running boxes across every box name (see below), forwarding args to cbox's own `list` command
just secret             # manage stored secrets: `just secret create NAME --host HOSTS --env VAR`, `list`, `edit`, `delete` (see below)
just profile            # manage profiles: `just profile create NAME [--secrets a,b] [--image I] ...`, `list`, `edit`, `delete`, `validate` (see below)
just completion [SHELL] # print cbox's shell completion script (bash, zsh, fish, powershell, elvish)
just down               # stop and remove the box
just gateway-up/down/logs # manage the host-side agentgateway
just gateway-generate-ui-password # change the admin UI's default credentials, see below
just registry-up/down   # manage the local docker-compose registry directly
just registry-login     # log in to an authenticated registry (e.g. ECR), see below
just install/uninstall  # symlink the cb wrapper onto PATH (see below)
```

`up`/`up-dev` take an optional box name (default: derived from the enclosing git repo's
root directory, falling back to the cwd's name outside a repo; pin one explicitly with
`CBOX_NAME` or a positional argument) and flags: `-f`/`--force`
(remove and recreate an existing box of the same name from scratch, discarding its
credentials/mounts/disk-size/memory/CPUs along with everything else it accumulated), `-c`/`--cwd` (mount
host cwd onto `/workspace`), `-v host:box` (mount an arbitrary host folder, repeatable), `-e
KEY=VALUE` (inject an extra environment variable into the box, repeatable; `cbox` merges these
with its built-in passthrough list — `passthrough_vars()` in `cbox/src/env.rs`, not a justfile
variable — with the `-e` value winning on a key collision), `-i`/`--image` (override the image
image `cbox` boots; defaults to `custom_tag`, i.e. `cbox-custom`),
`--disk-size <GB>` (container rootfs disk size; defaults to 10GB, headroom for in-box `docker
pull`/`apt install`/`npm install`/build caches), `--memory <GB>` / `--cpus <N>` (guest RAM in whole GiB and vCPU count; default 4 GiB / 2,
above BoxLite's own 1 GiB / 1, which is too little to `cargo build` in the box), `-d`/`--detach` (let the box outlive this
session so `cbox exec` can reach it later; without it, the default, closing the terminal stops
the VM — the disk and box record survive, and running `cbox up` again resumes it, a real
restart rather than a suspend), and `-- <cmd>` (override the executable launched in the box;
defaults to the image's `sandbox-agent` launcher, or `claude` in an image without one, e.g. `just up -- bash`). Without `-f`, running `up` again against a name
that already exists **resumes** that box (starting it if it's `Stopped`) rather than erroring
— but its configuration dates from when it was first created, credentials included, so `cbox up`
says so and names any secret that has since changed (a stored secret's value, hosts or env name;
the flag form's value); `-f` is how to pick up today's
settings. `exec` takes the same optional box name and `-- <cmd>`
override (e.g. `just exec -- bash`) to exec something other than `sandbox-agent --continue`
(its default, `claude --continue` in an image without the launcher) in the running box; against a `Stopped` box it says so and starts it (a ~2s cold boot)
before attaching, rather than either failing or doing that silently.

Secrets live in the OS secret store and are managed with `cbox secret create|list|edit|delete`
(macOS Keychain and, under WSL, Windows Credential Manager; Linux desktop planned). `create NAME --host HOSTS --env VAR` reads
the value from a hidden prompt or stdin; `edit NAME` with no flags replaces the value, while
`--host` (replace), `--add-host`, `--remove-host` and `--env` change metadata and leave the value
alone; `delete NAME [-y]` confirms first. Values are never printed. cbox never writes a value to
disk (the OS store holds it encrypted; the index `~/.config/cbox/secrets.json` holds names only),
but BoxLite keeps a copy of a box's secret values in that box's own database under the box home
(not encrypted, owner-only file permissions) until the box is removed (`cbox down`/`-f`). `cbox up --secret NAME` uses a
stored secret (a missing name fails; there is no fallback to a host env var), and names ending in `_basic`
are reserved. `cbox secret create ... --git --user U` also configures git over https for the secret's hosts (this replaces the old built-in GitHub secret; a host `GH_TOKEN` no longer reaches the box). See `docs/design/secrets.md` and `docs/design/git-credentials.md`.

Profiles are named bundles of `cbox up` choices (secret names, environment variables, image, memory, cpus, disk size) kept in
`~/.config/cbox/profiles.toml` (or `$XDG_CONFIG_HOME/cbox/`), managed with
`cbox profile create|list|edit|delete|validate` and applied with `cbox up --profile NAME`. There is no
inheritance: a profile is just its own fields, and `up` flags override its image/memory/cpus/disk size and `--secret` adds to its secrets. The file is created on first
run with an empty `default` profile; `cbox profile validate [NAME]` checks it. A resumed box warns when its
profile has changed since creation or no longer validates (a new box fails on an invalid profile). Profiles hold secret names (never secret values or hosts); `env` values are stored in plain text in `profiles.toml`. A profile can also set plain environment variables (`--env NAME=VALUE`, repeatable; `edit` has `--unset-env NAME` and `--reset env`); they are not secrets, so `profile list` shows them, except a credential-looking one (e.g. `*_TOKEN`), which is warned about at create/edit/validate and on every `up` (name only) and shown as `<hidden>`. See `docs/design/profiles.md`.

`build`, `build-image`, `build-base`, and `build-local` are variadic: everything after the recipe name is
forwarded verbatim to `docker build` (`--pull`, `--progress=plain` and friends all work). `build`
and `build-image` build only `custom/`, on top of `CBOX_BASE_IMAGE` (default
`ghcr.io/the-mentor/cbox-agent-claude:latest`, the published claude agent image, re-pulled on every build), so `just
build --no-cache` now only rebuilds `custom/` cache-free; `just build-local --no-cache` is how to
rebuild both layers (the claude agent image and `custom/`) without the cache. `--no-cache` is the one flag that matters in practice: the
version-fetching `RUN` steps (the oh-my-posh installer, `apt upgrade`) have fixed command text,
so Docker keeps replaying their cached layers no matter how stale they get. The Claude Code
version is pinned by `CLAUDE_CODE_VERSION` in `images/Dockerfile` (Renovate bumps it, which
invalidates the layer), and the rest comes from the weekly published `cbox-agent-claude`
rather than a local rebuild — see `docs/design/agent-images.md`.

`just` only looks for a justfile in the current or a parent directory, so these recipes only
work from inside the repo by default. `just install` symlinks `bin/cb` — a
wrapper that runs `just --justfile <repo>/justfile "$@"` — onto `PATH` (default
`~/bin`, override with `just install <dir>`), so `cb up-dev` works from
anywhere. `just` sets the working directory to the justfile's own directory when invoked with
`--justfile`, so recipes' relative paths (`registries.local.json`,
`local-development/registry/docker-compose.yml`) resolve correctly either way. `just
uninstall` removes the symlink.

`cbox` has its own `cargo test` suite (run `cargo test` from `cbox/`); there is otherwise no
repo-wide test suite or linter, so verification of the box/image side is still building the
images and booting a box (`just up-dev`).

## Running multiple boxes at once

`--home` — this is what lets `just up box-a` and `just up box-b` run at the same time from
separate terminals; see `docs/design/general.md` for why BoxLite requires it. `just list`
iterates over every `boxes/*` home to cover all box names.

`just exec <name>` does **not** require the `just up <name>` session for that box to have
exited first. `cbox up` binds a per-box control socket (`cbox.sock`, inside that box's home)
that serves exec sessions concurrently with the attached terminal, so `cbox exec` connects to
it and multiplexes a second interactive session onto the same running box while `up` is still
attached. Only when no control socket is present — the creating `up` has already exited, or
was SIGKILLed and left a stale socket, which `exec` detects and cleans up automatically — does
`exec` fall back to opening its own BoxLite runtime. *That* fallback path still takes the
per-home lock and fails with `Failed to acquire runtime lock ... Another BoxliteRuntime is
already using directory` if some other process is holding it (e.g. `up` for that same box is
still attached and, for whatever reason, its control socket didn't come up).

## Architecture

- **Box side.** The two-layer image, the local-registry image handoff (and why a rebuild needs
  no cache invalidation since BoxLite 0.10.7), and authenticated-registry (ECR) support are all documented in
  `docs/design/general.md` — read it before touching the Dockerfiles or the `justfile`'s
  image/registry recipes. How `cbox-base` gets built and published by CI, and its
  tags, are in `docs/design/images.md`. The agent images (`cbox-agent-*`, which `custom/` builds
  on), `build-local`, `build-agents` and the `sandbox-agent` launcher are in
  `docs/design/agent-images.md`. Environment-variable passthrough and GitHub secret substitution are
  `cbox`'s own model, not the justfile's: `env::passthrough_vars()` (a Rust function in
  `cbox/src/env.rs`, not a justfile variable) and `cbox/src/secrets.rs`, documented in
  `docs/design/cbox.md`.
- **Host-side gateway.** `agentgateway/docker-compose.yml` runs `agentgateway` itself — serving
  MCP on `:15003` (what the box's baked `/home/sandbox-user/.claude.json` points at) and two Anthropic routes
  on `:15002` — plus a sibling `github-mcp` container with no published host port, and an admin
  UI on `:15000`. Both the credential model (which vars reach the box vs. the gateway, and
  which of the two Anthropic routes is keyed vs. passthrough) and the port model (every
  published port is reachable from any running box, not just from the host, via
  `host.boxlite.internal`) have real hazards if changed without care. Read
  `docs/design/agentgateway.md` before editing `agentgateway/config.yaml` or its
  `docker-compose.yml`.

## Commit and PR titles

Prefix every commit message and pull request title with a
[Conventional Commits](https://www.conventionalcommits.org/) type, e.g. `feat:`, `fix:`,
`docs:`, `chore:`, `refactor:`. This is what "semantic versioning" naming means in this repo —
the prefix communicates the kind of change, it does not require bumping a version number by
hand.
