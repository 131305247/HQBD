"""Inspect ``Task`` definitions for the four HQBD v0.2.3 classes.

A class is the combination of two independent labels:

* ``category``: ``agent`` or ``nonagent``
* ``license``: ``commercial`` or ``nocommercial``

Records marked ``runnable: false`` remain registered in ``tasks/<split>/<id>/``
and keep their bundle files, but :func:`build_task` only executes runnable
records.
Non-agent non-commercial records mix generation and comprehension modes and
are dispatched per sample; every runnable sample carries its own sandbox spec.
"""

from __future__ import annotations

import base64
from typing import Any

from inspect_ai import Task
from inspect_ai.dataset import MemoryDataset, Sample
from inspect_ai.util import SandboxEnvironmentSpec

from . import paths
from .agents import create_agent_solvers
from .dataset import load_split_rows
from .scorers import harness_scorer, nonagent_scorer
from .solvers import nonagent_dispatch, reset_workspace

SPLIT_DESCRIPTIONS = {
    "agent_nocommercial": "Agent tasks (runnable subset uses the OSS toolchain)",
    "agent_commercial": "Agent tasks requiring a licensed/commercial toolchain",
    "nonagent_nocommercial": "Non-agent generation + comprehension tasks (runnable on the OSS toolchain)",
    "nonagent_commercial": "Non-agent tasks requiring a licensed/commercial toolchain",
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
    if record["mode"] == "comprehension":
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


def _records(
    split: str,
    limit: int | None = None,
    ids: list[str] | None = None,
    *,
    include_nonrunnable: bool = False,
):
    rows = load_split_rows(split)
    if ids:
        wanted = set(ids)
        selected = [row for row in rows if row["id"] in wanted]
        missing = wanted - {row["id"] for row in selected}
        if missing:
            raise ValueError(f"unknown ids: {sorted(missing)}")
        if not include_nonrunnable:
            blocked = [row["id"] for row in selected if not row.get("runnable")]
            if blocked:
                raise ValueError(
                    f"{split}: non-runnable ids (licensed/commercial toolchain): "
                    f"{sorted(blocked)}"
                )
        rows = selected
    elif not include_nonrunnable:
        rows = [row for row in rows if row.get("runnable")]
    if limit is not None:
        rows = rows[:limit]
    if not rows:
        raise ValueError(
            f"{split}: no runnable samples here; all records are registered but "
            "need a licensed/commercial toolchain or an additional image"
        )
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
        raise ValueError(
            f"unknown split {split!r}; choose from {sorted(SPLIT_DESCRIPTIONS)}"
        )
    records = _records(split, limit=limit, ids=ids)
    samples = [_sample(record) for record in records]
    category = records[0]["category"]
    license_label = records[0]["license"]
    if any(record["category"] != category for record in records):
        raise ValueError(f"{split}: mixed categories")
    if any(record["license"] != license_label for record in records):
        raise ValueError(f"{split}: mixed license labels")

    all_rows = load_split_rows(split)
    common: dict[str, Any] = {
        "dataset": MemoryDataset(samples, name=f"hqbd_{split}"),
        "name": f"hqbd_{split}",
        "version": "0.2.3",
        "metadata": {
            "split": split,
            "description": SPLIT_DESCRIPTIONS[split],
            "category": category,
            "license": license_label,
            "runnable": True,
            "registered_count": len(all_rows),
            "runnable_count": len(records),
            "agent": agent if category == "agent" else None,
        },
        "fail_on_error": False,
        "continue_on_fail": True,
    }

    if category == "agent":
        return Task(
            solver=[reset_workspace(), *create_agent_solvers(agent, agent_args)],
            scorer=harness_scorer(),
            **common,
        )

    return Task(
        solver=[nonagent_dispatch()],
        scorer=nonagent_scorer(),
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
    selected = list(splits) if splits is not None else list(paths.SPLITS)
    unknown = set(selected) - set(SPLIT_DESCRIPTIONS)
    if unknown:
        raise ValueError(f"unknown splits: {sorted(unknown)}")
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
