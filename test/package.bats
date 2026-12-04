#!/usr/bin/env bats
# Installs the built deb over the distribution's podman, skopeo and buildah in a container
# of IMAGE and checks that it replaced golang-github-containers-common, removed the tools
# too old for its configuration and left the rest working. Run by hack/package-test.sh; DEB is the package's path,
# DOCKER_ARGS adds arguments to docker run (e.g. proxy settings).

load helpers

setup_file() {
  CONTAINER="containers-common-test-$$"
  export CONTAINER
  # shellcheck disable=SC2086 # DOCKER_ARGS is split on purpose
  docker run -d --privileged --name "${CONTAINER}" ${DOCKER_ARGS:-} -v "${DEB}:/tmp/containers-common.deb:ro" \
    "${IMAGE}" sleep infinity >/dev/null
  in_container 'export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq podman skopeo buildah >/dev/null
    apt-get install -y -qq /tmp/containers-common.deb >/dev/null'
}

teardown_file() {
  docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true
}

in_container() {
  docker exec "${CONTAINER}" bash -ec "$1"
}

@test "containers-common is installed with epoch 5" {
  run in_container "dpkg-query -W -f '\${Version}' containers-common"
  [ "${status}" -eq 0 ]
  [[ "${output}" == 5:* ]]
}

@test "golang-github-containers-common is gone" {
  run in_container "dpkg-query -W -f '\${db:Status-Status}' golang-github-containers-common"
  [[ "${status}" -ne 0 || "${output}" != installed ]]
}

@test "the defaults in /usr/share/containers are ours" {
  for file in containers.conf storage.conf registries.conf policy.json seccomp.json registries.d/default.yaml; do
    run in_container "dpkg-query -S /usr/share/containers/${file}"
    [ "${status}" -eq 0 ]
    expect_output "containers-common: /usr/share/containers/${file}"
  done
}

@test "the dependencies of the installed packages are satisfied" {
  run in_container 'apt-get check'
  [ "${status}" -eq 0 ]
}

@test "podman, buildah and skopeo read the configuration where they are new enough" {
  # shellcheck disable=SC2016 # expanded by dpkg-query
  run in_container 'dpkg-query -W -f "\${db:Status-Status}" podman'
  if [[ "${output}" != installed ]]; then
    skip "the distribution's podman is too old and was removed"
  fi
  run in_container 'podman info --format "{{.Store.GraphRoot}} {{.Store.GraphDriverName}}"'
  [ "${status}" -eq 0 ]
  [[ "${output}" == *"/var/lib/containers/storage overlay" ]]
  run in_container 'buildah info >/dev/null && skopeo --policy /usr/share/containers/policy.json --version'
  [ "${status}" -eq 0 ]
}

@test "removing the package leaves the distribution's packages installable again" {
  # shellcheck disable=SC2016 # expanded by dpkg-query
  run in_container 'export DEBIAN_FRONTEND=noninteractive
    apt-get install -y -qq golang-github-containers-common >/dev/null 2>&1
    dpkg-query -W -f "\${db:Status-Status}" golang-github-containers-common'
  [ "${status}" -eq 0 ]
  expect_output installed
}
