import os
import re
import subprocess
import pytest

# ----------------------------------------
# - Simulate
# ----------------------------------------

@pytest.mark.usefixtures(scope='session')
def test_simulate():
    cmd = "xrun -coverage all /src/*.sv /code/verif/*.sv -covtest test -seed random -covoverwrite"
    assert subprocess.run(cmd, shell=True), "Simulation didn't ran correctly."

# ----------------------------------------
# - Generate Coverage
# ----------------------------------------

@pytest.mark.usefixtures(scope='test_simulate')
def test_coverage():
    cmd = "imc -load /code/rundir/cov_work/scope/test -exec /src/coverage.cmd"
    assert subprocess.run(cmd, shell=True), "Coverage merge didn't ran correctly."

# ----------------------------------------
# - Report
# ----------------------------------------

@pytest.mark.usefixtures(scope='test_coverage')
def test_report():
    metrics = {}

    with open("/code/rundir/coverage.log") as f:
        lines = f.readlines()

    # Regular expression to capture the three columns.
    # It expects:
    #   - a name field (which may include tree markers)
    #   - a percentage (or "n/a") for overall average
    #   - a percentage (or "n/a") for overall covered
    regex = re.compile(
        r'^(?P<name>.*?)\s+(?P<avg>(?:\d+\.\d+%|n/a))\s+(?P<cov>(?:\d+\.\d+%|n/a))'
    )

    # Process each line (skip header/separator lines)
    for line in lines[2:]:
        match = regex.match(line)
        if not match:
            continue  # Skip lines that do not match our expected format

        inst = match.group("name").strip()
        # Remove any tree markers (e.g. "|--") by splitting on '--'
        if '--' in inst:
            inst = inst.split('--')[-1].strip()

        avg_str = match.group("avg")
        cov_str = match.group("cov")

        # Convert the percentages (remove the '%' if present)
        avg_val = float(avg_str.rstrip('%')) if avg_str != "n/a" else 0.0
        cov_val = float(cov_str.rstrip('%')) if cov_str != "n/a" else 0.0

        metrics[inst] = {
            "Average": avg_val,
            "Covered": cov_val
        }

    # For DUT, check that the overall average meets the TARGET env variable.
    required = float(os.getenv("TARGET", "0"))
    assert metrics["dut"]["Average"] >= required, "Didn't achieved the required coverage result."
