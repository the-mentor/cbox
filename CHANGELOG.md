# Changelog

## [0.1.32](https://github.com/the-mentor/cbox/compare/v0.1.31...v0.1.32) (2026-12-01)


### Features

* agent-free base image and per-agent images, built and published by CI ([#160](https://github.com/the-mentor/cbox/issues/160)) ([c8a770c](https://github.com/the-mentor/cbox/commit/c8a770c9c4a1b86c0126c6f91a35184d6bedfcd7))

## [0.1.31](https://github.com/the-mentor/cbox/compare/v0.1.30...v0.1.31) (2026-11-22)


### Features

* **cbox:** run the image's sandbox-agent by default, falling back to claude ([#173](https://github.com/the-mentor/cbox/issues/173)) ([b6ed2b4](https://github.com/the-mentor/cbox/commit/b6ed2b485127ac349c22438703a9dffa7bd67042))

## [0.1.30](https://github.com/the-mentor/cbox/compare/v0.1.29...v0.1.30) (2026-11-21)


### Bug Fixes

* raise the box's host-side open-file limit to 16384 ([#169](https://github.com/the-mentor/cbox/issues/169)) ([74abdaf](https://github.com/the-mentor/cbox/commit/74abdaff5fe8f300a2932a808f52d50cf08d2bcd))

## [0.1.29](https://github.com/the-mentor/cbox/compare/v0.1.28...v0.1.29) (2026-11-10)


### Features

* add cbox completion command ([#155](https://github.com/the-mentor/cbox/issues/155)) ([97e2776](https://github.com/the-mentor/cbox/commit/97e277642a008d0f446f5a8c0dcf02b8e604f552))

## [0.1.28](https://github.com/the-mentor/cbox/compare/v0.1.27...v0.1.28) (2026-11-08)


### Bug Fixes

* write profiles.toml in a fixed order: [default] first, then image, env, secrets, sizes ([#156](https://github.com/the-mentor/cbox/issues/156)) ([4e1090f](https://github.com/the-mentor/cbox/commit/4e1090f52dac38119fbc0ce4c68b6cc5ad1c7667))

## [0.1.27](https://github.com/the-mentor/cbox/compare/v0.1.26...v0.1.27) (2026-11-08)


### Features

* environment variables in profiles ([#154](https://github.com/the-mentor/cbox/issues/154)) ([ceabfa1](https://github.com/the-mentor/cbox/commit/ceabfa163229b11e9f7e011012ede52b732ddc33))

## [0.1.26](https://github.com/the-mentor/cbox/compare/v0.1.25...v0.1.26) (2026-11-08)


### Bug Fixes

* keep just up, exec, down, list and up-dev arguments whole ([#148](https://github.com/the-mentor/cbox/issues/148)) ([f1710a9](https://github.com/the-mentor/cbox/commit/f1710a93cd5c326e75c80e9a7c90a535417d69fe))

## [0.1.25](https://github.com/the-mentor/cbox/compare/v0.1.24...v0.1.25) (2026-11-08)


### Features

* profiles (cbox profile, cbox up --profile) ([#145](https://github.com/the-mentor/cbox/issues/145)) ([25ba94e](https://github.com/the-mentor/cbox/commit/25ba94ec9913dac2247a7674ad72d0433b64b518))

## [0.1.24](https://github.com/the-mentor/cbox/compare/v0.1.23...v0.1.24) (2026-11-08)


### Features

* add Windows Credential Manager secret store for WSL ([#141](https://github.com/the-mentor/cbox/issues/141)) ([4a76738](https://github.com/the-mentor/cbox/commit/4a76738492b8f2126e2293cd5ad2ce5f35d49404))

## [0.1.23](https://github.com/the-mentor/cbox/compare/v0.1.22...v0.1.23) (2026-11-06)


### Features

* add cbox secret management (create, list, edit, delete, up --secret NAME) ([#135](https://github.com/the-mentor/cbox/issues/135)) ([ff6e446](https://github.com/the-mentor/cbox/commit/ff6e4464c2d08d0364892ee63a5782eb5969c3c3))

## [0.1.22](https://github.com/the-mentor/cbox/compare/v0.1.21...v0.1.22) (2026-11-06)


### Features

* **cbox:** upgrade boxlite to 0.11.0 ([#131](https://github.com/the-mentor/cbox/issues/131)) ([80a3149](https://github.com/the-mentor/cbox/commit/80a31497b04bb30376c39fe76b41a816463bfe83))

## [0.1.21](https://github.com/the-mentor/cbox/compare/v0.1.20...v0.1.21) (2026-11-06)


### Features

* add cbox-base-rust image for developing cbox ([#123](https://github.com/the-mentor/cbox/issues/123)) ([bcd6942](https://github.com/the-mentor/cbox/commit/bcd6942570741dfd3e787a205978ca6703d23cff))


### Bug Fixes

* **ci:** build the macOS binary on macos-15, macos-14 is retired ([#127](https://github.com/the-mentor/cbox/issues/127)) ([ebb3412](https://github.com/the-mentor/cbox/commit/ebb34125df8e8b533cba5e707d25a90f05a05c95))

## [0.1.20](https://github.com/the-mentor/cbox/compare/v0.1.19...v0.1.20) (2026-11-05)


### Features

* disable Claude commit/PR attribution via built-in attribution setting ([#124](https://github.com/the-mentor/cbox/issues/124)) ([791cd1e](https://github.com/the-mentor/cbox/commit/791cd1e5397389389784b00b4d59162a4926d7c7))

## [0.1.19](https://github.com/the-mentor/cbox/compare/v0.1.18...v0.1.19) (2026-11-05)


### Features

* show each box's disk usage as a SIZE column in cbox list ([#121](https://github.com/the-mentor/cbox/issues/121)) ([a71f3b7](https://github.com/the-mentor/cbox/commit/a71f3b7e811dfc17ff56c191370c95ab6eece3b2))

## [0.1.18](https://github.com/the-mentor/cbox/compare/v0.1.17...v0.1.18) (2026-11-05)


### Features

* **agentgateway:** upgrade to v1.7.0 ([#117](https://github.com/the-mentor/cbox/issues/117)) ([b8067f4](https://github.com/the-mentor/cbox/commit/b8067f42a30e0e36caca6ccd5736d6d40affdf14))

## [0.1.17](https://github.com/the-mentor/cbox/compare/v0.1.16...v0.1.17) (2026-10-28)


### Features

* **cbox:** upgrade boxlite to 0.10.8 ([#115](https://github.com/the-mentor/cbox/issues/115)) ([9483931](https://github.com/the-mentor/cbox/commit/9483931c862a295314165ffb7cc916b325f79300))

## [0.1.16](https://github.com/the-mentor/cbox/compare/v0.1.15...v0.1.16) (2026-10-22)


### Bug Fixes

* **deps:** bump webpki-roots to 1.0.10 and rustls-webpki to 0.103.16 to distrust compromised eMudhra CAs ([#109](https://github.com/the-mentor/cbox/issues/109)) ([393739f](https://github.com/the-mentor/cbox/commit/393739fa0ba22111d3bcfa114db61f031ad8e82c))

## [0.1.15](https://github.com/the-mentor/cbox/compare/v0.1.14...v0.1.15) (2026-10-21)


### Features

* **cbox:** upgrade boxlite to 0.10.7 and remove clean-cache ([#105](https://github.com/the-mentor/cbox/issues/105)) ([21d104d](https://github.com/the-mentor/cbox/commit/21d104d5a8f572bd4a33cec8e5bc24067e6ade99))

## [0.1.14](https://github.com/the-mentor/cbox/compare/v0.1.13...v0.1.14) (2026-10-12)


### Bug Fixes

* **base:** install pre-commit as a uv tool so its deps don't clash with Debian's packaging ([#96](https://github.com/the-mentor/cbox/issues/96)) ([6ab03eb](https://github.com/the-mentor/cbox/commit/6ab03eb4f8191ebe38ec097c700230fc94ca2f90))

## [0.1.13](https://github.com/the-mentor/cbox/compare/v0.1.12...v0.1.13) (2026-10-11)


### Features

* **custom:** override default plugins via CBOX_MARKETPLACES/CBOX_PLUGINS in .env ([#94](https://github.com/the-mentor/cbox/issues/94)) ([f875456](https://github.com/the-mentor/cbox/commit/f8754568d74aacb5f7d386fc76a9434f62b8fde4))

## [0.1.12](https://github.com/the-mentor/cbox/compare/v0.1.11...v0.1.12) (2026-10-07)


### Features

* **custom:** bake in plugins from private marketplaces ([#88](https://github.com/the-mentor/cbox/issues/88)) ([5221b4e](https://github.com/the-mentor/cbox/commit/5221b4ed45c4ad689790ad115b117ee5111224f3))

## [0.1.11](https://github.com/the-mentor/cbox/compare/v0.1.10...v0.1.11) (2026-10-04)


### Bug Fixes

* **cbox:** stop the hookfwd drain test racing on ETXTBSY ([#85](https://github.com/the-mentor/cbox/issues/85)) ([936e23b](https://github.com/the-mentor/cbox/commit/936e23b9647d11a8aa45d01293d181f08c3a5e87))

## [0.1.10](https://github.com/the-mentor/cbox/compare/v0.1.9...v0.1.10) (2026-10-04)


### Bug Fixes

* **cbox:** renew an expiring MITM CA when a box starts ([#82](https://github.com/the-mentor/cbox/issues/82)) ([481e7ae](https://github.com/the-mentor/cbox/commit/481e7aec5615e44de024789b2aad8ef852e80848)), closes [#81](https://github.com/the-mentor/cbox/issues/81)

## [0.1.9](https://github.com/the-mentor/cbox/compare/v0.1.8...v0.1.9) (2026-09-30)


### Performance Improvements

* **base:** drop build caches and share oh-my-posh themes ([#79](https://github.com/the-mentor/cbox/issues/79)) ([c4ec9a1](https://github.com/the-mentor/cbox/commit/c4ec9a12c9476cfd8d2ab6cb3425c812d8472d74))

## [0.1.8](https://github.com/the-mentor/cbox/compare/v0.1.7...v0.1.8) (2026-09-30)


### Features

* **base:** bump uv to 0.12.21 and install pre-commit ([#77](https://github.com/the-mentor/cbox/issues/77)) ([91d5e7c](https://github.com/the-mentor/cbox/commit/91d5e7cda2d48a36fa51f33051647d408cda56ba))

## [0.1.7](https://github.com/the-mentor/cbox/compare/v0.1.6...v0.1.7) (2026-09-30)


### Bug Fixes

* **cbox:** sweep unused disk images on up --force ([#74](https://github.com/the-mentor/cbox/issues/74)) ([ea4e05b](https://github.com/the-mentor/cbox/commit/ea4e05b1f470a47b1d5d85ab58275c3d954ab4f8))

## [0.1.6](https://github.com/the-mentor/cbox/compare/v0.1.5...v0.1.6) (2026-09-29)


### Bug Fixes

* **agentgateway:** allow the admin UI playgrounds through CORS ([#72](https://github.com/the-mentor/cbox/issues/72)) ([492a94b](https://github.com/the-mentor/cbox/commit/492a94b4e9db5147cd22c5b76264156a32475005))

## [0.1.5](https://github.com/the-mentor/cbox/compare/v0.1.4...v0.1.5) (2026-09-28)


### Bug Fixes

* **cbox:** delete the box home on down ([#69](https://github.com/the-mentor/cbox/issues/69)) ([3ad5a31](https://github.com/the-mentor/cbox/commit/3ad5a31c5d3ba0cd66fc765ba325c62679bad601))

## [0.1.4](https://github.com/the-mentor/cbox/compare/v0.1.3...v0.1.4) (2026-09-28)


### Features

* **ci:** build and publish the cbox-base image ([#67](https://github.com/the-mentor/cbox/issues/67)) ([d2ae43a](https://github.com/the-mentor/cbox/commit/d2ae43a25549ffed5d1e708ed9cd673892610ba8))

## [0.1.3](https://github.com/the-mentor/cbox/compare/v0.1.2...v0.1.3) (2026-09-27)


### Features

* **image:** bake the no-ai-attribution plugin into the box ([#65](https://github.com/the-mentor/cbox/issues/65)) ([c9d0a3e](https://github.com/the-mentor/cbox/commit/c9d0a3e1f7deb6fbcc20d709bbc65532e0bf6df0))

## [0.1.2](https://github.com/the-mentor/cbox/compare/v0.1.1...v0.1.2) (2026-09-27)


### Features

* **justfile:** add just version to print the installed cbox version ([#63](https://github.com/the-mentor/cbox/issues/63)) ([c372f64](https://github.com/the-mentor/cbox/commit/c372f64d54ccfe333cb4872cf2e219aa96050956))

## [0.1.1](https://github.com/the-mentor/cbox/compare/v0.1.0...v0.1.1) (2026-09-27)


### Bug Fixes

* **ci:** always build on release PR merges so releases get binaries ([#60](https://github.com/the-mentor/cbox/issues/60)) ([bc1f377](https://github.com/the-mentor/cbox/commit/bc1f3771ff2aa2bf00f9c1257fbbf87ef3f03f86))

## [0.1.0](https://github.com/the-mentor/cbox/compare/v0.1.0...v0.1.0) (2026-09-27)


### Continuous Integration

* run release after ci passes on main, cut the first release ([#58](https://github.com/the-mentor/cbox/issues/58)) ([8b5f8d4](https://github.com/the-mentor/cbox/commit/8b5f8d40f4d7868edaca68f261c208501d286c78))
