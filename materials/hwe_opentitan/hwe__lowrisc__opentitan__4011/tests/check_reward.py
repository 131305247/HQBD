#!/usr/bin/env python3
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
Path("/logs/verifier/reward.txt").write_text(f"{reward}\n", encoding="utf-8")
print(json.dumps({"tb_rc": tb_rc, "expected": expected, "results": results, "reward": reward}))
sys.exit(0 if reward else 1)
