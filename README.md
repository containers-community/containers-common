[![CI](https://github.com/containers-community/containers-common/actions/workflows/ci.yaml/badge.svg)](https://github.com/containers-community/containers-common/actions/workflows/ci.yaml)
[![Release](https://github.com/containers-community/containers-common/actions/workflows/release.yaml/badge.svg)](https://github.com/containers-community/containers-common/actions/workflows/release.yaml)
[![Current Release](https://img.shields.io/github/release/containers-community/containers-common.svg?logo=github)](https://github.com/containers-community/containers-common/releases/latest)

# containers-common (community build)

Community-maintained Debian and Ubuntu package of the containers-common configuration
files from [container-libs](https://github.com/containers/container-libs): the default
`containers.conf`, `storage.conf`, `registries.conf`, `policy.json` and `seccomp.json`
that podman, buildah and skopeo read. **These are not official releases.** The files are
upstream's, unchanged, and not supported by the upstream maintainers.

## Why this exists

Podman 6 reads its defaults from `/usr/share/containers/` and needs the configuration of
containers-common 0.68 or newer. Debian 12 and 13 and Ubuntu 24.04 and 26.04 ship 0.50 to
0.66 in `golang-github-containers-common`. This package provides every upstream release
from 0.68 on. It contains configuration files only, no binaries, and installs on every
architecture.

RHEL 9 and its rebuilds are not covered: their `containers-common` comes from the
distribution.

## Install

The package is published through the
[distribution](https://github.com/containers-community/distribution) repository. It
replaces `golang-github-containers-common` and provides it, so Debian's and Ubuntu's
packages that depend on it stay installed. It uses epoch 5, like Fedora's and RHEL's
containers-common.

- It installs upstream's defaults to `/usr/share/containers/`. Your own files in
  `/etc/containers/` still win, including the `registries.conf` of
  `golang-github-containers-image`.
- The 0.68 defaults leave the storage driver and runroot to the library, which older
  tools don't understand ("runroot must be set"). The package therefore removes podman
  older than 5.7, buildah older than 1.42 and skopeo older than 1.21 from your
  distribution, such as Ubuntu 24.04's podman 4.9; install current ones, for example
  from [podman-container-tools-community](https://github.com/podman-container-tools-community/distribution).
- Ubuntu 26.04's `containers-storage` stays installed; this package takes over its
  `/usr/share/containers/storage.conf`.

## Verify a package

Download the `.deb`, `checksums.txt` and `checksums.txt.sigstore.json` from the release.
The examples use `v0.68.1`.

```sh
cosign verify-blob \
  --certificate-identity https://github.com/containers-community/containers-common/.github/workflows/release.yaml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --bundle checksums.txt.sigstore.json \
  checksums.txt
sha256sum --check --ignore-missing checksums.txt
gh attestation verify containers-common_0.68.1_all.deb --repo containers-community/containers-common
```

## Which versions are released

Every upstream containers-common release (`common/vX.Y.Z` tags of container-libs) from
v0.68.0 on, within hours of its release.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
