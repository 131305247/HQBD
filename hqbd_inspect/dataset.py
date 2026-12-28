"""Task bundles plus unified external configuration.

Each task is a self-contained bundle::

    tasks/<split>/<id>/task.json

``task.json`` stores only question content (``id``, ``prompt``, ``context``,
``output_files``, ``reference``, ``case_id``) and an optional ``runtime``
mapping.  Sandbox/scoring configuration defaults live in ``config/hqbd.yaml``
under ``dataset``:

* ``defaults``: base runtime fields for every task;
* ``profiles``: reusable runtime profiles (with optional ``extends``);
* ``splits``: per-class labels (``category``, ``license``, ``mode``) and a
  default profile;
* ``rules``: optional per-split regex rules (first match wins), enabling
  convention-based profiles and placeholders such as ``{repo}``.

A task's optional ``runtime`` mapping may name a ``profile`` and/or override
runtime fields (for example ``runtime: {image: ...}`` or
``runtime: {verifier: {services: 2}}``).

The loader merges defaults -> split profile -> split fields -> matching rule
-> task profile -> task fields, renders ``{id}``/``{split}``/... placeholders
(including rule regex groups), and derives ``verifier.task_dir`` as
``tasks/<split>/<id>`` when a verifier exists.
"""

from __future__ import annotations

import copy
import json
import os
import re
from pathlib import Path
from typing import Any, Iterator

import yaml

from . import paths

QUESTION_FIELDS = (
    "id",
    "prompt",
    "context",
    "output_files",
    "reference",
    "case_id",
)

RUNTIME_FIELDS = {
    "mode",
    "runnable",
    "compose",
    "image",
    "workdir",
    "workspace",
    "initial_workspace",
    "requirements",
    "verifier",
}

_TOP_LEVEL_UNIFIED = {"version", "agent", "api_profile", "dataset"}
_DATASET_FIELDS = {"version", "defaults", "profiles", "splits", "rules"}
_SPLIT_FIELDS = {"category", "license", "profile"} | RUNTIME_FIELDS
_PROFILE_FIELDS = {"extends"} | RUNTIME_FIELDS
_TASK_FIELDS = {"profile"} | RUNTIME_FIELDS
_RULE_FIELDS = {"match", "profile"} | RUNTIME_FIELDS
_TASK_DOCUMENT_FIELDS = set(QUESTION_FIELDS) | {"runtime"}
_PLACEHOLDER = re.compile(r"\{([a-z_]+)\}")


def dataset_config_path(override: str | Path | None = None) -> Path:
    if override is not None:
        return Path(override).expanduser()
    env = os.environ.get("HQBD_DATASET_CONFIG")
    if env:
        return Path(env).expanduser()
    return paths.CONFIG_FILE


def _require_mapping(value: Any, where: str) -> dict[str, Any]:
    if value is None:
        return {}
    if not isinstance(value, dict):
        raise ValueError(f"{where}: expected a mapping")
    return value


def _check_keys(value: dict[str, Any], allowed: set[str], where: str) -> None:
    unknown = set(value) - allowed
    if unknown:
        raise ValueError(f"{where}: unknown field(s): {sorted(unknown)}")


def _deep_merge(base: dict[str, Any], override: dict[str, Any]) -> dict[str, Any]:
    result = copy.deepcopy(base)
    for key, value in override.items():
        if isinstance(value, dict) and isinstance(result.get(key), dict):
            result[key] = _deep_merge(result[key], value)
        else:
            result[key] = copy.deepcopy(value)
    return result


def _expand_profiles(raw_profiles: dict[str, Any], path: Path) -> dict[str, dict[str, Any]]:
    profiles: dict[str, dict[str, Any]] = {}
    for name, raw in raw_profiles.items():
        mapping = _require_mapping(raw, f"{path}: profiles.{name}")
        _check_keys(mapping, _PROFILE_FIELDS, f"{path}: profiles.{name}")
        profiles[str(name)] = mapping

    resolved: dict[str, dict[str, Any]] = {}

    def resolve(name: str, stack: tuple[str, ...]) -> dict[str, Any]:
        if name in resolved:
            return copy.deepcopy(resolved[name])
        if name in stack:
            raise ValueError(f"{path}: circular profile extends: {' -> '.join(stack + (name,))}")
        if name not in profiles:
            raise ValueError(f"{path}: unknown profile {name!r}")
        raw = profiles[name]
        parent = raw.get("extends")
        base: dict[str, Any] = {}
        if parent:
            base = resolve(str(parent), stack + (name,))
        overrides = {key: value for key, value in raw.items() if key != "extends"}
        resolved[name] = _deep_merge(base, overrides)
        return copy.deepcopy(resolved[name])

    for name in profiles:
        resolve(name, ())
    return resolved


