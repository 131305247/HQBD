"""Filesystem layout for HQBD v0.2.3.

The dataset is stored as self-contained task bundles::

    tasks/<split>/<id>/task.json       question content (+ optional runtime)
    tasks/<split>/<id>/tests/          hidden verifier tests
    tasks/<split>/<id>/compose.yaml    optional task-specific compose file
    tasks/<split>/<id>/...             existing instruction/environment files

Shared runtime files live under ``runtime/``: the default compose file, the
Docker build recipe, and the heavy task workspaces.  Unified configuration is
``config/hqbd.yaml``; credentials belong only in ``config/hqbd.local.yaml``.
"""

from __future__ import annotations

import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

#: Development-checkout root used as a fallback for ``config/hqbd.local.yaml``.
HQBD_ROOT = Path(
    os.environ.get("HQBD_V020_ROOT", ROOT.parent / "HQBD_agent_oss_v0.2.0")
).resolve()

CONFIG = ROOT / "config"
CONFIG_FILE = CONFIG / "hqbd.yaml"
CONFIG_EXAMPLE = CONFIG / "hqbd.example.yaml"
CONFIG_AGENTS = CONFIG / "agents"
CONFIG_MCP = CONFIG / "mcp"
CONFIG_SKILLS = CONFIG / "skills"
TASKS = ROOT / "tasks"
MANIFEST = TASKS / "manifest.json"
RUNTIME = ROOT / "runtime"
RUNTIME_COMPOSE = RUNTIME / "compose"
WORKSPACES = RUNTIME / "workspaces"
DOCKER = RUNTIME / "docker"
LOGS = ROOT / "logs"
RUNS = ROOT / "runs"

#: Runtime image for the non-commercial agent/non-agent code-generation tasks.
#: Override at build time if you publish the image under a registry prefix.
RUNTIME_IMAGE = os.environ.get("HQBD_RUNTIME_IMAGE", "hqbd/agent-runtime:v1")

# Per-call output cap for model generation.  This is not an evaluation budget
# (there is no message/token/time/working limit); it only has to be large
# enough that a reasoning model can emit a complete SystemVerilog file in one
# answer.  A multi-file answer plus reasoning easily exceeds 16K, where the
# reasoning block alone can consume the whole budget and leave the completion
# empty.
MAX_OUTPUT_TOKENS = int(os.environ.get("HQBD_MAX_OUTPUT_TOKENS", "64000"))

#: Four task classes formed by two independent dimensions:
#: ``category`` (agent / nonagent) and ``license`` (commercial / nocommercial).
SPLITS = (
    "agent_nocommercial",
    "agent_commercial",
    "nonagent_nocommercial",
    "nonagent_commercial",
)
ALL_SPLITS = SPLITS


def split_dir(split: str) -> Path:
    return TASKS / split


def task_dir(split: str, task_id: str) -> Path:
    return split_dir(split) / task_id


def task_json(split: str, task_id: str) -> Path:
    return task_dir(split, task_id) / "task.json"


def compose_path(name: str) -> Path:
    """Resolve a shared compose file name under ``runtime/compose``."""
    return RUNTIME_COMPOSE / name
