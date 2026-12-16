"""Build the v0.2.3 JSONL datasets and their task materials.

All 1289 original tasks are registered and classified.

Runnable on the OSS toolchain (773):

  cvdp_agentic        99  CVDP v1.1.0 agentic, OSS simulator (92 open +
                          7 commercial rows whose harness has an OSS service)
  hwe                172  HWE-bench, published images (no OpenTitan/VCS)
  cvdp_nonagentic    302  CVDP v1.1.0 non-agentic code generation, no commercial
  cvdp_comprehension 123  CVDP v1.1.0 non-agentic comprehension
  cvdp_heavy          77  CVDP v1.1.0 heavy agentic (75 OSS + 2 commercial rows
                          whose harness still has an open-source test service)

Registered, classified, but not runnable here (516):

  cvdp_agentic_eda     61  commercial CVDP agentic; licensed Cadence EDA verifier
  cvdp_nonagentic_eda 187  commercial CVDP non-agentic; licensed Cadence EDA
  cvdp_heavy_eda       23  commercial CVDP heavy; licensed Cadence EDA
  hwe_opentitan       245  OpenTitan HWE; Synopsys VCS

The non-runnable splits keep their instruction, initial files and native
harness under ``materials/``.  ``runnable``/``toolchain``/``requirements`` in
each JSONL record and the classification block in ``data/manifest.json`` make
the distinction explicit; ``runner.py`` only executes ``paths.RUNNABLE_SPLITS``.
"""

from __future__ import annotations

import datetime as _dt
import os
import shutil
import subprocess
import tomllib
from pathlib import Path
from typing import Any

from . import paths
from .harness import (
    harness_files,
    service_command,
    writable_services,
    write_harness,
)
from .util import (
    copy_tree,
    read_jsonl,
    read_tree,
    run,
    safe_relpath,
    sha256_file,
    sha256_text,
    write_json,
    write_jsonl,
    write_text,
)

CVDP_AGENTIC = paths.CVDP_DATASET / "cvdp_v1.1.0_agentic_code_generation_no_commercial.jsonl"
CVDP_AGENTIC_COMMERCIAL = paths.CVDP_DATASET / "cvdp_v1.1.0_agentic_code_generation_commercial.jsonl"
CVDP_NONAGENTIC = paths.CVDP_DATASET / "cvdp_v1.1.0_nonagentic_code_generation_no_commercial.jsonl"
CVDP_NONAGENTIC_COMMERCIAL = paths.CVDP_DATASET / "cvdp_v1.1.0_nonagentic_code_generation_commercial.jsonl"
CVDP_COMPREHENSION = paths.CVDP_DATASET / "cvdp_v1.1.0_nonagentic_code_comprehension.jsonl"
CVDP_HEAVY = paths.CVDP_DATASET / "cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl"
CVDP_HEAVY_COMMERCIAL = paths.CVDP_DATASET / "cvdp_v1.1.0_agentic_heavy_code_generation_commercial.jsonl"
HWE_FULL = paths.EXTRACTED_ROOT / "hwe-bench-dataset" / "hwe_bench_full.jsonl"

#: Coarse task type, independent of whether the task is runnable here.
TASK_TYPES = {
    "cvdp_agentic": "agentic_code_generation",
    "cvdp_agentic_eda": "agentic_code_generation",
    "cvdp_nonagentic": "nonagentic_code_generation",
    "cvdp_nonagentic_eda": "nonagentic_code_generation",
    "cvdp_comprehension": "code_comprehension",
    "cvdp_heavy": "heavy_agentic_code_generation",
    "cvdp_heavy_eda": "heavy_agentic_code_generation",
    "hwe": "issue_resolution",
    "hwe_opentitan": "issue_resolution",
}

TOOLCHAINS = {
    "cvdp_agentic": "oss",
    "cvdp_agentic_eda": "licensed_eda",
    "cvdp_nonagentic": "oss",
    "cvdp_nonagentic_eda": "licensed_eda",
    "cvdp_comprehension": "none",
    "cvdp_heavy": "oss",
    "cvdp_heavy_eda": "licensed_eda",
    "hwe": "oss",
    "hwe_opentitan": "vcs",
}

REQUIREMENTS = {
    "licensed_eda": (
        "Cadence Xcelium (xrun) + IMC license; set up an image containing "
        "__VERIF_EDA_IMAGE__ and point compose at it before running"
    ),
    "vcs": (
        "Synopsys VCS; the OpenTitan image was not published and must be "
        "built locally"
    ),
}

SUBMISSION_NOTE = (
    "\n\n## How your work is evaluated\n\n"
    "The hidden verifier runs the task's test harness against the files in your "
    "working directory. Do not only print a patch in your final message: apply "
    "every change directly to the working tree before you finish.\n"
)

NONAGENT_OUTPUT_NOTE = (
    "\n\n## Output format\n\n"
    "You have no tools. Return the complete final content of every requested "
    "file. Use this exact shape for each file and nothing else:\n\n"
    "### FILE: <relative/path>\n"
    "```systemverilog\n"
    "<complete file content>\n"
    "```\n"
)

