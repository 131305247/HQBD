"""Inspect ``Task`` definitions for the v0.2.3 splits.

Splits that share one container image (CVDP agentic / non-agentic) use
``compose/cvdp.yaml``.  Non-agentic sets it at the Task level; agentic and
heavy put it on the ``Sample`` so heavy can use a per-task compose.  All
identical sample configs are deduplicated by Inspect's sandbox startup, so
the shared CVDP compose is still initialised only once.
"""

from __future__ import annotations

import base64
from typing import Any

from inspect_ai import Task
from inspect_ai.dataset import MemoryDataset, Sample
from inspect_ai.util import SandboxEnvironmentSpec

from . import paths
from .agents import create_agent_solvers
from .scorers import harness_scorer, rubric_scorer
from .solvers import (
    comprehension_solve,
    nonagent_solve,
    reset_workspace,
)
from .util import read_jsonl

SPLIT_DESCRIPTIONS = {
    # Runnable on the OSS toolchain.
    "cvdp_agentic": "CVDP v1.1.0 agentic code generation (OSS simulator)",
    "hwe": "HWE-bench published tasks (no OpenTitan/VCS)",
    "cvdp_nonagentic": "CVDP v1.1.0 non-agentic code generation",
    "cvdp_comprehension": "CVDP v1.1.0 non-agentic code comprehension",
    "cvdp_heavy": "CVDP v1.1.0 heavy agentic code generation",
    # Registered and classified, but requires licensed tools.
    "cvdp_agentic_eda": "CVDP commercial agentic (licensed Cadence EDA required)",
    "cvdp_nonagentic_eda": "CVDP commercial non-agentic (licensed Cadence EDA required)",
    "cvdp_heavy_eda": "CVDP commercial heavy agentic (licensed Cadence EDA required)",
    "hwe_opentitan": "OpenTitan HWE (Synopsys VCS required)",
}


def _sandbox(record: dict[str, Any]) -> SandboxEnvironmentSpec | None:
    if not record.get("compose"):
        return None
    return SandboxEnvironmentSpec("docker", str(paths.ROOT / record["compose"]))


def _file_uri(contents: str) -> str:
    """Encode sample file contents as an inline data URI.

    Inspect's ``resolve_sample_files`` treats a ``Sample.files`` value as a
    host path when that path exists.  An empty file (content ``""``) resolves
    to the current directory and would recursively copy the whole project
    into the sandbox.  A data URI is never interpreted as a path.
    """
    encoded = base64.b64encode(contents.encode("utf-8")).decode("ascii")
    return f"data:text/plain;base64,{encoded}"


def _sample(record: dict[str, Any]) -> Sample:
    execution = record["execution"]
    if execution == "comprehension":
        target = str(record.get("reference") or "")
        files: dict[str, str] = {}
    else:
        target = ""
        files = {
            rel: _file_uri(contents)
            for rel, contents in (record.get("context") or {}).items()
        }
    return Sample(
        id=record["id"],
        input=record["prompt"],
        target=target,
        metadata=dict(record),
        files=files,
        sandbox=_sandbox(record),
    )


def _records(split: str, limit: int | None = None, ids: list[str] | None = None):
    rows = read_jsonl(paths.split_path(split))
    if ids:
        wanted = set(ids)
        rows = [row for row in rows if row["id"] in wanted]
        missing = wanted - {row["id"] for row in rows}
        if missing:
            raise ValueError(f"unknown ids: {sorted(missing)}")
    if limit is not None:
        rows = rows[:limit]
    if not rows:
        raise ValueError(f"{split}: no samples (run build_dataset.py first)")
    return rows


def build_task(
    split: str,
    *,
    limit: int | None = None,
    ids: list[str] | None = None,
    agent: str = "hqbd",
    agent_args: dict[str, Any] | None = None,
) -> Task:
    if split not in SPLIT_DESCRIPTIONS:
        raise ValueError(f"unknown split {split!r}; choose from {sorted(SPLIT_DESCRIPTIONS)}")
    if split in paths.NONRUNNABLE_SPLITS:
        raise ValueError(
            f"{split}: registered but not runnable here; "
            f"{SPLIT_DESCRIPTIONS[split]}. Run with --splits all to evaluate "
            "the runnable splits and report these as skipped."
        )
    records = _records(split, limit=limit, ids=ids)
    samples = [_sample(record) for record in records]
    execution = records[0]["execution"]
    if any(record["execution"] != execution for record in records):
        raise ValueError(f"{split}: mixed execution modes")

    common: dict[str, Any] = {
        "dataset": MemoryDataset(samples, name=f"hqbd_{split}"),
        "name": f"hqbd_{split}",
        "version": "0.2.3",
        "metadata": {
            "split": split,
            "description": SPLIT_DESCRIPTIONS[split],
            "execution": execution,
            "task_type": records[0].get("task_type"),
            "toolchain": records[0].get("toolchain"),
            "runnable": True,
            "agent": agent if execution == "agent" else None,
        },
        "fail_on_error": False,
        "continue_on_fail": True,
    }

    if execution == "comprehension":
        return Task(
            solver=[comprehension_solve()],
            scorer=rubric_scorer(),
            **common,
        )

    if execution == "nonagent":
        return Task(
            solver=[nonagent_solve()],
            scorer=harness_scorer(),
            sandbox=SandboxEnvironmentSpec("docker", str(paths.COMPOSE / "cvdp.yaml")),
            **common,
        )

    return Task(
        solver=[reset_workspace(), *create_agent_solvers(agent, agent_args)],
        scorer=harness_scorer(),
        **common,
    )


def build_tasks(
    splits: list[str] | None = None,
    *,
    limit: int | None = None,
    ids: list[str] | None = None,
    agent: str = "hqbd",
    agent_args: dict[str, Any] | None = None,
) -> list[Task]:
    selected = list(splits) if splits is not None else list(paths.RUNNABLE_SPLITS)
    unknown = set(selected) - set(SPLIT_DESCRIPTIONS)
    if unknown:
        raise ValueError(f"unknown splits: {sorted(unknown)}")
    non_runnable = [s for s in selected if s in paths.NONRUNNABLE_SPLITS]
    if non_runnable:
        raise ValueError(
            "build_tasks() only executes runnable splits; pass the runnable "
            f"subset explicitly instead of {non_runnable}"
        )
    return [
        build_task(
            split,
            limit=limit,
            ids=ids,
            agent=agent,
            agent_args=agent_args,
        )
        for split in selected
    ]
