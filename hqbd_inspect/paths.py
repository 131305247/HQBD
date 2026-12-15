"""Filesystem layout for v0.2.2.

The dataset is built once into ``data/`` and then driven entirely by JSONL.
``materials/`` holds the per-task task directory (environment + hidden tests)
that the scorer uploads *after* the solver has finished.
"""

from __future__ import annotations

import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

#: HQBD v0.2.0 root (the directory that contains ``tasks/``).
HQBD_ROOT = Path(
    os.environ.get("HQBD_V020_ROOT", ROOT.parent / "HQBD_agent_oss_v0.2.0")
).resolve()

#: Extracted original datasets (CVDP v1.1.0 + HWE).
EXTRACTED_ROOT = Path(
    os.environ.get(
        "HQBD_EXTRACTED_ROOT", ROOT.parent / "原版数据集" / "extracted"
    )
).resolve()

CVDP_DATASET = EXTRACTED_ROOT / "cvdp-benchmark-dataset-real"
HEAVY_BUNDLES = CVDP_DATASET / "cvdp_v1.1.0_agentic_heavy_code_generation_public"

DATA = ROOT / "data"
COMPOSE = ROOT / "compose"
MATERIALS = ROOT / "materials"
WORKSPACES = ROOT / "workspaces"
LOGS = ROOT / "logs"
RUNS = ROOT / "runs"

#: Runtime image for all CVDP splits.  Override at build time if you publish
#: the image under a registry prefix (the name is baked into data/*.jsonl and
#: compose files, so it must be set before running build_dataset.py).
CVDP_IMAGE = os.environ.get("HQBD_CVDP_IMAGE", "hqbd/cvdp-agent:v1")

# Per-call output cap for model generation.  This is not an evaluation budget
# (there is no message/token/time/working limit); it only has to be large
# enough that a reasoning model can emit a complete SystemVerilog file in one
# answer.  A CVDP multi-file answer plus reasoning easily exceeds 16K, where
# the reasoning block alone can consume the whole budget and leave the
# completion empty.
MAX_OUTPUT_TOKENS = int(os.environ.get("HQBD_MAX_OUTPUT_TOKENS", "64000"))

#: Splits that run on the OSS toolchain in this package's image.
RUNNABLE_SPLITS = (
    "cvdp_agentic",
    "hwe",
    "cvdp_nonagentic",
    "cvdp_comprehension",
    "cvdp_heavy",
)

#: Splits that are registered and classified, but need a licensed EDA
#: simulator (CVDP commercial) or VCS (OpenTitan HWE).  Their data,
#: instructions and native harnesses are present; the runner refuses to
#: execute them because the images/tools are not redistributable.
NONRUNNABLE_SPLITS = (
    "cvdp_agentic_eda",
    "cvdp_nonagentic_eda",
    "cvdp_heavy_eda",
    "hwe_opentitan",
)

ALL_SPLITS = RUNNABLE_SPLITS + NONRUNNABLE_SPLITS

#: Backwards-compatible name used by the dataset builder: every registered
#: split, runnable or not.
SPLITS = ALL_SPLITS


def split_path(split: str) -> Path:
    return DATA / f"{split}.jsonl"


def material_dir(split: str, task_id: str) -> Path:
    return MATERIALS / split / task_id


def compose_path(name: str) -> Path:
    return COMPOSE / name
