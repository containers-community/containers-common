#!/usr/bin/env bash
# Prints upstream's containers-common releases since MIN_VERSION as vX.Y.Z, oldest first.
# container-libs tags them common/vX.Y.Z next to the image/ and storage/ releases;
# release candidates and other pre-releases (a "-" in the tag) are skipped. Read from
# the Git tags, which need no API token.
set -euo pipefail

UPSTREAM="${UPSTREAM:-https://github.com/containers/container-libs}"
MIN_VERSION="${MIN_VERSION:-v0.68.0}"

tags="$(git ls-remote --tags --refs "${UPSTREAM}" 'refs/tags/common/v*' |
  sed -n 's#^.*refs/tags/common/\(v[0-9]*\.[0-9]*\.[0-9]*\)$#\1#p' | sort -V)"
if ! grep -qxF "${MIN_VERSION}" <<<"${tags}"; then
  echo "::error::${UPSTREAM} has no tag common/${MIN_VERSION}; the tag list is incomplete" >&2
  exit 1
fi
while read -r tag; do
  if [[ "$(printf '%s\n' "${MIN_VERSION}" "${tag}" | sort -V | head -1)" == "${MIN_VERSION}" ]]; then
    echo "${tag}"
  fi
done <<<"${tags}"
