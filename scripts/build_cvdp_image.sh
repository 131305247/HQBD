#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${CVDP_AGENT_IMAGE:-hqbd/cvdp-agent:v1}"

docker build \
  -f "$ROOT/harness/cvdp/Dockerfile.agent" \
  -t "$IMAGE" \
  "$ROOT"

echo "built $IMAGE"
