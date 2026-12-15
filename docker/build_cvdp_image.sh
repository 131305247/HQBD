#!/bin/bash
# Build the shared CVDP runtime image.
#
# Prerequisite: nvidia/cvdp-sim:v1.0.0 must already exist.  Build it once from
# the CVDP v1.1.0 repository (docker/Dockerfile.sim).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE="${CVDP_AGENT_IMAGE:-hqbd/cvdp-agent:v1}"
BASE="${CVDP_SIM_IMAGE:-nvidia/cvdp-sim:v1.0.0}"

if ! docker image inspect "$BASE" >/dev/null 2>&1; then
    echo "error: base image $BASE is missing" >&2
    echo "build it from the CVDP v1.1.0 repo: docker build -f docker/Dockerfile.sim -t $BASE ." >&2
    exit 1
fi

docker build -f "$HERE/cvdp-agent/Dockerfile" -t "$IMAGE" "$HERE/cvdp-agent"
echo "built $IMAGE"