#: The v0.2.0 task directories already embed this note in ``instruction.md``;
#: keep supplementary agentic tasks byte-compatible with them.
AGENTIC_SUBMISSION_NOTE = (
    "\n\n## How your work is evaluated\n\n"
    "The hidden verifier runs the task's test harness against the files in your "
    "working directory (`/code`). Do not only print a patch in your final "
    "message: apply every change directly to the files under `/code` before you "
    "finish.\n"
)

HWE_INSTRUCTION_NOTE = (
    "\n\n## Evaluation constraints\n\n"
    "Solve this task using only the files and tools already present in the task "
    "environment. Do not access the Internet or any external service, including "
    "GitHub, git remotes, package registries, search engines, or external APIs.\n"
)

HWE_TEST_SH = '''#!/bin/bash
set -u

REPO="/home/{repo}"
BASE_SHA="{base_sha}"
VERIFIER_DIR=/logs/verifier
mkdir -p "$VERIFIER_DIR"
echo 0 > "$VERIFIER_DIR/reward.txt"

# Prefer the base commit recorded inside the PR image; fall back to the
# dataset record when the image does not expose it.
for candidate in /home/base_commit.txt "/home/{repo}_base_commit.txt"; do
    if [ -f "$candidate" ]; then
        image_sha="$(cat "$candidate" 2>/dev/null || true)"
        if [ -n "$image_sha" ]; then
            BASE_SHA="$image_sha"
            break
        fi
    fi
done

cd "$REPO" || exit 1

if ! grep -q "HWE_BENCH_EXCLUDE" .git/info/exclude 2>/dev/null; then
cat >> .git/info/exclude << 'EXCLUDE'
# HWE_BENCH_EXCLUDE
.keep
build/
build*/
obj_dir/
sim_build/
jgproject/
_build/
scratch/
csrc/
simv
simv.*
simv.daidir/
DVEfiles/
ucli.key
transcript
*.vcd
*.fst
*.vlt
*.verilator_*
.claude/
.codex/
.aider*
*.log
*.swp
*~
*.bak
__pycache__/
.pytest_cache/
.venv/
.cache/
.Xil/
EXCLUDE
fi

# Capture the agent's workspace before resetting to the base commit.
git -c core.fileMode=false add -A >/dev/null 2>&1 || true
git -c core.fileMode=false diff "$BASE_SHA" --cached --no-ext-diff --no-color \\
    > /tmp/model.patch || true

# Restore the baseline. The published image already ran prepare_script at build
# time and committed the result as the baseline commit, with git history and
# submodule metadata flattened. Re-running prepare here would try to clone
# submodules into non-empty directories and fail.
git reset --hard "$BASE_SHA" >/dev/null 2>&1 || true
git clean -fd >/dev/null 2>&1 || true

# Re-apply the agent's changes and run the hidden test.
if [ -s /tmp/model.patch ]; then
    git apply --whitespace=nowarn /tmp/model.patch || exit 1
fi

bash /tests/tb_script.sh > "$VERIFIER_DIR/tb.log" 2>&1
tb_rc=$?
cat "$VERIFIER_DIR/tb.log"

python3 /tests/check_reward.py "$VERIFIER_DIR/tb.log" "$tb_rc"
exit $?
'''

HWE_CHECK_REWARD = '''#!/usr/bin/env python3
import json
import sys
from pathlib import Path

log_path = Path(sys.argv[1])
tb_rc = int(sys.argv[2])
expected = json.loads(Path("/tests/expected_tests.json").read_text(encoding="utf-8"))
text = log_path.read_text(encoding="utf-8", errors="replace") if log_path.is_file() else ""

results = {}
for line in text.splitlines():
    line = line.strip()
    if line.startswith("TEST:") and "..." in line:
        left, right = line.split("...", 1)
        name = left[len("TEST:"):].strip()
        status = right.strip().split()[0] if right.strip() else ""
        results[name] = status.upper()

missing = [name for name in expected if results.get(name) != "PASS"]
reward = 1 if tb_rc == 0 and not missing else 0
Path("/logs/verifier/reward.txt").write_text(f"{reward}\\n", encoding="utf-8")
print(json.dumps({"tb_rc": tb_rc, "expected": expected, "results": results, "reward": reward}))
sys.exit(0 if reward else 1)
'''

HWE_SOLVE_SH = '''#!/bin/bash
set -euo pipefail
cd /home/{repo}
git apply --whitespace=nowarn <<'PATCH_EOF'
{fix_patch}
PATCH_EOF
'''


def _local_images() -> set[str]:
    try:
        result = subprocess.run(
            ["docker", "images", "--format", "{{.Repository}}:{{.Tag}}"],
            check=True,
            capture_output=True,
            text=True,
        )
    except Exception:
        return set()
    return {line.strip() for line in result.stdout.splitlines() if line.strip()}


def _hwe_image(image: str, local: set[str]) -> str:
    """Prefer an already-retagged local image for the same PR tag."""
    tag = image.rsplit(":", 1)[-1]
    candidate = f"hqbd/hwe-agent:{tag}"
    return candidate if candidate in local else image


