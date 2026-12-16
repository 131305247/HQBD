"""Official Inspect entry points for HQBD v0.2.3.

Use these with the standard ``inspect`` CLI, for example:

    PYTHONPATH=. .venv/bin/inspect eval hqbd_inspect/official.py@cvdp_agentic \
        -T agent=claude-code --model anthropic/<model>
    PYTHONPATH=. .venv/bin/inspect eval hqbd_inspect/official.py@cvdp_agentic \
        --solver hqbd_inspect/official.py@hqbd_claude_code_agent

Credentials are read by ``run_inspect.py`` (or export ANTHROPIC_* yourself).
No evaluation budgets are configured by these entry points.
"""

from __future__ import annotations

import sys
from pathlib import Path

_ROOT = Path(__file__).resolve().parent.parent
if str(_ROOT) not in sys.path:
    sys.path.insert(0, str(_ROOT))

from inspect_ai import Task, task
from inspect_ai.solver import Solver, chain, solver

from hqbd_inspect.agents import create_agent_solvers
from hqbd_inspect.solvers import reset_workspace
from hqbd_inspect.tasks import build_task


def _agent_chain(agent: str = "hqbd") -> Solver:
    return chain(reset_workspace(), *create_agent_solvers(agent))


@task
def cvdp_agentic(agent: str = "hqbd") -> Task:
    """CVDP v1.1.0 agentic code generation (OSS simulator)."""
    return build_task("cvdp_agentic", agent=agent)


@task
def hwe(agent: str = "hqbd") -> Task:
    """HWE-bench published tasks (no OpenTitan/VCS)."""
    return build_task("hwe", agent=agent)


@task
def cvdp_heavy(agent: str = "hqbd") -> Task:
    """CVDP v1.1.0 heavy agentic code generation."""
    return build_task("cvdp_heavy", agent=agent)


@task
def cvdp_nonagentic() -> Task:
    """CVDP v1.1.0 non-agentic code generation."""
    return build_task("cvdp_nonagentic")


@task
def cvdp_comprehension() -> Task:
    """CVDP v1.1.0 non-agentic code comprehension."""
    return build_task("cvdp_comprehension")


@solver
def hqbd_agent(agent: str = "hqbd") -> Solver:
    """HQBD agent chain with a selectable agent name."""
    return _agent_chain(agent)


@solver
def hqbd_react_agent() -> Solver:
    """HQBD prompt + official Inspect ``react()`` agent + artifacts."""
    return _agent_chain("hqbd")


@solver
def hqbd_claude_code_agent() -> Solver:
    """HQBD prompt + official ``inspect_swe.claude_code()`` + artifacts."""
    return _agent_chain("claude-code")


@solver
def hqbd_codex_agent() -> Solver:
    """HQBD prompt + official ``inspect_swe.codex_cli()`` + artifacts."""
    return _agent_chain("codex")
