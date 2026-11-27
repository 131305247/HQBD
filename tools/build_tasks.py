#!/usr/bin/env python
"""Generate Harbor task directories from the cleaned dataset.

Phase 1 implements CVDP task generation. HWE task generation reuses the
upstream HWE Harbor adapter in a later phase.

Usage:
    uv run --no-project --with pyyaml python tools/build_tasks.py --source cvdp
    uv run --no-project --with pyyaml python tools/build_tasks.py --source cvdp --limit 5
    uv run --no-project --with pyyaml python tools/build_tasks.py --source cvdp --ids id1,id2
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path
from typing import Any

import yaml

DATASET_NAME = "hqbd_agent_oss_v0.2.0"
CVDP_IMAGE = "hqbd/cvdp-agent:v1"
OSS_IMAGE_TOKEN = "__OSS_SIM_IMAGE__"
EDA_IMAGE_TOKEN = "__VERIF_EDA_IMAGE__"


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent


def read_jsonl(path: Path) -> list[dict[str, Any]]:
    rows = []
    with path.open(encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def load_native(dataset: Path, row: dict[str, Any]) -> dict[str, Any]:
    path = dataset / str(row["source_file"])
    line_no = int(row["source_line"])
    with path.open(encoding="utf-8") as handle:
        for index, line in enumerate(handle, start=1):
            if index == line_no:
                return json.loads(line)
    raise ValueError(f"{path}:{line_no} not found")


def write_text(path: Path, text: str, executable: bool = False) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")
    if executable:
        path.chmod(path.stat().st_mode | 0o111)


def write_json(path: Path, value: Any) -> None:
    write_text(path, json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + "\n")


def task_name(row: dict[str, Any]) -> str:
    return str(row["harbor_task"]).split("/", 1)[1]


def service_command(service: dict[str, Any]) -> str:
    command = service.get("command")
    if isinstance(command, list):
        return " ".join(str(item) for item in command)
    return str(command or "")


def env_file_for(service: dict[str, Any]) -> str:
    value = service.get("env_file")
    if isinstance(value, list):
        value = value[0] if value else None
    if not value:
        return ""
    value = str(value)
    if value.startswith("./"):
        value = value[2:]
    return f"/tests/{value}"


def writable_services(compose_text: str) -> list[dict[str, Any]]:
    compose = yaml.safe_load(compose_text) or {}
    services = compose.get("services") or {}
    if not isinstance(services, dict):
        raise ValueError("compose services is not a mapping")
    kept = []
    for name, service in services.items():
        if not isinstance(service, dict):
            continue
        image = str(service.get("image", ""))
        if EDA_IMAGE_TOKEN in image:
            continue
        if OSS_IMAGE_TOKEN in image or "build" in service:
            kept.append({"name": str(name), **service})
    return kept


# CVDP harness .env files use `KEY = value` (spaces around the equals sign),
# which bash cannot source: `SIM             = icarus` runs a command named SIM.
# Parse them explicitly instead of relying on shell syntax.
ENV_LOADER = r"""load_env() {
  local envfile="$1"
  local line key val
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    case "$line" in
      ''|'#'*) continue ;;
    esac
    case "$line" in
      *=*) ;;
      *) continue ;;
    esac
    key="${line%%=*}"
    val="${line#*=}"
    key="$(printf '%s' "$key" | tr -d '[:space:]')"
    case "$key" in
      ''|*[!A-Za-z0-9_]*) continue ;;
    esac
    val="${val#"${val%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    case "$val" in
      \"*\"|\'*\') val="${val:1:-1}" ;;
    esac
    export "$key=$val"
  done < "$envfile"
}"""


def run_script(services: list[dict[str, Any]]) -> str:
    lines = [
        "#!/bin/bash",
        "set -u",
        "mkdir -p /logs/verifier /code/rundir",
        "echo 0 > /logs/verifier/reward.txt",
        "rm -rf /src",
        "ln -s /tests/src /src",
        "",
        ENV_LOADER,
        "",
        "run_one() {",
        '  local workdir="$1"',
        '  local envfile="$2"',
        '  local script="$3"',
        '  cd "$workdir" || return 1',
        '  if [ -n "$envfile" ] && [ -f "$envfile" ]; then load_env "$envfile"; fi',
        '  bash "$script"',
        "}",
        "",
        "status=0",
    ]
    for service in services:
        workdir = str(service.get("working_dir") or "/code/rundir")
        envfile = env_file_for(service)
        command_file = str(service.get("command_file") or "")
        if not command_file:
            continue
        lines.append(
            f"run_one {json.dumps(workdir)} {json.dumps(envfile)} {json.dumps(command_file)} || status=1"
        )
    lines.extend(
        [
            "",
            'if [ "$status" -eq 0 ]; then',
            "  echo 1 > /logs/verifier/reward.txt",
            "fi",
            'exit "$status"',
            "",
        ]
    )
    return "\n".join(lines)


def write_environment(task_dir: Path, record: dict[str, Any]) -> None:
    workspace = task_dir / "environment"
    context = record.get("context") or {}
    patch = record.get("patch") or {}
    for name, content in context.items():
        write_text(workspace / str(name), str(content))
    for name in patch:
        path = workspace / str(name)
        if not path.exists():
            write_text(path, "")
    if not any(workspace.rglob("*")):
        write_text(workspace / "README.md", "Workspace for this task.\n")


def sanitized_compose(services: list[dict[str, Any]]) -> str:
    lines = ["services:"]
    for service in services:
        lines.append(f"  {service['name']}:")
        lines.append(f"    image: {OSS_IMAGE_TOKEN}")
        if service.get("working_dir"):
            lines.append(f"    working_dir: {service['working_dir']}")
        if service.get("env_file"):
            lines.append(f"    env_file: {service['env_file']}")
        command = service_command(service)
        if command:
            lines.append("    command: >-")
            lines.append(f"      {command}")
    return "\n".join(lines) + "\n"


def write_harness(task_dir: Path, record: dict[str, Any]) -> list[dict[str, Any]]:
    harness = record.get("harness") or {}
    for name, content in harness.items():
        # The source compose/Dockerfiles may reference a commercial EDA image.
        # They are not used at runtime; write a sanitized compose instead.
        if str(name) in ("docker-compose.yml", "Dockerfile"):
            continue
        write_text(task_dir / "tests" / str(name), str(content))
    services = writable_services(str(harness.get("docker-compose.yml", "")))
    if not services:
        raise ValueError("no open-source services in harness")
    # Run every command from its own script file. Passing a multi-line command
    # through json.dumps + `bash -c` mangles embedded newlines (the command
    # collapses into a single no-op echo), so keep the exact text on disk.
    command_index = 0
    for service in services:
        command = service_command(service)
        service["command_file"] = ""
        if not command:
            continue
        name = f"cmd_{command_index}.sh"
        command_index += 1
        write_text(task_dir / "tests" / name, "#!/bin/bash\n" + command + "\n", executable=True)
        service["command_file"] = f"/tests/{name}"
    write_text(task_dir / "tests" / "docker-compose.yml", sanitized_compose(services))
    write_text(task_dir / "tests" / "run_services.sh", run_script(services), executable=True)
    write_text(
        task_dir / "tests" / "test.sh",
        '#!/bin/bash\nset -u\nexec /tests/run_services.sh\n',
        executable=True,
    )
    return services


def task_toml(row: dict[str, Any]) -> str:
    return f"""schema_version = "1.0"

