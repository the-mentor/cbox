# Base image: build and publish

This covers `.github/workflows/base-image.yml` (and the `image.yml` it calls for `base/` and
`base-rust/`; `image.yml` also builds the agent images from `images/`, see
`docs/design/agent-images.md`) and how it's called from `ci.yml` and
`release.yml`, plus the local-build side in `custom/Dockerfile` and the `justfile`. For the
two-layer image itself (why it's split, what each layer bakes in), see `docs/design/general.md`.
This is not a change log — it doesn't track who did what or when, only what the setup is and why.

## Why

`base/` builds slowly (Debian + Node + Claude Code + `gh` + `uv` + `pre-commit`) and used to be a purely local
build — every machine that ran `just up-dev` paid that cost itself. It also goes stale: nothing
rebuilds it unless someone runs `just build-base` by hand, so the Claude Code version baked in
drifts further from upstream the longer a machine goes without a from-scratch rebuild. Publishing
`cbox-base` from CI fixes both: nobody builds the slow layer locally by default, and a weekly
rebuild keeps `:latest` no more than a week behind.

## What's published

`cbox-base`, to `ghcr.io/the-mentor/cbox-base`, and its Rust variant `cbox-base-rust` (below),
both public. `cbox-custom` stays per-person: it
bakes in per-repo config (plugins, awscli) on top of the `cbox-agent-claude` image and is cheap to build, so there's nothing to
gain by publishing it, and every consumer building it themselves keeps its contents auditable
without trusting a shared image.

### `cbox-base-rust`

> Superseded by `cbox-agent-claude-rust` (the `claude-rust` stage of `images/Dockerfile`, see
> `docs/design/agent-images.md`), which keeps the Claude defaults that `custom/` no longer
> supplies. This image is still published and goes away with `base/`.

`ghcr.io/the-mentor/cbox-base-rust` (public) is `base-rust/`: `cbox-base` plus apt's `rustup`
with the toolchain pinned to `ci.yml`'s `RUST_VERSION` (Renovate bumps both in one PR, via matching `# renovate:` comments), `rustfmt`, `clippy`,
`protobuf-compiler` and `build-essential`, so cbox can be built and tested inside a box. `base/`'s
`/usr/local/bin/cc` → Claude Code shorthand shadows the C compiler rustc links through, so the
image sets `CC=gcc` and the `CARGO_TARGET_*_LINKER=gcc` variables rather than removing the
shorthand. It gets every tag `cbox-base` gets, always built on the `cbox-base`
from the same run (on `:latest` when that run pushed nothing, e.g. fork PRs). `cbox-base`'s tags
move first, though, so if the `rust` job fails the two drift until it's re-run. Use it by building `custom/` on it:
`CBOX_BASE_IMAGE=ghcr.io/the-mentor/cbox-base-rust:latest just build` (the box then has none of the Claude defaults; prefer `cbox-agent-claude-rust`).

## Tags

| Tag | Written by | For |
| --- | --- | --- |
| `vX.Y.Z` | `release.yml`, after `release-please` cuts a release | pinning the exact base a release shipped with |
| `latest` | every release, and the weekly rebuild | what the old base-based flows use (`CBOX_BASE_IMAGE=…/cbox-base:latest`); `custom/` and `just build` now default to `cbox-agent-claude:latest` |
| `YYYY-MM-DD` | the weekly scheduled rebuild | pinning a known-good base from before a bad upstream release, without waiting for the next `vX.Y.Z` |
| `pr-<n>` | `ci.yml`, for a same-repo PR that changes `base/`, `base-rust/`, `base-image.yml`, `image.yml`, or `ci.yml` | trying that PR's base before merge (`custom-image` builds on `cbox-agent-claude:pr-<n>` instead, see `docs/design/agent-images.md`) |

## `base-image.yml`

A reusable workflow with three triggers:
- **`workflow_call`**, from `ci.yml` and `release.yml`, with `tags`/`push`/`no-cache`/`ref` inputs
  and one output, `image` — the full reference of `cbox-base`'s first pushed tag (never `cbox-base-rust`'s), empty when nothing was
  pushed.
