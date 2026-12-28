"""Per-item configuration loaders for agents, MCP servers, and skills.

Each configurable item has its own YAML file under ``config/``::

    config/agents/<name>.yaml
    config/mcp/<name>.yaml
    config/skills/<name>.yaml

Files whose names start with ``_`` or ``.`` (for example
``_example.yaml``) are ignored by the loaders.

Credentials never belong in these files.  Values in MCP ``env`` / ``headers``
and URLs may reference environment variables as ``${VAR}``; they are expanded
at load time from the process environment (including variables exported from
``config/hqbd.local.yaml``).
"""

from __future__ import annotations

import os
import re
from pathlib import Path
from typing import Any

import yaml

from . import paths

NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]*$")
_ENV_RE = re.compile(r"\$\{([A-Za-z_][A-Za-z0-9_]*)\}")

_AGENT_KEYS = {"type", "builtin", "factory", "description", "args", "mcp", "skills"}
_MCP_KEYS = {"type", "description", "command", "args", "cwd", "env", "url", "headers", "tools"}
_SKILL_KEYS = {
    "path",
    "description",
    "instructions",
    "scripts",
    "references",
    "assets",
    "license",
    "compatibility",
    "metadata",
    "allowed_tools",
}


class PluginConfigError(ValueError):
    """A per-item config file is malformed or references a missing item."""


def _item_files(directory: Path) -> list[Path]:
    if not directory.is_dir():
        return []
    files = []
    for path in sorted(directory.iterdir()):
        if not path.is_file():
            continue
        if path.name.startswith(("_", ".")):
            continue
        if path.suffix.lower() not in (".yaml", ".yml"):
            continue
        files.append(path)
    return files


def _read_mapping(path: Path) -> dict[str, Any]:
    try:
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001
        raise PluginConfigError(f"{path}: cannot parse YAML: {exc}") from exc
    if data is None:
        data = {}
    if not isinstance(data, dict):
        raise PluginConfigError(f"{path}: top level must be a mapping")
    return data


def _check_keys(data: dict[str, Any], allowed: set[str], where: Path | str) -> None:
    unknown = sorted(set(data) - allowed)
    if unknown:
        raise PluginConfigError(f"{where}: unknown key(s): {', '.join(unknown)}")


def _check_name(name: str, where: Path | str) -> None:
    if not NAME_RE.fullmatch(name):
        raise PluginConfigError(
            f"{where}: invalid item name {name!r}; use letters, digits, '.', '_' or '-'"
        )


def _string_list(value: Any, field: str, where: Path | str) -> list[str]:
    if value is None:
        return []
    if isinstance(value, str):
        value = [value]
    if not isinstance(value, list) or not all(isinstance(item, str) for item in value):
        raise PluginConfigError(f"{where}: {field} must be a list of strings")
    result: list[str] = []
    for item in value:
        if item not in result:
            result.append(item)
    return result


def _string_mapping(value: Any, field: str, where: Path | str) -> dict[str, str]:
    if value is None:
        return {}
    if not isinstance(value, dict):
        raise PluginConfigError(f"{where}: {field} must be a mapping")
    result: dict[str, str] = {}
    for key, raw in value.items():
        if not isinstance(raw, (str, int, float, bool)):
            raise PluginConfigError(f"{where}: {field}.{key} must be a scalar value")
        result[str(key)] = str(raw)
    return result


def _expand_env(value: str, where: Path | str, variable: str) -> str:
    def replace(match: re.Match[str]) -> str:
        name = match.group(1)
        if name not in os.environ:
            raise PluginConfigError(
                f"{where}: environment variable {name!r} referenced by {variable} is not set"
            )
        return os.environ[name]

    return _ENV_RE.sub(replace, value)


def _expand_mapping(value: dict[str, str], field: str, where: Path | str) -> dict[str, str]:
    return {
        key: _expand_env(raw, where, f"{field}.{key}")
        for key, raw in value.items()
    }


def _item_path(directory: Path, name: str) -> Path:
    _check_name(name, directory)
    for suffix in (".yaml", ".yml"):
        candidate = directory / f"{name}{suffix}"
        if candidate.is_file():
            return candidate
    raise FileNotFoundError(f"{name}: no config file under {directory}")


