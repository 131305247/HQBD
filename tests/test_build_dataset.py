from __future__ import annotations

import importlib.util
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOL = ROOT / "tools" / "build_dataset.py"
SOURCE = ROOT.parent / "HQBD_v0.1.0"


def load_tool():
    spec = importlib.util.spec_from_file_location("build_dataset", TOOL)
    module = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    spec.loader.exec_module(module)
    return module


class HarnessVariantTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.tool = load_tool()

    def test_standard(self) -> None:
        record = {"harness": {"docker-compose.yml": "services: {}\n", "src/test_runner.py": ""}}
        flags = self.tool.harness_flags(record)
        self.assertEqual(flags, ["standard"])
        self.assertEqual(self.tool.variant(flags), "standard")

    def test_commercial_service(self) -> None:
        record = {
            "harness": {
                "docker-compose.yml": "image: __VERIF_EDA_IMAGE__\n",
                "src/test_runner.py": "",
            }
        }
        self.assertEqual(self.tool.variant(self.tool.harness_flags(record)), "commercial_service")

    def test_compose_build(self) -> None:
        record = {
            "harness": {
                "docker-compose.yml": "services:\n  direct:\n    build: .\n",
                "src/test_runner.py": "",
            }
        }
        self.assertEqual(self.tool.variant(self.tool.harness_flags(record)), "compose_build")

    def test_multi_runner(self) -> None:
        record = {
            "harness": {
                "docker-compose.yml": "services: {}\n",
                "src/test_runner_a.py": "",
                "src/test_runner_b.py": "",
            }
        }
        self.assertEqual(self.tool.variant(self.tool.harness_flags(record)), "multi_runner")

    def test_nested_runner(self) -> None:
        record = {
            "harness": {
                "docker-compose.yml": "services: {}\n",
                "src/sub/test_runner.py": "",
            }
        }
        self.assertEqual(self.tool.variant(self.tool.harness_flags(record)), "nested_runner")

    def test_task_names(self) -> None:
        cvdp = {"source": "CVDP", "hqbd_id": "hqbd_agentic_a_0001"}
        self.assertEqual(self.tool.task_name(cvdp), "cvdp__hqbd_agentic_a_0001")
        hwe = {"source": "HWE-bench", "native_id": "lowRISC/ibex#2232"}
        self.assertEqual(self.tool.task_name(hwe), "hwe__lowrisc__ibex__2232")


class RealBuildTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        if not (SOURCE / "datasets" / "hqbd_v0.1.0").is_dir():
            raise unittest.SkipTest("HQBD v0.1.0 source not available")
        cls.tool = load_tool()

    def test_counts(self) -> None:
        outputs, manifest = self.tool.build(SOURCE, strict_oss=False)
        self.assertEqual(manifest["counts"]["cvdp"], 98)
        self.assertEqual(manifest["counts"]["hwe"], 172)
        self.assertEqual(manifest["counts"]["total"], 270)
        self.assertIn("cvdp_agentic_oss.jsonl", outputs)
        self.assertIn("hwe_published.jsonl", outputs)

    def test_strict_counts(self) -> None:
        _, manifest = self.tool.build(SOURCE, strict_oss=True)
        self.assertEqual(manifest["counts"]["cvdp"], 92)
        self.assertEqual(manifest["counts"]["hwe"], 172)
        self.assertEqual(manifest["counts"]["total"], 264)


if __name__ == "__main__":
    unittest.main()
