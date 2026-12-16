# Runtime image for every CVDP split (99 agentic + 302 non-agentic + 77 heavy).
#
# It is the CVDP v1.1.0 open-source simulation image plus the extra tooling the
# agent loop uses.  Build the base image first from the public CVDP repository:
#
#   docker build -f docker/Dockerfile.sim -t nvidia/cvdp-sim:v1.0.0 .
#
# then build this layer:
#
#   docker build -f docker/cvdp-agent/Dockerfile -t hqbd/cvdp-agent:v1 docker/cvdp-agent
#
# If you publish the image under a registry prefix, rebuild the dataset with
# HQBD_CVDP_IMAGE=<registry>/cvdp-agent:v1 so the name is written into
# data/*.jsonl and compose/.
FROM nvidia/cvdp-sim:v1.0.0

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# Optional: bake the Claude Code CLI into the image.  HQBD's native react()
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
