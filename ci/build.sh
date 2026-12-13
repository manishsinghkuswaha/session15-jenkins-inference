#!/bin/sh
set -eu
. ./ci/common.sh
revision=$(git rev-parse HEAD)
printf 'Building %s from commit %s\n' "$S15_IMAGE" "$revision"
docker build --pull \
  --label "org.opencontainers.image.revision=$revision" \
  --tag "$S15_IMAGE" .