- **`schedule`**, weekly (`17 6 * * 1`, Monday ~06:00 UTC): builds the repo's default branch,
  pushes `latest` and today's date, cache skipped.
- **`workflow_dispatch`**: same as `schedule` — always the default branch, regardless of which
  branch it's dispatched from — for re-running the weekly build by hand and for the very first
  publish. Its optional `tags` field takes comma-separated tags (e.g. `v0.1.4,latest`, to
  re-publish a release by hand); left empty, it pushes today's date and `latest`.

`tags` accepts commas or newlines in every trigger, because the Run workflow form is a single
line. `prep` splits and checks each tag against Docker's tag rules (letters, digits, `_`, `.`,
`-`, at most 128 characters, not starting with `.` or `-`) and fails on an empty list, so a typo
fails in seconds instead of after the image builds.

GitHub disables a scheduled workflow after 60 days with no repository activity, which would
silently stop the weekly refresh; re-enable it from the workflow's page under the Actions tab.

After `prep`, the `base` and `rust` jobs each call `image.yml` (another reusable workflow,
holding the `build` and `merge` jobs below): `base` for `base/`, then `rust` for `base-rust/` on
the base `base` just pushed, or on `cbox-base:latest` when nothing was pushed. A broken
`base-rust/` therefore fails the whole `base-image` job (and CI) even when `base/` built fine.

The `build` job is a matrix of native runners — `linux/amd64` on `ubuntu-26.04`, `linux/arm64` on
`ubuntu-26.04-arm` — with no QEMU emulation. `.github/actionlint.yaml` lists both labels because
the installed `actionlint` predates them. QEMU-emulated arm64 builds are slow, and the runs that
matter most here — the uncached weekly refresh and every release — are exactly the ones that can't
afford that: they already pay for `no-cache`, so stacking emulation on top would make the slowest
runs the slowest by far.

Each matrix row pushes by digest (`push-by-digest=true`) rather than by tag, and uploads that
digest as an artifact. A separate `merge` job, which runs only when pushing, downloads both
digests and runs `docker buildx imagetools create` to attach the real tags to both digests at
once. No tag ever moves until both architectures exist — a run where one architecture fails never
leaves `:latest` (or a release tag) pointing at an amd64-only or arm64-only image. `merge` also
runs `imagetools inspect` on the first tag and fails the run unless both `amd64` and `arm64` show
up in the manifest list, so a bug in the merge step itself can't silently publish a single-arch tag.

