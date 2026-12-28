import os
import re
import subprocess
import pytest

# ----------------------------------------
# - Simulate
# ----------------------------------------

@pytest.mark.usefixtures(scope='session')
def test_simulate():

    cmd = "xrun -coverage all /src/sync_serial_communication_top.sv /code/verif/sync_serial_communication_top.sv -covtest test -seed random -covoverwrite"
    assert(subprocess.run(cmd, shell=True)), "Simulation didn't ran correctly."

# ----------------------------------------
# - Generate Coverage
# ----------------------------------------

@pytest.mark.usefixtures(scope='test_simulate')
def test_coverage():

    cmd = "imc -load /code/rundir/cov_work/scope/test -exec /src/coverage.cmd"
    assert(subprocess.run(cmd, shell=True)), "Coverage merge didn't ran correctly."

# ----------------------------------------
# - Report
# ----------------------------------------

@pytest.mark.usefixtures(scope='test_coverage')
def test_report():
    metrics = {}

    # Open the coverage log file
    with open("/code/rundir/coverage.log") as f:
        lines = f.readlines()

    # Iterate through lines, starting from the 3rd line (index 2)
    for line in lines[2:]:
        try:
            # Split the line into components
            info = line.split()

            # Ensure the line has at least 3 components
            if len(info) < 3:
                print(f"Skipping malformed line: {line.strip()}")
                continue

            # Extract and clean the module name
            inst = re.sub(r'[\W|]', '', info[0])  # Remove non-alphanumeric and special characters
            avg = info[1].replace('%', '')       # Remove percentage symbol from average coverage
            cov = info[2].replace('%', '')       # Remove percentage symbol from covered coverage

            # Convert the average and covered percentages to floats
            metrics[inst] = {
                "Average": float(avg),
                "Covered": float(cov)
            }

        except ValueError as e:
            # Skip malformed lines that cannot be parsed
            print(f"Error parsing line: {line.strip()} - {e}")
            continue

    # Check the target coverage for the module
    target = float(os.getenv("TARGET", "80"))  # Default target coverage is 90%
    assert metrics.get("uut", {}).get("Average", 0) >= target, \
        f"Didn't achieve the required coverage result. Expected: {target}, Got: {metrics.get('uut_sync_communication_top', {}).get('Average', 0)}"