def _load_config_document(path: str | Path | None = None) -> tuple[Path, dict[str, Any]]:
    config_path = dataset_config_path(path)
    if not config_path.is_file():
        raise FileNotFoundError(f"configuration file not found: {config_path}")
    with config_path.open(encoding="utf-8") as handle:
        raw = yaml.safe_load(handle) or {}
    if not isinstance(raw, dict):
        raise ValueError(f"{config_path}: expected a top-level mapping")
    return config_path, raw


def _parse_dataset_section(
    raw: dict[str, Any], config_path: Path
) -> dict[str, Any]:
    _check_keys(raw, _DATASET_FIELDS, f"{config_path}: dataset")
    if raw.get("tasks"):
        raise ValueError(
            f"{config_path}: dataset.tasks is no longer supported; "
            "put per-task overrides in tasks/<split>/<id>/task.json as "
            "`runtime: {...}`"
        )
    defaults = _require_mapping(raw.get("defaults"), f"{config_path}: dataset.defaults")
    _check_keys(defaults, RUNTIME_FIELDS, f"{config_path}: dataset.defaults")
    raw_profiles = _require_mapping(raw.get("profiles"), f"{config_path}: dataset.profiles")
    profiles = _expand_profiles(raw_profiles, config_path)

    raw_splits = _require_mapping(raw.get("splits"), f"{config_path}: dataset.splits")
    splits: dict[str, dict[str, Any]] = {}
    for split, raw_split in raw_splits.items():
        split_name = str(split)
        mapping = _require_mapping(raw_split, f"{config_path}: dataset.splits.{split_name}")
        _check_keys(mapping, _SPLIT_FIELDS, f"{config_path}: dataset.splits.{split_name}")
        profile = mapping.get("profile")
        if profile and str(profile) not in profiles:
            raise ValueError(
                f"{config_path}: dataset.splits.{split_name}: unknown profile {profile!r}"
            )
        splits[split_name] = mapping

    raw_rules = _require_mapping(raw.get("rules"), f"{config_path}: dataset.rules")
    rules: dict[str, list[dict[str, Any]]] = {}
    for split, raw_rule_list in raw_rules.items():
        split_name = str(split)
        if split_name not in splits:
            raise ValueError(f"{config_path}: dataset.rules.{split_name}: unknown split")
        if not isinstance(raw_rule_list, list):
            raise ValueError(f"{config_path}: dataset.rules.{split_name}: expected a list")
        parsed: list[dict[str, Any]] = []
        for index, raw_rule in enumerate(raw_rule_list):
            where = f"{config_path}: dataset.rules.{split_name}[{index}]"
            mapping = _require_mapping(raw_rule, where)
            _check_keys(mapping, _RULE_FIELDS, where)
            pattern = mapping.get("match")
            if not isinstance(pattern, str) or not pattern:
                raise ValueError(f"{where}: match must be a non-empty regex string")
            try:
                re.compile(pattern)
            except re.error as exc:
                raise ValueError(f"{where}: invalid match regex: {exc}") from exc
            profile = mapping.get("profile")
            if profile and str(profile) not in profiles:
                raise ValueError(f"{where}: unknown profile {profile!r}")
            parsed.append(mapping)
        rules[split_name] = parsed

    return {
        "defaults": defaults,
        "profiles": profiles,
        "splits": splits,
        "rules": rules,
    }


def load_dataset_config(path: str | Path | None = None) -> dict[str, Any]:
    config_path, raw = _load_config_document(path)
    if "dataset" in raw:
        _check_keys(raw, _TOP_LEVEL_UNIFIED, str(config_path))
        if raw.get("version") != 1:
            raise ValueError(f"{config_path}: version must be 1")
        agent = str(raw.get("agent") or "hqbd")
        api_profile = raw.get("api_profile")
        if api_profile is not None and not isinstance(api_profile, str):
            raise ValueError(f"{config_path}: api_profile must be a string or null")
        section = _require_mapping(raw.get("dataset"), f"{config_path}: dataset")
    else:
        # Also accept a dataset-only YAML (useful for HQBD_DATASET_CONFIG).
        section = raw
        if section.get("version") != 1:
            raise ValueError(f"{config_path}: version must be 1")
        agent = "hqbd"
        api_profile = None

    dataset = _parse_dataset_section(section, config_path)
    version = section.get("version")
    if version not in (None, 1):
        raise ValueError(f"{config_path}: dataset.version must be 1")
    return {
        "path": str(config_path),
        "version": 1,
        "agent": agent,
        "api_profile": api_profile,
        **dataset,
    }


