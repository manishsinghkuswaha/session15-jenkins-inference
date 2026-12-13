# Sourced from the repository root by each stage script.
: "${JOB_NAME:?Run this script from the configured Jenkins job}"
: "${BUILD_NUMBER:?Run this script from the configured Jenkins job}"
S15_RUN_KEY=$(printf '%s' "${JOB_NAME}:${BUILD_NUMBER}" | sha256sum | cut -c1-16)
S15_IMAGE="s15-inference:build-${S15_RUN_KEY}"
S15_APP_CONTAINER="s15-api-${S15_RUN_KEY}"
S15_SCAN_CONTAINER="s15-scan-${S15_RUN_KEY}"
export S15_RUN_KEY S15_IMAGE S15_APP_CONTAINER S15_SCAN_CONTAINER