# ---------------------------------------------------------------------------
# Agents
# ---------------------------------------------------------------------------


def load_agent_config(name: str) -> dict[str, Any]:
    path = _item_path(paths.CONFIG_AGENTS, name)
    data = _read_mapping(path)
    _check_keys(data, _AGENT_KEYS, path)
    kind = data.get("type")
    if kind not in ("builtin", "custom"):
        raise PluginConfigError(
            f"{path}: type must be 'builtin' or 'custom' (got {kind!r})"
        )
    description = data.get("description")
    if description is not None and not isinstance(description, str):
        raise PluginConfigError(f"{path}: description must be a string")
    raw_args = data.get("args")
    if raw_args is None:
        raw_args = {}
    if not isinstance(raw_args, dict):
        raise PluginConfigError(f"{path}: args must be a mapping")
    reserved = sorted(set(raw_args) & {"mcp_servers", "skills"})
    if reserved:
        raise PluginConfigError(
            f"{path}: use the top-level mcp/skills fields instead of args "
            f"keys: {', '.join(reserved)}"
        )
    mcp = _string_list(data.get("mcp"), "mcp", path)
    skills = _string_list(data.get("skills"), "skills", path)
    for ref in mcp:
        _check_name(ref, f"{path}: mcp")
    for ref in skills:
        _check_name(ref, f"{path}: skills")
    result: dict[str, Any] = {
        "name": name,
        "path": path,
        "type": kind,
        "description": description or "",
        "args": dict(raw_args),
        "mcp": mcp,
        "skills": skills,
    }
    if kind == "builtin":
        if data.get("factory") is not None:
            raise PluginConfigError(f"{path}: builtin agents cannot set factory")
        builtin = data.get("builtin")
        if not isinstance(builtin, str) or not builtin:
            raise PluginConfigError(f"{path}: builtin agent config requires builtin: NAME")
        result["builtin"] = builtin
    else:
        if data.get("builtin") is not None:
            raise PluginConfigError(f"{path}: custom agents cannot set builtin")
        factory = data.get("factory")
        if not isinstance(factory, str) or not factory:
            raise PluginConfigError(
                f"{path}: custom agent config requires factory: module:factory or file.py@factory"
            )
        result["factory"] = factory
    return result


def agent_configs() -> dict[str, dict[str, Any]]:
    result: dict[str, dict[str, Any]] = {}
    for path in _item_files(paths.CONFIG_AGENTS):
        name = path.stem
        result[name] = load_agent_config(name)
    return result


def agent_config_exists(name: str) -> bool:
    try:
        _item_path(paths.CONFIG_AGENTS, name)
    except (FileNotFoundError, PluginConfigError):
        return False
    return True


def agent_config_path(name: str) -> Path:
    return _item_path(paths.CONFIG_AGENTS, name)


# ---------------------------------------------------------------------------
# MCP servers
# ---------------------------------------------------------------------------


def load_mcp_config(name: str) -> dict[str, Any]:
    path = _item_path(paths.CONFIG_MCP, name)
    data = _read_mapping(path)
    _check_keys(data, _MCP_KEYS, path)
    kind = data.get("type")
    if kind not in ("stdio", "http", "sse"):
        raise PluginConfigError(
            f"{path}: type must be 'stdio', 'http', or 'sse' (got {kind!r})"
        )
    description = data.get("description")
    if description is not None and not isinstance(description, str):
        raise PluginConfigError(f"{path}: description must be a string")
    tools = data.get("tools", "all")
    if tools != "all":
        tools = _string_list(tools, "tools", path)
        if not tools:
            raise PluginConfigError(f"{path}: tools must be 'all' or a non-empty list")

    result: dict[str, Any] = {
        "name": name,
        "path": path,
        "type": kind,
        "description": description or "",
        "tools": tools,
    }
    if kind == "stdio":
        for field in ("url", "headers"):
            if field in data:
                raise PluginConfigError(f"{path}: stdio server cannot set {field}")
        command = data.get("command")
        if not isinstance(command, str) or not command:
            raise PluginConfigError(f"{path}: stdio server requires command")
        args = data.get("args", [])
        if args is None:
            args = []
        if not isinstance(args, list) or not all(isinstance(item, str) for item in args):
            raise PluginConfigError(f"{path}: args must be a list of strings")
        cwd = data.get("cwd")
        if cwd is not None and not isinstance(cwd, str):
            raise PluginConfigError(f"{path}: cwd must be a string")
        result.update(
            {
                "command": command,
                "args": list(args),
                "cwd": cwd,
                "env": _string_mapping(data.get("env"), "env", path),
            }
        )
    else:
        for field in ("command", "args", "cwd", "env"):
            if field in data:
                raise PluginConfigError(f"{path}: {kind} server cannot set {field}")
        url = data.get("url")
        if not isinstance(url, str) or not url:
            raise PluginConfigError(f"{path}: {kind} server requires url")
        result.update(
            {
                "url": url,
                "headers": _string_mapping(data.get("headers"), "headers", path),
            }
        )
    return result


