# Shared runtime image for HQBD evaluation tasks.
#
# It extends a base simulation image with the tooling needed by the agent loop.
# The base image must exist locally under hqbd/base-sim:v1.0.0 (or pass a
# different tag with --build-arg BASE_IMAGE=<image>).  Build this layer with:
#
#   docker/build_image.sh
#
# or directly:
#
#   docker build -f docker/agent-runtime/Dockerfile -t hqbd/agent-runtime:v1 \
#       docker/agent-runtime
#
# If publishing under another registry prefix, rebuild or rewrite the dataset
# image references with HQBD_RUNTIME_IMAGE=<registry>/agent-runtime:v1.
ARG BASE_IMAGE=hqbd/base-sim:v1.0.0
FROM ${BASE_IMAGE}

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# Optional: bake the Claude Code CLI into the image.  The native react()
# agent does not need it; the official inspect-swe claude_code() agent can use
# it (version="auto") or fetch its own binary.
# Build with --build-arg INSTALL_CLAUDE_CODE=0 to leave the image agent-free.
ARG INSTALL_CLAUDE_CODE=1
ARG CLAUDE_CODE_VERSION=2.1.330
RUN if [ "$INSTALL_CLAUDE_CODE" != "0" ]; then \
        npm install -g --no-audit --no-fund \
            "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}"; \
    fi

WORKDIR /code