The build cache (`type=gha`, scoped per `key` input, which defaults to the image directory, and per architecture) is used on PR builds, and skipped
(`no-cache: true`) on the weekly and release builds. `base/`'s install steps — `npm install -g
@anthropic-ai/claude-code`, the oh-my-posh installer, `apt upgrade` — have fixed command text, so
Docker's cache would keep serving them from before even when upstream has moved on. PR builds
don't need the newest possible packages (that's what the next weekly rebuild or release is for),
so they keep the cache and stay fast; the two triggers whose whole point is to catch up with
upstream turn it off.

## Callers

`ci.yml`'s `base-image` job runs only on `pull_request`, when the `changes` job's `base` output is
true (paths under `base/` or `base-rust/`, or `base-image.yml`, `image.yml` or `ci.yml`). It always builds, but only pushes
`pr-<n>` when the PR is same-repo and not from Dependabot — fork and Dependabot tokens can't write
packages. `custom-image` builds `custom/` on `cbox-agent-claude` instead (from `agent-images`, not
`base-image`): on `pr-<n>` when `agent-images` pushed one, otherwise on `:latest`. A `base/` change
no longer triggers it; an `images/` change does. All of these feed into the `CI` gate alongside
`build`, so a broken `base/`, `base-rust/`, `images/` or `custom/` blocks merge the same way a
broken `cbox/` does.

`release.yml`'s `base-image` job runs after `release-please`, only when it just created a release,
tagging `<release tag>` and `latest`. It builds `ref: github.event.workflow_run.head_sha` — the
commit that was actually released — rather than `main`'s current tip, which may have moved on by
the time this job runs.

## Local builds

`custom/Dockerfile` starts `ARG BASE_IMAGE=ghcr.io/the-mentor/cbox-agent-claude:latest` /
`FROM ${BASE_IMAGE}` (the agent image from `images/`, `docs/design/agent-images.md`; it replaced
`cbox-base` as the default). The `justfile` exposes that arg as `CBOX_BASE_IMAGE` (default the same
`:latest`), so `just build`/`just build-image` build only `custom/`, on the published base,
pulling a fresh copy of it each time (`--pull`). That `--pull` is conditional on the base
reference containing a `/` — a registry reference like `ghcr.io/the-mentor/cbox-base:latest` — and
not applied to a bare local tag like `cbox-base`, because Docker would otherwise try to pull that
tag from Docker Hub instead of using the one just built locally.

`just build-local` builds the claude agent image from `images/` locally (`agent-claude` in
`images/docker-bake.hcl`, tagged `cbox-agent-claude:dev`), then runs `build-image` with
`CBOX_BASE_IMAGE` forced to that local tag — it always uses the locally built image, ignoring any
`CBOX_BASE_IMAGE` already set in the environment. Reach for it when changing `images/` itself,
since a change there has nothing to test against until it's built. (Before the agent images it
built `base/` into `cbox-base`; `just build-base` still does that, for `base/` and `base-rust/`.)

`just build`/`just build-image` do honor an environment `CBOX_BASE_IMAGE`, so
`CBOX_BASE_IMAGE=ghcr.io/the-mentor/cbox-agent-claude:pr-<n> just build` tries a PR's published
agent image before it merges, and `CBOX_BASE_IMAGE=ghcr.io/the-mentor/cbox-base:latest just build`
builds on the old Claude-bundled base.

To boot a box on a locally built image rather than the published one: `just build-local && just
build-cbox && just up` (`just up-dev` always builds against the published base).

## Errors and recovery

| Case | Behaviour |
| --- | --- |
| Weekly build fails | The failing image's `:latest` is left alone (if only `base-rust/` failed, `cbox-base`'s has already moved — see below), and GitHub emails the failure. Re-run through `workflow_dispatch`. |
| A bad upstream release gets baked into `:latest` | Pin a dated tag with `CBOX_BASE_IMAGE=ghcr.io/the-mentor/cbox-agent-claude:<date> just build` (`agent-images.yml` writes dated tags too; `cbox-base:<date>` for the old base). |
| The release's image job fails | The release and binaries exist without `:vX.Y.Z`. Re-run the failed job. |
| One architecture fails | That image's `merge` doesn't run, so none of its tags move. The architecture that did build leaves an untagged image behind. |
| `base-rust/` fails after `base/` pushed | `cbox-base`'s tags have already moved; `cbox-base-rust`'s haven't. Re-run the failed `rust` jobs. |
| Fork or Dependabot PR | The base and agent images build without pushing, and `custom-image` builds on `cbox-agent-claude:latest`. |
| Weekly and release runs overlap | Both push `:latest`, and the last one wins. Both build commits on `main`. This is accepted. |
| Stale PR tags, dated tags, untagged images | Not cleaned up. A cleanup workflow can come later if storage matters. |

## One-time setup

GHCR creates a new package as private on its first push. After that first push, make `cbox-base`
and `cbox-base-rust` public in each package's own settings, so pulls need no login. Make `cbox-agent-claude` (and the other agent images) public too, so
fork PRs can still build `custom/` against it.

Rollout, in order:
1. On the implementation PR, confirm `:pr-<n>` built multi-arch and `custom-image` passed.
2. Merge, then make the `cbox-base` package public in its GHCR package settings.
3. Right after merge, run `base-image.yml` via `workflow_dispatch` to publish `latest` and a
   dated tag — nothing has pushed `:latest` yet at this point.
4. Until `:latest` exists, `just build`/`just up-dev` can't pull a base to build against; use
   `just build-local` instead (for the agent images, see `docs/design/agent-images.md`).

## Not covered

- Cleaning up old PR/dated/untagged tags.
- Publishing `cbox-custom`.
- Running the image jobs under `just ci-local` (it only runs `cbox`'s own Linux build).
