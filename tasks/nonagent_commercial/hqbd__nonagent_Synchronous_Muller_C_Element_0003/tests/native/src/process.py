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
    result = subprocess.run(cmd, shell=True)
    assert result.returncode == 0, "Simulation didn't run correctly."

# ----------------------------------------
# - Generate Coverage
# ----------------------------------------
@pytest.mark.usefixtures(scope='test_simulate')
def test_coverage():
    cmd = "imc -load /code/rundir/cov_work/scope/test -exec /src/coverage.cmd"
    result = subprocess.run(cmd, shell=True)
    assert result.returncode == 0, "Coverage merge didn't run correctly."

# ----------------------------------------
# - Report
# ----------------------------------------
@pytest.mark.usefixtures(scope='test_coverage')
def test_report():
    metrics = {}
    try:
        with open("/code/rundir/coverage.log") as f:
            lines = f.readlines()
    except FileNotFoundError:
        raise FileNotFoundError("Couldn't find the coverage.log file.")

    # ----------------------------------------
    # - Evaluate Report
    # ----------------------------------------
    column = re.split(r'\s{2,}', lines[0].strip())
    for line in lines[2:]:
        info = re.split(r'\s{2,}', line.strip())
        inst = info[0].lstrip('|-')
        metrics [inst] = {column[i]: info[i].split('%')[0] for i in range(1, len(column))}
    print("Parsed Metrics:")
    print(metrics)

    # Ensure TARGET environment variable is set
    target = os.getenv("TARGET")
    if not target:
        raise ValueError("TARGET environment variable is not set.")
    target = float(target)

    # Check coverage for the DUT or specific key
    dut = "sync_muller_c_element_inst"  # Replace this with the DUT key you want to check
    if dut in metrics and "Overall Average" in metrics[dut]:
        assert float(metrics[dut]["Overall Average"]) >= target, "Didn't achieve the required coverage result."
    else:
        # Log available keys for debugging
        print(f"Available keys in metrics: {metrics.keys()}")
        assert False, f"Coverage data for '{dut}' is not available."
