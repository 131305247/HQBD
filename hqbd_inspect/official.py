"""Official Inspect entry points for HQBD v0.2.3.

Use these with the standard ``inspect`` CLI, for example:

    PYTHONPATH=. .venv/bin/inspect eval hqbd_inspect/official.py@agent_nocommercial \
        -T agent=claude-code --model anthropic/<model>
    PYTHONPATH=. .venv/bin/inspect eval hqbd_inspect/official.py@agent_nocommercial \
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
from hqbd_inspect.compat import install_anthropic_thinking_compat
from hqbd_inspect.solvers import reset_workspace
from hqbd_inspect.tasks import build_task

# Required when the Inspect CLI runs in its own process (run_inspect.py execs it).
install_anthropic_thinking_compat()


def _agent_chain(agent: str = "hqbd") -> Solver:
    return chain(reset_workspace(), *create_agent_solvers(agent))


@task
def agent_nocommercial(agent: str = "hqbd") -> Task:
    """Agent tasks in the non-commercial class."""
    return build_task("agent_nocommercial", agent=agent)


@task
def agent_commercial(agent: str = "hqbd") -> Task:
    """Agent tasks in the commercial class (no runnable sample in this image)."""
    return build_task("agent_commercial", agent=agent)


@task
def nonagent_nocommercial() -> Task:
    """Non-agent generation + comprehension tasks in the non-commercial class."""
    return build_task("nonagent_nocommercial")


@task
def nonagent_commercial() -> Task:
    """Non-agent tasks in the commercial class (no runnable sample in this image)."""
    return build_task("nonagent_commercial")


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
