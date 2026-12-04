# AGENTS.md

This repository builds and publishes a community Debian/Ubuntu package of the
containers-common configuration files from upstream
[container-libs](https://github.com/containers/container-libs). It holds build and
release configuration only.

Humans and agents follow the same rules. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) before
making any change and follow it, in particular:

- [Rules](CONTRIBUTING.md#rules)
- [AI guidance](CONTRIBUTING.md#ai-guidance)
- [How the build works](CONTRIBUTING.md#how-the-build-works)
- [Reproduce locally](CONTRIBUTING.md#reproduce-locally)
- [Tests](CONTRIBUTING.md#tests)
- [CI and release workflows](CONTRIBUTING.md#ci-and-release-workflows)

## Agent-specific notes

- Ask for clarification only when the intended change, or its effect on releases and
  signing, cannot be inferred from the request and the repository.
- Keep the layout in line with netavark and aardvark-dns.
- When build, test or workflow behaviour changes, update `CONTRIBUTING.md`, not this
  file and not `README.md`.
- Do not add yourself as a co-author or add any assisted-by, co-developed-by or similar
  trailer to commits.
- Leave the commit message and replies to review comments to the human author, and
  remind them to disclose AI use in the pull request description.