def _compose_cvdp() -> str:
    return (
        "services:\n"
        "  default:\n"
        f"    image: {paths.CVDP_IMAGE}\n"
        "    init: true\n"
        '    command: ["sleep", "infinity"]\n'
        "    network_mode: none\n"
        "    working_dir: /code\n"
        "    x-local: true\n"
    )


def _compose_service(image: str, workdir: str, extra: str = "") -> str:
    local = image.startswith("hqbd/")
    lines = [
        "services:",
        "  default:",
        f"    image: {image}",
        "    init: true",
        '    command: ["sleep", "infinity"]',
        "    network_mode: none",
        f"    working_dir: {workdir}",
    ]
    if local:
        lines.append("    x-local: true")
    if extra:
        lines.append(extra.rstrip())
    return "\n".join(lines) + "\n"


def _compose_heavy(task_id: str) -> str:
    """Compose file for one heavy task.

    The bind sources are written relative to this file (``compose/heavy/``) so
    the package can be moved or published without rewriting 77 YAML files.
    Docker Compose resolves relative host paths against the directory of the
    compose file, not the process cwd.
    """
    return (
        "services:\n"
        "  default:\n"
        f"    image: {paths.CVDP_IMAGE}\n"
        "    init: true\n"
        '    command: ["sleep", "infinity"]\n'
        "    network_mode: none\n"
        "    working_dir: /code\n"
        "    x-local: true\n"
        "    volumes:\n"
        f"      - ../../workspaces/heavy_base/{task_id}:/opt/hqbd/base:ro\n"
        f"      - ../../workspaces/heavy/{task_id}:/code\n"
    )


def _task_toml(path: Path) -> dict[str, Any]:
    with path.open("rb") as handle:
        return tomllib.load(handle)


def _clean_copy(source: Path, target: Path) -> None:
    copy_tree(source, target)


def _difficulty(categories: list[str]) -> str | None:
    for value in ("easy", "medium", "hard"):
        if value in categories:
            return value
    return None


def _category_id(categories: list[str]) -> str | None:
    return next((str(c) for c in categories if str(c).startswith("cid")), None)


def _write_native_harness(target: Path, harness: Any) -> None:
    """Preserve an unmodified CVDP harness for a licensed-EDA rerun.

    The original compose/Dockerfile reference ``__VERIF_EDA_IMAGE__``; they are
    data, not something this package can execute.  Keeping them under
    ``tests/native`` makes the registered task complete without pretending it
    is runnable on the OSS image.
    """
    files = harness_files(harness)
    if not files:
        raise ValueError(f"{target}: empty harness")
    for name, content in files.items():
        rel = safe_relpath(name)
        write_text(target / "tests" / "native" / rel, content)
    write_text(
        target / "tests" / "native" / "HQBD_README.md",
        "This is the original CVDP harness.  Its verifier needs the licensed "
        "EDA image (`__VERIF_EDA_IMAGE__`), which is not redistributed with "
        "this benchmark.  The task is registered for completeness and is "
        "marked `runnable: false` in the JSONL record.\n",
    )


def _record(
    *,
    task_id: str,
    split: str,
    source: str,
    execution: str,
    categories: list[str],
    image: str,
    workdir: str,
    compose: str,
    prompt: str,
    context: dict[str, str],
    output_files: list[str] | None = None,
    verifier: dict[str, Any] | None = None,
    reference: str | None = None,
    case_id: str | None = None,
    workspace: str | None = None,
    initial_workspace: str | None = None,
    commercial: bool = False,
    runnable: bool | None = None,
    toolchain: str | None = None,
) -> dict[str, Any]:
    is_runnable = split in paths.RUNNABLE_SPLITS if runnable is None else runnable
    chain = toolchain or TOOLCHAINS[split]
    return {
        "id": task_id,
        "split": split,
        "source": source,
        "task_type": TASK_TYPES[split],
        "execution": execution,
        "toolchain": chain,
        "runnable": is_runnable,
        "commercial": commercial,
        "difficulty": _difficulty(categories),
        "category_id": _category_id(categories),
        "requirements": None if is_runnable else REQUIREMENTS[chain],
        "categories": categories,
        "image": image,
        "workdir": workdir,
        "compose": compose,
        "prompt": prompt,
        "context": context,
        "output_files": output_files or [],
        "verifier": verifier,
        "reference": reference,
        "case_id": case_id,
        "workspace": workspace,
        "initial_workspace": initial_workspace,
    }


def _agentic_record(
    *,
    task_id: str,
    categories: list[str],
    image: str,
    workdir: str,
    prompt: str,
    context: dict[str, str],
    commercial: bool = False,
) -> dict[str, Any]:
    return _record(
        task_id=task_id,
        split="cvdp_agentic",
        source="CVDP",
        execution="agent",
        categories=categories,
        image=image,
        workdir=workdir,
        compose="compose/cvdp.yaml",
        prompt=prompt,
        context=context,
        verifier={
            "task_dir": f"materials/cvdp_agentic/{task_id}",
            "tests": "tests",
            "script": "test.sh",
        },
        commercial=commercial,
    )


def _agentic_task_id(row_id: str) -> str:
    """Map a CVDP row id to the v0.2.0 task-directory name.

    ``cvdp_agentic_8b10b_codec_0001`` -> ``cvdp__hqbd_agentic_8b10b_codec_0001``
    """
    return "cvdp__hqbd_" + row_id.removeprefix("cvdp_")