[task]
name = "hqbd/{task_name(row)}"

[metadata]
hqbd_id = "{row['hqbd_id']}"
source = "{row['source']}"
harness_variant = "{row.get('harness_variant', '')}"
has_commercial_service = {str(bool(row.get('has_commercial_service'))).lower()}

[environment]
docker_image = "{CVDP_IMAGE}"
workdir = "/code"
cpus = 4
memory_mb = 16384
build_timeout_sec = 600

[agent]
timeout_sec = 10800

[verifier]
timeout_sec = 3600
"""


SUBMISSION_NOTE = (
    "\n\n## How your work is evaluated\n\n"
    "The hidden verifier runs the task's test harness against the files in your "
    "working directory (`/code`). Do not only print a patch in your final "
    "message: apply every change directly to the files under `/code` before you "
    "finish.\n"
)


def instruction(record: dict[str, Any]) -> str:
    system = str(record.get("system_message") or "").strip()
    prompt = str(record.get("prompt") or "").strip()
    return (system + "\n\n" + prompt).strip() + SUBMISSION_NOTE


def build_cvdp_task(dataset: Path, row: dict[str, Any], out: Path) -> Path:
    record = load_native(dataset, row)
    task_dir = out / task_name(row)
    if task_dir.exists():
        shutil.rmtree(task_dir)
    write_text(task_dir / "task.toml", task_toml(row))
    write_text(task_dir / "instruction.md", instruction(record))
    write_environment(task_dir, record)
    write_harness(task_dir, record)
    return task_dir


def repo_home(record: dict[str, Any]) -> str:
    mapping = {("OpenXiangShan", "XiangShan"): "xiangshan"}
    org = str(record.get("org", ""))
    repo = str(record.get("repo", ""))
    return mapping.get((org, repo), repo)


def hwe_task_toml(row: dict[str, Any], record: dict[str, Any]) -> str:
    repo = repo_home(record)
    return f"""schema_version = "1.4"

[task]
name = "hqbd/{task_name(row)}"