def mcp_configs() -> dict[str, dict[str, Any]]:
    result: dict[str, dict[str, Any]] = {}
    for path in _item_files(paths.CONFIG_MCP):
        name = path.stem
        result[name] = load_mcp_config(name)
    return result


def mcp_config_exists(name: str) -> bool:
    try:
        _item_path(paths.CONFIG_MCP, name)
    except (FileNotFoundError, PluginConfigError):
        return False
    return True


def mcp_config_path(name: str) -> Path:
    return _item_path(paths.CONFIG_MCP, name)


def _resolved_mcp_config(config: dict[str, Any]) -> dict[str, Any]:
    resolved = dict(config)
    where = config.get("path", config["name"])
    if resolved["type"] == "stdio":
        resolved["env"] = _expand_mapping(
            resolved.get("env") or {}, "env", where
        )
    else:
        resolved["url"] = _expand_env(resolved["url"], where, "url")
        resolved["headers"] = _expand_mapping(
            resolved.get("headers") or {}, "headers", where
        )
    return resolved


def mcp_server_config(config: dict[str, Any]):
    """Convert an MCP item config to an Inspect ``MCPServerConfig``."""
    from inspect_ai.tool._mcp._config import MCPServerConfigHTTP, MCPServerConfigStdio

    resolved = _resolved_mcp_config(config)
    if resolved["type"] == "stdio":
        return MCPServerConfigStdio(
            name=resolved["name"],
            tools=resolved["tools"],
            command=resolved["command"],
            args=resolved.get("args") or [],
            cwd=resolved.get("cwd"),
            env=resolved.get("env") or None,
        )
    return MCPServerConfigHTTP(
        type=resolved["type"],
        name=resolved["name"],
        tools=resolved["tools"],
        url=resolved["url"],
        headers=resolved.get("headers") or None,
    )


def mcp_tool_source(config: dict[str, Any]):
    """Convert an MCP item config to an Inspect React ``ToolSource``."""
    from inspect_ai.tool import mcp_tools, mcp_server_http, mcp_server_stdio

    resolved = _resolved_mcp_config(config)
    if resolved["type"] == "stdio":
        server = mcp_server_stdio(
            name=resolved["name"],
            command=resolved["command"],
            args=resolved.get("args") or None,
            cwd=resolved.get("cwd"),
            env=resolved.get("env") or None,
        )
    else:
        server = mcp_server_http(
            name=resolved["name"],
            url=resolved["url"],
            headers=resolved.get("headers") or None,
        )
    return mcp_tools(server, tools=resolved["tools"])


# ---------------------------------------------------------------------------
# Skills
# ---------------------------------------------------------------------------