def _supplementary_agentic(row: dict[str, Any]) -> dict[str, Any] | None:
    """Materialise a runnable commercial row that v0.2.0 did not package.

    v0.2.0's ``tasks/`` tree covers every open row, but a handful of
    commercial rows still have an OSS simulator service in their harness.
    Only those are buildable here; rows whose only verifier is a ``build``
    service based on the licensed EDA image are skipped.
    """
    harness = harness_files(row.get("harness") or {})
    services = writable_services(
        harness.get("docker-compose.yml", ""), harness.get("Dockerfile", "")
    )
    if not any(service_command(service) for service in services):
        return None

    task_id = _agentic_task_id(str(row["id"]))
    target = paths.material_dir("cvdp_agentic", task_id)
    if target.exists():
        shutil.rmtree(target)
    context = {
        str(k): str(v) for k, v in (row.get("context") or {}).items() if v is not None
    }
    for name, content in context.items():
        write_text(target / "environment" / name, content)
    system = str(row.get("system_message") or "").strip()
    prompt = str(row.get("prompt") or "").strip()
    instruction = (f"{system}\n\n{prompt}" if system else prompt) + AGENTIC_SUBMISSION_NOTE
    write_text(target / "instruction.md", instruction)
    write_harness(target, row.get("harness") or {})
    return _agentic_record(
        task_id=task_id,
        categories=list(row.get("categories") or []),
        image=paths.CVDP_IMAGE,
        workdir="/code",
        prompt=instruction,
        context=context,
        commercial=True,
    )


def build_cvdp_agentic(local: set[str]) -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    packaged: set[str] = set()
    commercial_ids = {
        _agentic_task_id(str(row["id"]))
        for row in read_jsonl(CVDP_AGENTIC_COMMERCIAL)
    }
    for task_dir in sorted((paths.HQBD_ROOT / "tasks").glob("cvdp__*")):
        meta = _task_toml(task_dir / "task.toml")
        env = meta.get("environment", {})
        image = str(env.get("docker_image", paths.CVDP_IMAGE))
        workdir = str(env.get("workdir", "/code"))
        target = paths.material_dir("cvdp_agentic", task_dir.name)
        _clean_copy(task_dir, target)
        context = read_tree(target / "environment")
        prompt = (target / "instruction.md").read_text(encoding="utf-8")
        packaged.add(task_dir.name)
        records.append(
            _agentic_record(
                task_id=task_dir.name,
                categories=list(meta.get("metadata", {}).get("categories", [])),
                image=image,
                workdir=workdir,
                prompt=prompt,
                context=context,
                commercial=task_dir.name in commercial_ids,
            )
        )

    for row in read_jsonl(CVDP_AGENTIC_COMMERCIAL):
        task_id = _agentic_task_id(str(row["id"]))
        if task_id in packaged:
            continue
        record = _supplementary_agentic(row)
        if record is not None:
            records.append(record)
    return records


def _is_oss_harness(harness: Any) -> bool:
    files = harness_files(harness)
    services = writable_services(
        files.get("docker-compose.yml", ""), files.get("Dockerfile", "")
    )
    return any(service_command(service) for service in services)


def build_cvdp_agentic_eda() -> list[dict[str, Any]]:
    """Register commercial agentic rows whose verifier needs licensed EDA."""
    records: list[dict[str, Any]] = []
    for row in read_jsonl(CVDP_AGENTIC_COMMERCIAL):
        if _is_oss_harness(row.get("harness") or {}):
            continue  # already in cvdp_agentic
        task_id = _agentic_task_id(str(row["id"]))
        context = {
            str(k): str(v) for k, v in (row.get("context") or {}).items()
            if v is not None
        }
        target = paths.material_dir("cvdp_agentic_eda", task_id)
        if target.exists():
            shutil.rmtree(target)
        for name, content in context.items():
            write_text(target / "environment" / safe_relpath(name), content)
        system = str(row.get("system_message") or "").strip()
        prompt = str(row.get("prompt") or "").strip()
        instruction = (
            f"{system}\n\n{prompt}" if system else prompt
        ) + AGENTIC_SUBMISSION_NOTE
        write_text(target / "instruction.md", instruction)
        _write_native_harness(target, row.get("harness") or {})
        records.append(
            _record(
                task_id=task_id,
                split="cvdp_agentic_eda",
                source="CVDP",
                execution="agent",
                categories=list(row.get("categories") or []),
                image="",
                workdir="/code",
                compose="",
                prompt=instruction,
                context=context,
                verifier={
                    "mode": "licensed_eda",
                    "task_dir": f"materials/cvdp_agentic_eda/{task_id}",
                    "harness": "tests/native",
                },
                commercial=True,
            )
        )
    return records


