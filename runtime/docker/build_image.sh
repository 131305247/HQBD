#!/bin/bash
# Build the shared HQBD runtime image.
#
# Prerequisite: a base simulation image must already exist locally under
# hqbd/base-sim:v1.0.0.  Point HQBD_BASE_IMAGE at another local tag if needed.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE="${HQBD_AGENT_IMAGE:-hqbd/agent-runtime:v1}"
BASE="${HQBD_BASE_IMAGE:-hqbd/base-sim:v1.0.0}"

if ! docker image inspect "$BASE" >/dev/null 2>&1; then
    echo "error: base image $BASE is missing" >&2
    echo "provide a local base simulation image or set HQBD_BASE_IMAGE=<image>" >&2
    exit 1
fi

docker build --build-arg "BASE_IMAGE=$BASE" \
    -f "$HERE/agent-runtime/Dockerfile" -t "$IMAGE" "$HERE/agent-runtime"
echo "built $IMAGE"