def load_skill_config(name: str) -> dict[str, Any]:
    path = _item_path(paths.CONFIG_SKILLS, name)
    data = _read_mapping(path)
    _check_keys(data, _SKILL_KEYS, path)
    from inspect_ai.tool._tools._skill.types import Skill

    if "path" in data:
        extra = sorted(set(data) - {"path", "description"})
        if extra:
            raise PluginConfigError(
                f"{path}: path-based skill cannot also set: {', '.join(extra)}"
            )
        raw_path = data.get("path")
        if not isinstance(raw_path, str) or not raw_path:
            raise PluginConfigError(f"{path}: path must be a non-empty string")
        skill_dir = Path(raw_path).expanduser()
        if not skill_dir.is_absolute():
            skill_dir = paths.ROOT / skill_dir
        skill_dir = skill_dir.resolve()
        if not skill_dir.is_dir():
            raise PluginConfigError(f"{path}: skill directory not found: {skill_dir}")
        if not (skill_dir / "SKILL.md").is_file():
            raise PluginConfigError(f"{path}: missing SKILL.md in {skill_dir}")
        try:
            from inspect_ai.tool import read_skills

            parsed = read_skills([skill_dir])
        except Exception as exc:  # noqa: BLE001
            raise PluginConfigError(f"{path}: invalid skill at {skill_dir}: {exc}") from exc
        description = data.get("description")
        if description is not None and not isinstance(description, str):
            raise PluginConfigError(f"{path}: description must be a string")
        parsed_desc = parsed[0].description if parsed else ""
        return {
            "name": name,
            "path": path,
            "mode": "path",
            "skill_path": skill_dir,
            "description": description or parsed_desc,
        }

    description = data.get("description")
    instructions = data.get("instructions")
    if not isinstance(description, str) or not description:
        raise PluginConfigError(
            f"{path}: inline skill requires description and instructions"
        )
    if not isinstance(instructions, str) or not instructions:
        raise PluginConfigError(f"{path}: inline skill requires description and instructions")
    try:
        skill = Skill(
            name=name,
            description=description,
            instructions=instructions,
            license=data.get("license"),
            compatibility=data.get("compatibility"),
            metadata=data.get("metadata"),
            allowed_tools=data.get("allowed_tools"),
            **{
                key: data[key]
                for key in ("scripts", "references", "assets")
                if key in data
            },
        )
    except Exception as exc:  # noqa: BLE001
        raise PluginConfigError(f"{path}: invalid skill config: {exc}") from exc
    return {
        "name": name,
        "path": path,
        "mode": "inline",
        "skill": skill,
        "description": description,
    }


def skill_configs() -> dict[str, dict[str, Any]]:
    result: dict[str, dict[str, Any]] = {}
    for path in _item_files(paths.CONFIG_SKILLS):
        name = path.stem
        result[name] = load_skill_config(name)
    return result


def skill_config_exists(name: str) -> bool:
    try:
        _item_path(paths.CONFIG_SKILLS, name)
    except (FileNotFoundError, PluginConfigError):
        return False
    return True


def skill_config_path(name: str) -> Path:
    return _item_path(paths.CONFIG_SKILLS, name)


def skill_spec(config: dict[str, Any]):
    """Value accepted by Inspect's ``skills=`` / ``skill(skills=...)`` APIs."""
    if config["mode"] == "path":
        return config["skill_path"]
    return config["skill"]


def skill_tool(configs: list[dict[str, Any]]):
    """Build the Inspect ``skill()`` tool for a React agent."""
    from inspect_ai.tool import skill

    return skill([skill_spec(config) for config in configs])


# ---------------------------------------------------------------------------
# Validation helpers
# ---------------------------------------------------------------------------


def validate_plugin_configs() -> list[str]:
    """Load every per-item config and collect structural/reference errors."""
    errors: list[str] = []
    mcp_names: set[str] = set()
    skill_names: set[str] = set()

    for path in _item_files(paths.CONFIG_MCP):
        name = path.stem
        try:
            load_mcp_config(name)
            mcp_names.add(name)
        except Exception as exc:  # noqa: BLE001
            errors.append(str(exc))

    for path in _item_files(paths.CONFIG_SKILLS):
        name = path.stem
        try:
            load_skill_config(name)
            skill_names.add(name)
        except Exception as exc:  # noqa: BLE001
            errors.append(str(exc))

    for path in _item_files(paths.CONFIG_AGENTS):
        name = path.stem
        try:
            config = load_agent_config(name)
        except Exception as exc:  # noqa: BLE001
            errors.append(str(exc))
            continue
        for ref in config["mcp"]:
            if ref not in mcp_names:
                errors.append(
                    f"{path}: references missing MCP server {ref!r} "
                    f"(config/mcp/{ref}.yaml)"
                )
        for ref in config["skills"]:
            if ref not in skill_names:
                errors.append(
                    f"{path}: references missing skill {ref!r} "
                    f"(config/skills/{ref}.yaml)"
                )
    return errors
