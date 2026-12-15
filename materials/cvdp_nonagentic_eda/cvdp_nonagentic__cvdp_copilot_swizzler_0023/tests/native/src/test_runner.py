import os
import re
import pytest
import subprocess
from cocotb_tools.runner import get_runner

# Read environment variables
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = os.getenv("WAVE")

# Additional parameters
N_default       = "8"
MAPPING_default = "{3'd7,3'd5,3'd6,3'd4,3'd3,3'd1,3'd2,3'd0}"

N_val = os.getenv("N", N_default)
MAPPING_val = os.getenv("MAPPING", MAPPING_default)

@pytest.mark.usefixtures(scope='session')
def test_simulate():
    runner = get_runner(sim)

    # Pass parameters to the HDL build
    # For Verilog: these become module parameters in your DUT
    runner.build(
        sources=verilog_sources,
        hdl_toplevel=toplevel,
        always=True,
        clean=True,
        verbose=True,
        parameters={
            "N":       N_val,
            "MAPPING": MAPPING_val
        },
        build_args=(
            "-coverage",
            "all",
            "-covoverwrite",
            "-covtest",
            "test"
        ),
        timescale=("1ns", "1ns"),
        log_file="build.log"
    )
    runner.test(
        hdl_toplevel=toplevel,
        test_module=module,
        waves=True
    )

@pytest.mark.usefixtures(scope='test_simulate')
def test_coverage():
    # Example coverage report command (Mentor/Siemens or Cadence tools vary)
    cmd = (
        'imc -load /code/rundir/sim_build/cov_work/scope/test '
        '-execcmd "report -metrics assertion -all -aspect sim '
        '-assertionStatus -overwrite -text -out coverage.log"'
    )
    result = subprocess.run(cmd, shell=True)
    assert result.returncode == 0, "Coverage report generation failed."

@pytest.mark.usefixtures(scope='test_coverage')
def test_report():
    metrics = {}
    with open("/code/rundir/coverage.log") as f:
        lines = f.readlines()
    column = re.split(r'\s{2,}', lines[0].strip())
    for line in lines[2:]:
        info = re.split(r'\s{2,}', line.strip())
        inst = info[0].lstrip('|-')
        metrics[inst] = {
            column[i]: info[i].split('%')[0] for i in range(1, len(column))
        }
    if "Overall Average" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Overall Average"]) \
            >= float(os.getenv("TARGET", "90.0")), "Coverage below target."
    elif "Assertion" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Assertion"]) >= 100.0, \
            "Assertion coverage below 100%."
    elif "Toggle" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Toggle"]) \
            >= float(os.getenv("TARGET", "90.0")), "Toggle coverage below target."
    elif "Block" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Block"]) \
            >= float(os.getenv("TARGET", "90.0")), "Block coverage below target."
    else:
        assert False, "No recognized coverage metric found."

if __name__ == "__main__":
    test_simulate()