def build_nonagentic_eda() -> list[dict[str, Any]]:
    """Register commercial non-agentic rows (licensed EDA verifier)."""
    records: list[dict[str, Any]] = []
    for row in read_jsonl(CVDP_NONAGENTIC_COMMERCIAL):
        task_id = f"cvdp_nonagentic__{row['id']}"
        prompt = str(row["input"].get("prompt") or "")
        context = {
            str(k): str(v)
            for k, v in (row["input"].get("context") or {}).items()
            if v is not None
        }
        output_files = [str(k) for k in (row["output"].get("context") or {})]
        target = paths.material_dir("cvdp_nonagentic_eda", task_id)
        if target.exists():
            shutil.rmtree(target)
        for name, content in context.items():
            write_text(target / "environment" / safe_relpath(name), content)
        write_text(target / "instruction.md", prompt + NONAGENT_OUTPUT_NOTE)
        _write_native_harness(target, row.get("harness") or {})
        records.append(
            _record(
                task_id=task_id,
                split="cvdp_nonagentic_eda",
                source="CVDP",
                execution="nonagent",
                categories=list(row.get("categories") or []),
                image="",
                workdir="/code",
                compose="",
                prompt=prompt,
                context=context,
                output_files=output_files,
                verifier={
                    "mode": "licensed_eda",
                    "task_dir": f"materials/cvdp_nonagentic_eda/{task_id}",
                    "harness": "tests/native",
                },
                commercial=True,
            )
        )
    return records


def build_hwe(local: set[str]) -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    for task_dir in sorted((paths.HQBD_ROOT / "tasks").glob("hwe__*")):
        meta = _task_toml(task_dir / "task.toml")
        env = meta.get("environment", {})
        image = _hwe_image(str(env.get("docker_image", "")), local)
        workdir = str(env.get("workdir", "/home"))
        target = paths.material_dir("hwe", task_dir.name)
        _clean_copy(task_dir, target)
        prompt = (target / "instruction.md").read_text(encoding="utf-8")
        compose_rel = f"compose/hwe/{task_dir.name}.yaml"
        write_text(
            paths.ROOT / compose_rel,
            _compose_service(image, workdir),
        )
        records.append(
            _record(
                task_id=task_dir.name,
                split="hwe",
                source="HWE",
                execution="agent",
                categories=list(meta.get("metadata", {}).values()),
                image=image,
                workdir=workdir,
                compose=compose_rel,
                prompt=prompt,
                context={},
                verifier={
                    "task_dir": f"materials/hwe/{task_dir.name}",
                    "tests": "tests",
                    "script": "test.sh",
                },
            )
        )
    return records


def _hwe_id(row: dict[str, Any]) -> str:
    return (
        f"hwe__{str(row['org']).lower()}__{str(row['repo']).lower()}"
        f"__{row['number']}"
    )


def build_hwe_opentitan() -> list[dict[str, Any]]:
    """Register the OpenTitan HWE tasks (Synopsys VCS, no public image)."""
    records: list[dict[str, Any]] = []
    for row in read_jsonl(HWE_FULL):
        if str(row.get("repo")) != "opentitan":
            continue
        task_id = _hwe_id(row)
        repo = "opentitan"
        base_sha = str((row.get("base") or {}).get("sha") or "")
        if not base_sha:
            raise ValueError(f"{task_id}: missing base sha")
        target = paths.material_dir("hwe_opentitan", task_id)
        if target.exists():
            shutil.rmtree(target)
        write_text(
            target / "instruction.md",
            str(row.get("problem_statement") or "").rstrip() + HWE_INSTRUCTION_NOTE,
        )
        write_text(target / "environment" / ".keep", "")
        write_text(
            target / "tests" / "test.sh",
            HWE_TEST_SH.format(repo=repo, base_sha=base_sha),
            executable=True,
        )
        write_text(
            target / "tests" / "tb_script.sh",
            str(row.get("tb_script") or ""),
            executable=True,
        )
        prepare = str(row.get("prepare_script") or "")
        if prepare:
            write_text(target / "tests" / "prepare_script.sh", prepare, executable=True)
        expected = sorted((row.get("f2p_tests") or {}).keys())
        if not expected:
            expected = sorted((row.get("fixed_tests") or {}).keys())
        write_json(target / "tests" / "expected_tests.json", expected)
        write_text(
            target / "tests" / "check_reward.py",
            HWE_CHECK_REWARD,
            executable=True,
        )
        write_text(
            target / "solution" / "solve.sh",
            HWE_SOLVE_SH.format(repo=repo, fix_patch=str(row.get("fix_patch") or "")),
            executable=True,
        )
        records.append(
            _record(
                task_id=task_id,
                split="hwe_opentitan",
                source="HWE",
                execution="agent",
                categories=[],
                image="",
                workdir=f"/home/{repo}",
                compose="",
                prompt=str(row.get("problem_statement") or "").rstrip()
                + HWE_INSTRUCTION_NOTE,
                context={},
                verifier={
                    "mode": "vcs",
                    "task_dir": f"materials/hwe_opentitan/{task_id}",
                    "tests": "tests",
                    "script": "test.sh",
                },
            )
        )
    return records


