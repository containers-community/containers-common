# Contributing

Thanks for helping out! This repository builds and publishes a community build of the
containers-common configuration files from upstream
[container-libs](https://github.com/containers/container-libs) as a Debian/Ubuntu
package. It holds build and release configuration only. Changes to the configuration
itself belong [upstream](https://github.com/containers/container-libs).

These guidelines apply to everyone, whether a change is written by hand or with the help
of AI tools. Coding agents read the same rules through [`AGENTS.md`](AGENTS.md).

## Reporting a problem

- **Something wrong with our package or releases**: open an
  [issue](https://github.com/podman-container-tools-community/containers-common/issues/new) here. Tell
  us the version, your distribution and what you ran.
- **A problem with the configuration itself**: check whether it also happens with
  upstream's defaults on Fedora and, if it does, report it upstream.
- **A security issue**: don't open a public issue; use GitHub's private vulnerability
  reporting for this repository.

## What we accept

- Fixes and improvements to the packaging and workflows.
- Tests and documentation.

We don't accept changes to upstream's files or packages built from anything other than
the unmodified upstream release. Dependency updates are handled by Renovate.

## Making a change

1. For anything larger than a small fix, open an issue first.
2. Fork the repository and work on a branch.
3. Sign off every commit (`git commit -s`) to certify the
   [Developer Certificate of Origin](https://developercertificate.org/).
4. Open a pull request. Say what you changed, why, and how you tested it, and whether
   you used AI tools (see [AI guidance](#ai-guidance)).

Every pull request builds the newest release of each minor version, runs the package
tests against it and lints the repository.

## Rules

- Work through pull requests; never push to `main`. Sign off every commit.
- Follow the layout of [netavark](https://github.com/podman-container-tools-community/netavark) and
  [aardvark-dns](https://github.com/podman-container-tools-community/aardvark-dns): same workflow and
  step structure, script interfaces and wording, differing only where a configuration
  package needs it.
- Never use a cache in a release.
- Pin everything. Actions by commit SHA with a version comment, tools in
  `mise.toml`/`mise.lock`. Renovate runs on Fridays (Europe/Berlin) with a 7-day minimum
  release age and automerges everything but major updates.
- Runners are `ubuntu-26.04`.
- apt gets the package through the
  [distribution](https://github.com/podman-container-tools-community/distribution) repository, which
  lists the `.deb` assets of every release. Renaming or removing a package asset breaks
  its index there.
- The signing identity is `release.yaml@refs/heads/main` for `checksums.txt`;
  `release.yaml` must keep running on `main` only.
- Pull requests that only change Markdown build nothing (`ci.yaml` skips `test`).
- Keep `README.md` user-facing; everything for contributors belongs in this file.

## AI guidance

Using AI tools to help write your pull request is acceptable, but as the author you are
responsible for understanding every change. If you used AI tools to prepare your pull
request, disclose it in the description. Something like "This PR was written in part with
the assistance of generative AI" is enough.

Listing an AI tool as co-author, co-signing commits with an AI tool, or adding an
`Assisted-by`, `Co-developed-by` or similar trailer is not allowed. The `Signed-off-by`
line is yours: it certifies the DCO.

The commit message and the pull request description are how you tell maintainers and
other contributors why a change is made. Don't let AI write the commit message: it tends
to become a wall of text with code-level details that misses the original motivation. A
pull request with such a description is not reviewed until that is fixed.

Don't leave the first review of AI-generated changes to the reviewers. Review and test
them yourself before you open the pull request. Reviewers may ask about AI-assisted code,
and if you can't explain why a change was made, the pull request is closed.

Answer review comments yourself, without AI tools. Reviewers want to talk with you, not
with generated replies. If you don't engage with the reviewers directly, the pull request
is closed.

## Development

### Layout

The workflows check this repository out to `.build/` inside an upstream checkout.

```
.goreleaser.yaml                     package, checksum and signing configuration
hack/upstream-releases.sh            upstream releases to build (common/vX.Y.Z tags)
hack/package-test.sh                 runs test/package.bats on Debian and Ubuntu
test/                                bats tests
.github/actions/setup/               hide .build/ from Git, tag the checkout, install the mise tools
.github/workflows/test.yaml          build one release, run the package tests
.github/workflows/ci.yaml            pull requests: test.yaml for the newest release per minor
.github/workflows/lint.yaml          pull requests: super-linter
.github/workflows/sync.yaml          schedule and main: tag new releases, dispatch release.yaml on main
.github/workflows/release.yaml       dispatch on main with a version: test.yaml, release, publish
.github/linters/                     actionlint and zizmor configuration for super-linter
renovate.json                        action and mise tool updates
mise.toml, mise.lock                 goreleaser, cosign, bats
```

### How the build works

- Upstream tags containers-common releases `common/vX.Y.Z` in container-libs; our
  releases and tags are `vX.Y.Z`. The workflows check out upstream at
  `common/<version>` into the workspace root and this repository into `.build/`. The
  setup action hides `.build/` from Git, adds a local `<version>` tag for goreleaser,
  fills the version into the `Provides` line marked `# provides:` in
  `.goreleaser.yaml` (goreleaser does not template dependencies) and installs the tools
  with mise.
- Nothing is compiled. goreleaser's nfpm builds one `all` deb from upstream's files:
  `containers.conf`, `storage.conf`, `registries.conf`, `policy.json`,
  `registries.d/default.yaml` and `seccomp.json` in `/usr/share/containers/`, upstream's
  vendor drop-in `storage.conf.d/00-vendor.conf` (overlay driver) and the directories
  upstream's spec creates. Upstream's man pages are not included.
- The package is named `containers-common` with epoch 5. It conflicts with, replaces and
  provides `golang-github-containers-common (= <version>)`, so Debian's skopeo
  (`>> 0.49`) and buildah (`>> 0.66`) accept it, replaces `containers-storage` for
  `/usr/share/containers/storage.conf`, and breaks podman `<< 6:5.7`, buildah `<< 3:1.42`
  and skopeo `<< 2:1.21`, which fail on the 0.68 defaults with "runroot must be set"
  (tested with Ubuntu 24.04 and 26.04, and our podman 5.3 in the distribution smoke
  test). The epochs are those of our tool packages; every distribution version (epoch
  0) falls below them, including the ones new enough.
- goreleaser signs `checksums.txt` with cosign (keyless) and the package with the GPG
  key from the `GPG_PRIVATE_KEY` and `GPG_PASSPHRASE` secrets.

### Tests

[`test.yaml`](.github/workflows/test.yaml) builds one release without publishing, then
[`hack/package-test.sh`](hack/package-test.sh) runs [`test/package.bats`](test/package.bats)
in privileged Debian 12/13 and Ubuntu 24.04/26.04 containers: it installs the
distribution's podman, buildah and skopeo, then our package, and checks that it replaced
`golang-github-containers-common`, that every remaining dependency is satisfied, that the
remaining podman, buildah and skopeo read the configuration, and that the distribution's
package can be installed back.

Locally, with Docker and [mise](https://mise.jdx.dev), from the upstream checkout after
a build:

```sh
mise exec -C .build -- .build/hack/package-test.sh dist
```

`IMAGES` picks the images, `DOCKER_ARGS` adds arguments to `docker run` (e.g. proxy
settings).

### Reproduce locally

```sh
git clone --branch common/v0.68.1 https://github.com/containers/container-libs
cd container-libs
git clone https://github.com/podman-container-tools-community/containers-common .build
printf '/.build/\n/dist/\n' >> .git/info/exclude
git tag v0.68.1
sed -i 's/ # provides: (= VERSION)$/ (= 0.68.1)/' .build/.goreleaser.yaml
mise install -C .build
GITHUB_REPOSITORY=podman-container-tools-community/containers-common GITHUB_REPOSITORY_OWNER=podman-container-tools-community \
  mise exec -C .build -- goreleaser release --config .build/.goreleaser.yaml --clean --skip=publish,sign
```

### CI and release workflows

- [`ci.yaml`](.github/workflows/ci.yaml) runs `test.yaml` on pull requests for the
  newest release of every minor version. Its `fail` job is the single required check: it
  is skipped when everything passed and fails when a job failed or was cancelled.
- [`sync.yaml`](.github/workflows/sync.yaml) runs every 6 hours, on every push to `main`
  and on demand. For every upstream release from `v0.68.0` on that has no published
  release here yet, it creates the tag on the repository's first commit and dispatches
  [`release.yaml`](.github/workflows/release.yaml) on `main`, at most
  `MAX_RELEASES_PER_RUN` per run (repository variable, default 10).
- `release.yaml` runs on `main` only, takes the version, runs `test.yaml`, creates the
  draft release with the package, signatures and attestations, and publishes it. Its
  `distribution` job starts `publish.yaml` in the distribution repository with a token of
  the organization's GitHub App (secrets `APP_AUTOMATION_CLIENT_ID` and
  `APP_AUTOMATION_PRIVATE_KEY`); it is skipped while those are not set, and the
  distribution's schedule picks the release up.
- `sync.yaml` does nothing until the repository variable `RELEASES_ENABLED` is `true`.
  Starting releases by hand:

  ```sh
  gh workflow run release.yaml --ref main -f version=v0.68.1
  ```
