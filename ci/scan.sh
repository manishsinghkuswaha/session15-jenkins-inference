#!/bin/sh
set -eu
. ./ci/common.sh
cleanup() {
  result=$?
  trap - EXIT
  docker rm -f "$S15_SCAN_CONTAINER" >/dev/null 2>&1 || true
  exit "$result"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# This trusted class scanner accesses the same engine as the build agent.
# A read-only socket mount does NOT make Docker API operations read-only.
docker run --rm --name "$S15_SCAN_CONTAINER" \
  --mount type=bind,source=/var/run/docker.sock,target=/var/run/docker.sock,readonly \
  --mount type=volume,source=s15-jenkins-trivy-cache,target=/root/.cache/trivy \
  aquasec/trivy:0.77.0 image \
  --image-src docker \
  --scanners vuln \
  --severity HIGH,CRITICAL \
  --exit-code 1 \
  --timeout 10m \
  "$S15_IMAGE"