def build_nonagentic() -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    for row in read_jsonl(CVDP_NONAGENTIC):
        task_id = f"cvdp_nonagentic__{row['id']}"
        prompt = str(row["input"].get("prompt") or "")
        context = {
            str(k): str(v)
            for k, v in (row["input"].get("context") or {}).items()
            if v is not None
        }
        output_files = [str(k) for k in (row["output"].get("context") or {})]
        target = paths.material_dir("cvdp_nonagentic", task_id)
        for name, content in context.items():
            write_text(target / "environment" / name, content)
        write_text(target / "instruction.md", prompt + NONAGENT_OUTPUT_NOTE)
        services = write_harness(target, row.get("harness") or {})
        records.append(
            _record(
                task_id=task_id,
                split="cvdp_nonagentic",
                source="CVDP",
                execution="nonagent",
                categories=list(row.get("categories") or []),
                image=paths.CVDP_IMAGE,
                workdir="/code",
                compose="compose/cvdp.yaml",
                prompt=prompt,
                context=context,
                output_files=output_files,
                verifier={
                    "task_dir": f"materials/cvdp_nonagentic/{task_id}",
                    "tests": "tests",
                    "script": "test.sh",
                    "services": len(services),
                },
            )
        )
    return records


def build_comprehension() -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    for row in read_jsonl(CVDP_COMPREHENSION):
        task_id = f"cvdp_comprehension__{row['id']}"
        prompt = str(row["input"].get("prompt") or "")
        context = {
            str(k): str(v)
            for k, v in (row["input"].get("context") or {}).items()
            if v is not None
        }
        reference = str(row["output"].get("response") or "")
        categories = list(row.get("categories") or [])
        case_id = next((c for c in categories if str(c).startswith("cid")), None)
        target = paths.material_dir("cvdp_comprehension", task_id)
        for name, content in context.items():
            write_text(target / "environment" / name, content)
        write_text(target / "instruction.md", prompt)
        write_text(target / "reference.txt", reference)
        records.append(
            _record(
                task_id=task_id,
                split="cvdp_comprehension",
                source="CVDP",
                execution="comprehension",
                categories=categories,
                image="",
                workdir="",
                compose="",
                prompt=prompt,
                context=context,
                reference=reference,
                case_id=case_id,
            )
        )
    return records


def _heavy_workspace(row: dict[str, Any], cache: Path) -> Path:
    """Materialise the heavy wrapper checkout into a public workspace tree.

    The bundle contains a *wrapper* repository.  When it has an ``external/``
    directory, that directory is the public project and the sibling ``docs/``
    tree is merged into it; otherwise the whole checkout is the workspace.
    """
    ref = str(row["context"]["repo"])
    commit = str(row["context"]["commit"])
    bundle = paths.HEAVY_BUNDLES / f"{ref}.bundle"
    if not bundle.is_file():
        raise FileNotFoundError(f"missing heavy bundle: {bundle}")
    key = sha256_text(f"{bundle}:{commit}")[:20]
    checkout = cache / key / "checkout"
    if not checkout.exists():
        checkout.parent.mkdir(parents=True, exist_ok=True)
        if checkout.exists():
            shutil.rmtree(checkout)
        run(["git", "clone", "--quiet", "--no-checkout", str(bundle), str(checkout)])
        run(["git", "-C", str(checkout), "checkout", "--quiet", commit])
    return checkout


def _make_heavy_base(
    row: dict[str, Any], task_id: str, cache: Path, root: Path
) -> Path:
    checkout = _heavy_workspace(row, cache)
    base = root / task_id
    if base.exists():
        shutil.rmtree(base)
    external = checkout / "external"
    if external.is_dir() and not external.is_symlink():
        shutil.copytree(external, base, symlinks=True)
        docs = checkout / "docs"
        if docs.is_dir():
            shutil.copytree(docs, base / "docs", symlinks=True, dirs_exist_ok=True)
    else:
        shutil.copytree(
            checkout,
            base,
            symlinks=True,
            ignore=shutil.ignore_patterns(".git"),
        )
    return base


def build_heavy() -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    commercial_ids = {str(row["id"]) for row in read_jsonl(CVDP_HEAVY_COMMERCIAL)}
    rows = read_jsonl(CVDP_HEAVY) + read_jsonl(CVDP_HEAVY_COMMERCIAL)
    cache = paths.WORKSPACES / "heavy_cache"
    for row in rows:
        # A commercial ``xrun`` service with no OSS counterpart goes to
        # cvdp_heavy_eda; it cannot run on the OSS image.
        if not _is_oss_harness(row.get("harness") or {}):
            continue
        task_id = f"cvdp_heavy__{row['id']}"
        _make_heavy_base(row, task_id, cache, paths.WORKSPACES / "heavy_base")
        mutable = paths.WORKSPACES / "heavy" / task_id
        mutable.mkdir(parents=True, exist_ok=True)

        prompt = str(row.get("system_message") or "").strip()
        if prompt:
            prompt += "\n\n"
        prompt += str(row.get("prompt") or "").strip() + SUBMISSION_NOTE
        target = paths.material_dir("cvdp_heavy", task_id)
        write_text(target / "instruction.md", prompt)
        services = write_harness(target, row.get("harness") or {})
        compose_rel = f"compose/heavy/{task_id}.yaml"
        write_text(paths.ROOT / compose_rel, _compose_heavy(task_id))
        records.append(
            _record(
                task_id=task_id,
                split="cvdp_heavy",
                source="CVDP",
                execution="agent",
                categories=list(row.get("categories") or []),
                image=paths.CVDP_IMAGE,
                workdir="/code",
                compose=compose_rel,
                prompt=prompt,
                context={},
                verifier={
                    "task_dir": f"materials/cvdp_heavy/{task_id}",
                    "tests": "tests",
                    "script": "test.sh",
                    "services": len(services),
                },
                workspace=f"workspaces/heavy/{task_id}",
                initial_workspace=f"workspaces/heavy_base/{task_id}",
                commercial=str(row["id"]) in commercial_ids,
            )
        )
    return records


