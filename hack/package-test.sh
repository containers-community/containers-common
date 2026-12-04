#!/usr/bin/env bash
# Runs test/package.bats for the built deb on every distribution it is for:
#   hack/package-test.sh <dist dir>
# Each distribution runs in a docker container (needs network access to its mirrors).
# IMAGES overrides the images, separated by spaces; DOCKER_ARGS adds arguments to
# docker run (e.g. proxy settings).
set -euo pipefail

read -r -a images <<<"${IMAGES:-docker.io/library/debian:12 docker.io/library/debian:13 docker.io/library/ubuntu:24.04 docker.io/library/ubuntu:26.04}"
dir="$(cd "$(dirname "$0")/.." && pwd)"
dist="$(realpath "$1")"
debs=("${dist}"/containers-common_*_all.deb)
if [[ "${#debs[@]}" -ne 1 || ! -f "${debs[0]}" ]]; then
  echo "expected one containers-common deb in ${dist}" >&2
  exit 1
fi
status=0
for image in "${images[@]}"; do
  echo "=== ${image}" >&2
  IMAGE="${image}" DEB="${debs[0]}" bats "${dir}/test/package.bats" || status=1
done
exit "${status}"