[metadata]
hqbd_id = "{row['hqbd_id']}"
source = "HWE-bench"
instance_id = "{record['org']}/{record['repo']}:pr-{record['number']}"
base_sha = "{record['base']['sha']}"

[environment]
docker_image = "{row['docker_image']}"
workdir = "/home/{repo}"
network_mode = "public"
cpus = 4
memory_mb = 16384
build_timeout_sec = 600

[agent]
timeout_sec = 21600
network_mode = "public"

[verifier]
timeout_sec = 3600
network_mode = "public"
"""


def hwe_test_sh(repo: str, base_sha: str) -> str:
    return f"""#!/bin/bash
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
git -c core.fileMode=false diff "$BASE_SHA" --cached --no-ext-diff --no-color \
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
"""


CHECK_REWARD = '''#!/usr/bin/env python3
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


def hwe_solve_sh(repo: str, fix_patch: str) -> str:
    return f"""#!/bin/bash
set -euo pipefail
cd /home/{repo}
git apply --whitespace=nowarn <<'PATCH_EOF'
{fix_patch}
PATCH_EOF
"""


def build_hwe_task(dataset: Path, row: dict[str, Any], out: Path) -> Path:
    record = load_native(dataset, row)
    task_dir = out / task_name(row)
    if task_dir.exists():
        shutil.rmtree(task_dir)
    repo = repo_home(record)
    base_sha = str(record["base"]["sha"])
    write_text(task_dir / "task.toml", hwe_task_toml(row, record))
    instruction = str(record.get("problem_statement") or "").rstrip()
    write_text(
        task_dir / "instruction.md",
        instruction
        + "\n\n## Evaluation constraints\n\n"
        "Solve this task using only the files and tools already present in the task "
        "environment. Do not access the Internet or any external service, including "
        "GitHub, git remotes, package registries, search engines, or external APIs.\n",
    )
    write_text(task_dir / "environment" / ".keep", "")
    write_text(task_dir / "tests" / "test.sh", hwe_test_sh(repo, base_sha), executable=True)
    write_text(task_dir / "tests" / "tb_script.sh", str(record["tb_script"]), executable=True)
    prepare = str(record.get("prepare_script") or "")
    if prepare:
        write_text(task_dir / "tests" / "prepare_script.sh", prepare, executable=True)
    expected = sorted((record.get("f2p_tests") or {}).keys())
    if not expected:
        expected = sorted((record.get("fixed_tests") or {}).keys())
    write_json(task_dir / "tests" / "expected_tests.json", expected)
    write_text(task_dir / "tests" / "check_reward.py", CHECK_REWARD, executable=True)
    write_text(
        task_dir / "solution" / "solve.sh",
        hwe_solve_sh(repo, str(record["fix_patch"])),
        executable=True,
    )
    return task_dir


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", choices=("cvdp", "hwe", "both"), required=True)
    parser.add_argument(
        "--dataset",
        type=Path,
        default=repo_root() / "datasets" / DATASET_NAME,
    )
    parser.add_argument("--out", type=Path, default=repo_root() / "tasks")
    parser.add_argument("--limit", type=int)
    parser.add_argument("--ids", help="comma-separated hqbd_id values")
    parser.add_argument("--force", action="store_true", help="replace existing task directories")
    args = parser.parse_args(argv)

    index = read_jsonl(args.dataset / f"{DATASET_NAME}_unified_index.jsonl")
    wanted_sources = {"CVDP", "HWE-bench"} if args.source == "both" else {
        "CVDP" if args.source == "cvdp" else "HWE-bench"
    }
    rows = [row for row in index if row.get("source") in wanted_sources]
    if args.ids:
        wanted = {item.strip() for item in args.ids.split(",") if item.strip()}
        rows = [row for row in rows if row["hqbd_id"] in wanted]
        missing = wanted - {row["hqbd_id"] for row in rows}
        if missing:
            raise SystemExit(f"unknown ids: {', '.join(sorted(missing))}")
    if args.limit is not None:
        rows = rows[: args.limit]
    if not rows:
        raise SystemExit("no rows selected")

    args.out.mkdir(parents=True, exist_ok=True)
    counts = {"CVDP": 0, "HWE-bench": 0}
    for row in rows:
        task_dir = args.out / task_name(row)
        if task_dir.exists() and not args.force:
            raise SystemExit(f"{task_dir} exists; use --force")
        if row["source"] == "CVDP":
            build_cvdp_task(args.dataset, row, args.out)
        else:
            build_hwe_task(args.dataset, row, args.out)
        counts[row["source"]] += 1
        print(f"built {task_dir}")
    print(
        f"built {counts['CVDP']} CVDP + {counts['HWE-bench']} HWE task(s) "
        f"under {args.out}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