def build_heavy_eda() -> list[dict[str, Any]]:
    """Register commercial heavy tasks and keep their initial workspace."""
    records: list[dict[str, Any]] = []
    cache = paths.WORKSPACES / "heavy_cache"
    for row in read_jsonl(CVDP_HEAVY_COMMERCIAL):
        if _is_oss_harness(row.get("harness") or {}):
            continue  # already runnable in cvdp_heavy
        task_id = f"cvdp_heavy__{row['id']}"
        _make_heavy_base(
            row, task_id, cache, paths.WORKSPACES / "heavy_base_eda"
        )
        prompt = str(row.get("system_message") or "").strip()
        if prompt:
            prompt += "\n\n"
        prompt += str(row.get("prompt") or "").strip() + SUBMISSION_NOTE
        target = paths.material_dir("cvdp_heavy_eda", task_id)
        if target.exists():
            shutil.rmtree(target)
        write_text(target / "instruction.md", prompt)
        _write_native_harness(target, row.get("harness") or {})
        records.append(
            _record(
                task_id=task_id,
                split="cvdp_heavy_eda",
                source="CVDP",
                execution="agent",
                categories=list(row.get("categories") or []),
                image="",
                workdir="/code",
                compose="",
                prompt=prompt,
                context={},
                verifier={
                    "mode": "licensed_eda",
                    "task_dir": f"materials/cvdp_heavy_eda/{task_id}",
                    "harness": "tests/native",
                },
                initial_workspace=f"workspaces/heavy_base_eda/{task_id}",
                commercial=True,
            )
        )
    return records


def _validate(records: list[dict[str, Any]]) -> None:
    ids: set[str] = set()
    for record in records:
        task_id = record["id"]
        if task_id in ids:
            raise ValueError(f"duplicate task id: {task_id}")
        ids.add(task_id)
        split = record["split"]
        if record["execution"] not in ("agent", "nonagent", "comprehension"):
            raise ValueError(f"{task_id}: bad execution")
        if record["runnable"] != (split in paths.RUNNABLE_SPLITS):
            raise ValueError(f"{task_id}: runnable flag does not match split")
        if record["toolchain"] != TOOLCHAINS[split]:
            raise ValueError(f"{task_id}: toolchain does not match split")
        if record["runnable"] and record.get("requirements"):
            raise ValueError(f"{task_id}: runnable task has requirements")
        if not record["runnable"] and not record.get("requirements"):
            raise ValueError(f"{task_id}: non-runnable task lacks requirements")

        if record["runnable"]:
            if record["execution"] != "comprehension":
                compose = paths.ROOT / record["compose"]
                if not compose.is_file():
                    raise FileNotFoundError(f"{task_id}: missing compose {compose}")
                verifier = record.get("verifier") or {}
                task_dir = paths.ROOT / verifier["task_dir"]
                if not (task_dir / verifier["tests"] / verifier["script"]).is_file():
                    raise FileNotFoundError(f"{task_id}: missing verifier script")
        else:
            verifier = record.get("verifier") or {}
            task_dir = paths.ROOT / verifier["task_dir"]
            if verifier.get("mode") == "licensed_eda":
                harness = task_dir / str(verifier.get("harness") or "")
                if not harness.is_dir() or not any(harness.iterdir()):
                    raise FileNotFoundError(f"{task_id}: missing native harness")
            elif verifier.get("mode") == "vcs":
                if not (
                    task_dir / verifier["tests"] / verifier["script"]
                ).is_file():
                    raise FileNotFoundError(f"{task_id}: missing verifier script")
            else:
                raise ValueError(f"{task_id}: unknown non-runnable mode")

        initial = record.get("initial_workspace")
        if initial and not (paths.ROOT / initial).is_dir():
            raise FileNotFoundError(f"{task_id}: missing workspace {initial}")

        for rel in record.get("context") or {}:
            parts = rel.split("/")
            if rel.startswith("/") or ".." in parts or "" in parts:
                raise ValueError(f"{task_id}: unsafe context path {rel}")
            if any(part.lower() == "solution" for part in parts):
                raise ValueError(f"{task_id}: solution leaked into context")


def _line_count(path: Path) -> int:
    return sum(1 for line in path.open(encoding="utf-8") if line.strip())