_MISSING = object()


def _local_api_profile() -> Any:
    """Return the local config's optional top-level api_profile override."""
    local_path = paths.CONFIG / "hqbd.local.yaml"
    if not local_path.is_file():
        return _MISSING
    try:
        data = yaml.safe_load(local_path.read_text(encoding="utf-8")) or {}
    except Exception:
        return _MISSING
    if isinstance(data, dict) and "api_profile" in data:
        return data["api_profile"]
    return _MISSING


def load_app_config(path: str | Path | None = None) -> dict[str, Any]:
    config = load_dataset_config(path)
    local_profile = _local_api_profile()
    api_profile = (
        local_profile
        if local_profile is not _MISSING
        else config["api_profile"]
    )
    if api_profile is not None and not isinstance(api_profile, str):
        raise ValueError("api_profile must be a string or null")
    return {
        "path": config["path"],
        "version": config["version"],
        "agent": config["agent"],
        "api_profile": api_profile,
    }


def _render(value: Any, context: dict[str, str]) -> Any:
    if isinstance(value, str):
        def repl(match: re.Match[str]) -> str:
            key = match.group(1)
            if key in context:
                return context[key]
            return match.group(0)

        return _PLACEHOLDER.sub(repl, value)
    if isinstance(value, list):
        return [_render(item, context) for item in value]
    if isinstance(value, dict):
        return {key: _render(item, context) for key, item in value.items()}
    return value


def _validate_question(raw: dict[str, Any], where: str) -> None:
    if not isinstance(raw, dict):
        raise ValueError(f"{where}: expected an object")
    extra = set(raw) - set(QUESTION_FIELDS)
    if extra:
        raise ValueError(
            f"{where}: runtime fields must live under `runtime` in task.json "
            f"(or in config/hqbd.yaml; found {sorted(extra)})"
        )
    task_id = raw.get("id")
    if not isinstance(task_id, str) or not task_id:
        raise ValueError(f"{where}: missing string id")
    if not isinstance(raw.get("prompt"), str):
        raise ValueError(f"{where}: missing string prompt")
    context = raw.get("context", {})
    if not isinstance(context, dict):
        raise ValueError(f"{where}: context must be an object")
    output_files = raw.get("output_files", [])
    if not isinstance(output_files, list):
        raise ValueError(f"{where}: output_files must be a list")


