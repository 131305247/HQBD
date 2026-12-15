"""Materialise CVDP harness files into a self-contained ``tests/`` directory.

CVDP ships its verifier as a Docker Compose service that runs pytest.  We do
not start a second container: the agent container already has the simulator,
so we turn every OSS service command into a plain shell script and run it from
``/tests`` after the solver has finished.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

import yaml

from .util import write_text

OSS_IMAGE_TOKEN = "__OSS_SIM_IMAGE__"
EDA_IMAGE_TOKEN = "__VERIF_EDA_IMAGE__"


def harness_files(harness: Any) -> dict[str, str]:
    """Normalise the two harness shapes used by CVDP.

    * non-agentic: ``{"files": {"docker-compose.yml": ..., "src/...": ...}}``
    * heavy:       ``{"docker-compose.yml": ..., "src/...": ...}``
    """
    if not isinstance(harness, dict):
        return {}
    files = harness.get("files")
    if isinstance(files, dict) and set(harness) == {"files"}:
        return {str(k): str(v) for k, v in files.items() if v is not None}
    return {str(k): str(v) for k, v in harness.items() if v is not None}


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


FROM_PATTERN = re.compile(
    r"^[ \t]*FROM[ \t]+(?:--platform=\S+[ \t]+)?(\S+)", re.I | re.M
)


def builds_on_oss(dockerfile: str) -> bool:
    """True when a compose ``build`` service is based on the OSS image.

    Commercial harnesses often use ``build: .`` with a Dockerfile whose
    ``FROM`` is the licensed EDA image.  Treating every ``build`` service as
    runnable would keep those tasks, and their verifier could then never pass
    inside the OSS container.
    """
    match = FROM_PATTERN.search(dockerfile or "")
    return bool(match and OSS_IMAGE_TOKEN in match.group(1))


def writable_services(
    compose_text: str, dockerfile: str = ""
) -> list[dict[str, Any]]:
    """Keep services that run on the OSS simulator image (drop EDA images)."""
    compose = yaml.safe_load(compose_text) or {}
    services = compose.get("services") or {}
    if not isinstance(services, dict):
        raise ValueError("compose services is not a mapping")
    oss_build = builds_on_oss(dockerfile)
    kept: list[dict[str, Any]] = []
    for name, service in services.items():
        if not isinstance(service, dict):
            continue
        image = str(service.get("image", ""))
        if EDA_IMAGE_TOKEN in image:
            continue
        if OSS_IMAGE_TOKEN in image:
            kept.append({"name": str(name), **service})
        elif "build" in service and oss_build:
            kept.append({"name": str(name), **service})
    return kept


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
    ran_any = False
    for service in services:
        workdir = str(service.get("working_dir") or "/code/rundir")
        envfile = env_file_for(service)
        command_file = str(service.get("command_file") or "")
        if not command_file:
            continue
        ran_any = True
        lines.append(
            "run_one "
            f"{json.dumps(workdir)} {json.dumps(envfile)} {json.dumps(command_file)}"
            " || status=1"
        )
    if not ran_any:
        # A harness with no runnable command must never report success.
        lines.append("status=1")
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


def write_harness(dest: Path, harness: Any) -> list[dict[str, Any]]:
    """Write ``tests/`` under *dest* and return the services that will run."""
    files = harness_files(harness)
    compose_text = files.get("docker-compose.yml", "")
    for name, content in files.items():
        if name in ("docker-compose.yml", "Dockerfile"):
            continue
        write_text(dest / "tests" / name, content)
    services = writable_services(compose_text, files.get("Dockerfile", ""))
    if not services:
        raise ValueError("harness has no OSS simulator service")
    for index, service in enumerate(services):
        command = service_command(service)
        service["command_file"] = ""
        if not command:
            continue
        name = f"cmd_{index}.sh"
        write_text(dest / "tests" / name, "#!/bin/bash\n" + command + "\n", executable=True)
        service["command_file"] = f"/tests/{name}"
    write_text(dest / "tests" / "run_services.sh", run_script(services), executable=True)
    write_text(
        dest / "tests" / "test.sh",
        "#!/bin/bash\nset -u\nexec /tests/run_services.sh\n",
        executable=True,
    )
    return services
