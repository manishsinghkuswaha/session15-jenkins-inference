#!/bin/sh
set -eu
. ./ci/common.sh

# Send tests through stdin: no agent-workspace bind mount is required.
docker run --rm -i "$S15_IMAGE" python - < tests/test_app.py

cleanup() {
  result=$?
  trap - EXIT
  if [ "$result" -ne 0 ]; then
    docker logs "$S15_APP_CONTAINER" >&2 || true
  fi
  docker rm -f "$S15_APP_CONTAINER" >/dev/null 2>&1 || true
  exit "$result"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# No host port is published. The check executes inside this API container.
docker run -d --name "$S15_APP_CONTAINER" "$S15_IMAGE"
docker exec -i "$S15_APP_CONTAINER" python - < tests/smoke_test.py
