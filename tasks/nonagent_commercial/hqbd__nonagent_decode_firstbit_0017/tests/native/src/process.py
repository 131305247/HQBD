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
    # Check the process return code instead of just the object
    sim_result = subprocess.run(cmd, shell=True)
    assert sim_result.returncode == 0, "Simulation didn't ran correctly."

# ----------------------------------------
# - Generate Coverage
# ----------------------------------------

@pytest.mark.usefixtures(scope='test_simulate')
def test_coverage():

    cmd = "imc -load /code/rundir/cov_work/scope/test -exec /src/coverage.cmd"
    cov_result = subprocess.run(cmd, shell=True)
    assert cov_result.returncode == 0, "Coverage merge didn't ran correctly."

# ----------------------------------------
# - Report
# ----------------------------------------

@pytest.mark.usefixtures(scope='test_coverage')
def test_report():

    metrics = {}

    with open("/code/rundir/coverage.log") as f:
        lines = f.readlines()

    # ----------------------------------------
    # - Evaluate Report
    # ----------------------------------------

    # Start parsing from the third line to skip headers and separators
    for line in lines[2:]:
        info = line.split()

        # Skip lines that don't have at least three columns
        if len(info) < 3:
            continue

        # Skip lines if the second or third columns do not end with '%'
        # (which indicates they do not contain valid coverage data)
        if not info[1].endswith('%') or not info[2].endswith('%'):
            continue

        inst = info[0]
        avg  = info[1]
        cov  = info[2]

        # Clean up instance name (remove special chars/pipes/dashes)
        inst = re.sub(r'[\W]', '', inst)

        metrics[inst] = {
            "Average": float(avg[:-1]),   # remove '%' and convert to float
            "Covered": float(cov[:-1])    # remove '%' and convert to float
        }

    # Finally, ensure the coverage for 'dut' is at least the target
    assert metrics["dut"]["Average"] >= float(os.getenv("TARGET")), "Didn't achieved the required coverage result."