def resolve_record(
    raw: dict[str, Any],
    split: str,
    config: dict[str, Any],
    *,
    where: str = "record",
) -> dict[str, Any]:
    """Merge one task bundle document with its external runtime config."""
    if not isinstance(raw, dict):
        raise ValueError(f"{where}: expected an object")
    extra = set(raw) - _TASK_DOCUMENT_FIELDS
    if extra:
        raise ValueError(
            f"{where}: unknown field(s) {sorted(extra)}; put runtime overrides "
            "under the `runtime` key"
        )
    question = {key: value for key, value in raw.items() if key != "runtime"}
    _validate_question(question, where)
    task_id = question["id"]

    runtime_cfg = raw.get("runtime")
    if runtime_cfg is not None:
        if not isinstance(runtime_cfg, dict):
            raise ValueError(f"{where}: runtime must be a mapping or null")
        _check_keys(runtime_cfg, _TASK_FIELDS, f"{where}: runtime")
        task_profile = runtime_cfg.get("profile")
        if task_profile and str(task_profile) not in config["profiles"]:
            raise ValueError(
                f"{where}: runtime: unknown profile {task_profile!r}"
            )

    split_cfg = config["splits"].get(split)
    if split_cfg is None:
        raise ValueError(f"{config['path']}: unknown split {split!r}")

    merged = copy.deepcopy(config["defaults"])
    split_profile = split_cfg.get("profile")
    if split_profile:
        merged = _deep_merge(merged, config["profiles"][str(split_profile)])
    merged = _deep_merge(
        merged,
        {key: value for key, value in split_cfg.items() if key != "profile"},
    )

    rule_groups: dict[str, str] = {}
    for rule in config.get("rules", {}).get(split, []):
        match = re.search(rule["match"], task_id)
        if not match:
            continue
        rule_profile = rule.get("profile")
        if rule_profile:
            merged = _deep_merge(merged, config["profiles"][str(rule_profile)])
        merged = _deep_merge(
            merged,
            {
                key: value
                for key, value in rule.items()
                if key not in ("match", "profile")
            },
        )
        rule_groups = {
            key: value
            for key, value in match.groupdict().items()
            if value is not None
        }
        break

    if runtime_cfg:
        task_profile = runtime_cfg.get("profile")
        if task_profile:
            merged = _deep_merge(merged, config["profiles"][str(task_profile)])
        merged = _deep_merge(
            merged,
            {key: value for key, value in runtime_cfg.items() if key != "profile"},
        )

    category = merged.get("category")
    license_label = merged.get("license")
    mode = merged.get("mode")
    if category not in ("agent", "nonagent"):
        raise ValueError(f"{where}: invalid category {category!r}")
    if license_label not in ("commercial", "nocommercial"):
        raise ValueError(f"{where}: invalid license {license_label!r}")
    if not isinstance(mode, str) or not mode:
        raise ValueError(f"{where}: missing mode")
    if not isinstance(merged.get("runnable"), bool):
        raise ValueError(f"{where}: runnable must be boolean")

    context = {
        "id": task_id,
        "split": split,
        "category": str(category),
        "license": str(license_label),
        "mode": str(mode),
        **rule_groups,
    }
    merged = _render(merged, context)

    verifier = merged.get("verifier")
    if verifier is not None:
        if not isinstance(verifier, dict):
            raise ValueError(f"{where}: verifier must be a mapping or null")
        verifier = copy.deepcopy(verifier)
        verifier.setdefault("task_dir", f"tasks/{split}/{task_id}")

    record = {
        "id": task_id,
        "split": split,
        "category": category,
        "license": license_label,
        "mode": mode,
        "runnable": merged["runnable"],
        "prompt": question["prompt"],
        "context": question.get("context", {}),
        "output_files": question.get("output_files", []),
        "reference": question.get("reference"),
        "case_id": question.get("case_id"),
        "compose": merged.get("compose", ""),
        "image": merged.get("image", ""),
        "workdir": merged.get("workdir", ""),
        "workspace": merged.get("workspace"),
        "initial_workspace": merged.get("initial_workspace"),
        "requirements": merged.get("requirements"),
        "verifier": verifier,
    }
    for key in (
        "compose",
        "image",
        "workdir",
        "workspace",
        "initial_workspace",
        "requirements",
    ):
        value = record[key]
        if value is not None and not isinstance(value, str):
            raise ValueError(f"{where}: {key} must be a string or null")
    return record


def task_dirs(split: str) -> list[Path]:
    """Return task bundle directories for one split, sorted by id."""
    root = paths.split_dir(split)
    if not root.is_dir():
        raise FileNotFoundError(f"split directory not found: {root}")
    return sorted(
        (
            entry
            for entry in root.iterdir()
            if entry.is_dir() and not entry.name.startswith(".")
        ),
        key=lambda entry: entry.name,
    )


def read_task_document(task_dir: Path) -> dict[str, Any]:
    path = task_dir / "task.json"
    if not path.is_file():
        raise FileNotFoundError(f"missing task.json: {path}")
    try:
        document = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        raise ValueError(f"{path}: invalid JSON: {exc}") from exc
    if not isinstance(document, dict):
        raise ValueError(f"{path}: expected a JSON object")
    task_id = document.get("id")
    if isinstance(task_id, str) and task_id and task_id != task_dir.name:
        raise ValueError(
            f"{path}: id {task_id!r} does not match directory {task_dir.name!r}"
        )
    return document


def load_split_rows(
    split: str,
    *,
    config_path: str | Path | None = None,
    config: dict[str, Any] | None = None,
) -> list[dict[str, Any]]:
    """Scan one split's task bundles and return effective runtime records."""
    cfg = config if config is not None else load_dataset_config(config_path)
    rows: list[dict[str, Any]] = []
    for directory in task_dirs(split):
        rel = directory.relative_to(paths.ROOT) / "task.json"
        document = read_task_document(directory)
        rows.append(
            resolve_record(
                document,
                split,
                cfg,
                where=str(rel),
            )
        )
    return rows


def iter_task_bundles(split: str) -> Iterator[tuple[Path, dict[str, Any]]]:
    """Yield ``(task_dir, task.json mapping)`` for one split."""
    for directory in task_dirs(split):
        yield directory, read_task_document(directory)
