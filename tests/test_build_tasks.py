from __future__ import annotations

import importlib.util
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOL = ROOT / "tools" / "build_tasks.py"


def load_tool():
    spec = importlib.util.spec_from_file_location("build_tasks", TOOL)
    module = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    spec.loader.exec_module(module)
    return module


try:
    import yaml  # noqa: F401
except ImportError:  # pragma: no cover
    yaml = None


@unittest.skipIf(yaml is None, "PyYAML not installed")
class ServiceSelectionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.tool = load_tool()

    def test_keeps_oss_and_build_drops_commercial(self) -> None:
        compose = """
services:
  direct:
    image: __OSS_SIM_IMAGE__
    working_dir: /code/rundir
    env_file: ./src/.env
    command: pytest /src/test_runner.py -v
  built:
    build: .
    working_dir: /code/rundir
    command: pytest /src/test_runner.py -v
  xrun:
    image: __VERIF_EDA_IMAGE__
    command: pytest /src/process.py -v
"""
        services = self.tool.writable_services(compose)
        names = [service["name"] for service in services]
        self.assertEqual(names, ["direct", "built"])
        self.assertNotIn("__VERIF_EDA_IMAGE__", self.tool.sanitized_compose(services))

    def test_run_script_has_reward_and_commands(self) -> None:
        services = [
            {
                "name": "direct",
                "working_dir": "/code/rundir",
                "env_file": "./src/.env",
                "command": "pytest /src/test_runner.py -v",
                "command_file": "/tests/cmd_0.sh",
            }
        ]
        script = self.tool.run_script(services)
        self.assertIn("run_one", script)
        self.assertIn("/tests/cmd_0.sh", script)
        self.assertIn("echo 1 > /logs/verifier/reward.txt", script)
        self.assertIn("/tests/src/.env", script)
        # CVDP .env files use `KEY = value`; they must never be sourced.
        self.assertNotIn('. "$envfile"', script)
        self.assertIn("load_env", script)

    def test_env_loader_parses_cvdp_format(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            env = Path(tmp) / ".env"
            env.write_text(
                "SIM             = icarus\n"
                "VERILOG_SOURCES = /code/a.sv /code/b.sv\n"
                "PYTHONPATH      = /src\n",
                encoding="utf-8",
            )
            script = (
                self.tool.ENV_LOADER
                + '\nload_env "$1"\nprintf "%s|%s|%s" "$SIM" "$VERILOG_SOURCES" "$PYTHONPATH"\n'
            )
            result = subprocess.run(
                ["bash", "-c", script, "bash", str(env)],
                capture_output=True,
                text=True,
                timeout=30,
            )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "icarus|/code/a.sv /code/b.sv|/src")

    def test_hwe_repo_home(self) -> None:
        self.assertEqual(
            self.tool.repo_home({"org": "OpenXiangShan", "repo": "XiangShan"}),
            "xiangshan",
        )
        self.assertEqual(self.tool.repo_home({"org": "lowRISC", "repo": "ibex"}), "ibex")

    def test_hwe_test_sh_resets_and_scores(self) -> None:
        script = self.tool.hwe_test_sh("ibex", "abc123")
        self.assertIn('REPO="/home/ibex"', script)
        self.assertIn('BASE_SHA="abc123"', script)
        self.assertIn("git reset --hard", script)
        # The image already baked prepare_script into the baseline commit; the
        # verifier must not re-run it against finalized submodules.
        self.assertNotIn("prepare_script.sh", script)
        self.assertIn("tb_script.sh", script)
        self.assertIn("check_reward.py", script)
        self.assertNotIn("trap", script)


if __name__ == "__main__":
    unittest.main()