def _original_counts() -> dict[str, int]:
    """Number of tasks in each original source group.

    The nine registered splits partition these five groups, e.g.
    ``cvdp_agentic`` (99 runnable) + ``cvdp_agentic_eda`` (61) = 160.
    """
    return {
        "cvdp_agentic": _line_count(CVDP_AGENTIC)
        + _line_count(CVDP_AGENTIC_COMMERCIAL),
        "cvdp_nonagentic": _line_count(CVDP_NONAGENTIC)
        + _line_count(CVDP_NONAGENTIC_COMMERCIAL),
        "cvdp_comprehension": _line_count(CVDP_COMPREHENSION),
        "cvdp_heavy": _line_count(CVDP_HEAVY)
        + _line_count(CVDP_HEAVY_COMMERCIAL),
        "hwe": _line_count(HWE_FULL),
    }


def _count_by(rows: list[dict[str, Any]], field: str) -> dict[str, int]:
    counts: dict[str, int] = {}
    for row in rows:
        value = row.get(field)
        key = "null" if value is None else str(value).lower()
        counts[key] = counts.get(key, 0) + 1
    return dict(sorted(counts.items()))


def build_all(
    only: list[str] | None = None,
    *,
    skip_heavy: bool = False,
    limit: int | None = None,
) -> dict[str, int]:
    only = only or list(paths.ALL_SPLITS)
    local = _local_images()
    write_text(paths.COMPOSE / "cvdp.yaml", _compose_cvdp())

    heavy_splits = {"cvdp_heavy", "cvdp_heavy_eda"}
    builders = {
        "cvdp_agentic": lambda: build_cvdp_agentic(local),
        "hwe": lambda: build_hwe(local),
        "cvdp_nonagentic": build_nonagentic,
        "cvdp_comprehension": build_comprehension,
        "cvdp_heavy": build_heavy,
        "cvdp_agentic_eda": build_cvdp_agentic_eda,
        "cvdp_nonagentic_eda": build_nonagentic_eda,
        "cvdp_heavy_eda": build_heavy_eda,
        "hwe_opentitan": build_hwe_opentitan,
    }
    counts: dict[str, int] = {}
    for split in paths.ALL_SPLITS:
        if split not in only or (skip_heavy and split in heavy_splits):
            continue
        records = builders[split]()
        if limit:
            records = records[:limit]
        _validate(records)
        write_jsonl(paths.split_path(split), records)
        counts[split] = len(records)
        print(f"{split}: {len(records)}")

    # The manifest always describes every split present on disk, so rebuilding
    # one split does not drop the others from the index.
    manifest_counts: dict[str, int] = {}
    manifest_splits: dict[str, dict[str, Any]] = {}
    all_rows: list[dict[str, Any]] = []
    for split in paths.ALL_SPLITS:
        path = paths.split_path(split)
        if not path.is_file():
            continue
        rows = read_jsonl(path)
        count = len(rows)
        all_rows.extend(rows)
        manifest_counts[split] = count
        manifest_splits[split] = {
            "count": count,
            "runnable": split in paths.RUNNABLE_SPLITS,
            "task_type": TASK_TYPES[split],
            "execution": rows[0]["execution"] if rows else None,
            "toolchain": TOOLCHAINS[split],
            "sha256": sha256_file(path),
            "bytes": path.stat().st_size,
        }

    original_counts = _original_counts()
    runnable_counts = {
        split: count for split, count in manifest_counts.items()
        if split in paths.RUNNABLE_SPLITS
    }
    non_runnable_counts = {
        split: count for split, count in manifest_counts.items()
        if split in paths.NONRUNNABLE_SPLITS
    }
    manifest = {
        "version": "0.2.2",
        "generated_at": _dt.datetime.now(_dt.timezone.utc).isoformat(),
        "total": sum(manifest_counts.values()),
        "original_total": sum(original_counts.values()),
        "runnable_total": sum(runnable_counts.values()),
        "non_runnable_total": sum(non_runnable_counts.values()),
        "counts": manifest_counts,
        "runnable_counts": runnable_counts,
        "non_runnable_counts": non_runnable_counts,
        "original_counts": original_counts,
        "classification": {
            "by_task_type": _count_by(all_rows, "task_type"),
            "by_execution": _count_by(all_rows, "execution"),
            "by_toolchain": _count_by(all_rows, "toolchain"),
            "by_source": _count_by(all_rows, "source"),
            "by_commercial": _count_by(all_rows, "commercial"),
            "by_difficulty": _count_by(all_rows, "difficulty"),
            "by_runnable": _count_by(all_rows, "runnable"),
        },
        "splits": manifest_splits,
        "non_runnable": {
            "total": sum(non_runnable_counts.values()),
            "by_split": non_runnable_counts,
            "requirements": REQUIREMENTS,
            "note": (
                "Registered and classified in data/ and materials/, with "
                "instruction, initial files and native harness preserved. "
                "runner.py does not execute them because the licensed EDA/VCS "
                "images are not redistributable."
            ),
        },
        # Build-time inputs only.  Written relative to the package root so the
        # manifest does not leak the build machine's absolute paths.
        "sources": {
            "hqbd_v020": os.path.relpath(paths.HQBD_ROOT, paths.ROOT),
            "extracted": os.path.relpath(paths.EXTRACTED_ROOT, paths.ROOT),
        },
    }
    write_json(paths.DATA / "manifest.json", manifest)
    print(f"total: {sum(manifest_counts.values())}")
    return counts
