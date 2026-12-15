import os
import re
from cocotb_tools.runner import get_runner
import pytest
import subprocess

verilog_sources   = os.getenv("VERILOG_SOURCES").split()
toplevel_lang     = os.getenv("TOPLEVEL_LANG")
sim               = os.getenv("SIM", "icarus")
toplevel          = os.getenv("TOPLEVEL")
module            = os.getenv("MODULE")
wave              = os.getenv("WAVE")

data_width       = int(os.getenv("DATA_WIDTH", "8"))
num_inputs       = int(os.getenv("NUM_INPUTS", "4"))
register_output  = int(os.getenv("REGISTER_OUTPUT", "0"))
has_default      = int(os.getenv("HAS_DEFAULT", "0"))
default_value    = os.getenv("DEFAULT_VALUE", "8'h00")

@pytest.mark.usefixtures(scope='session')
def test_simulate():
    runner = get_runner(sim)
    parameters = {
        "DATA_WIDTH": data_width,
        "NUM_INPUTS": num_inputs,
        "REGISTER_OUTPUT": register_output,
        "HAS_DEFAULT": has_default,
        "DEFAULT_VALUE": default_value
    }
    runner.build(
        sources=verilog_sources,
        hdl_toplevel=toplevel,
        always=True,
        clean=True,
        verbose=True,
        build_args=(
            "-coverage",
            "all",
            "-covoverwrite",
            "-covtest",
            "test"
        ),
        timescale=("1ns", "1ns"),
        log_file="build.log",
        parameters=parameters
    )
    runner.test(
        hdl_toplevel=toplevel,
        test_module=module,
        waves=True
    )

@pytest.mark.usefixtures(scope='test_simulate')
def test_coverage():
    cmd = 'imc -load /code/rundir/sim_build/cov_work/scope/test -execcmd "report -metrics assertion -all -aspect sim -assertionStatus -overwrite -text -out coverage.log"'
    assert subprocess.run(cmd, shell=True), "Coverage report failed."

@pytest.mark.usefixtures(scope='test_coverage')
def test_report():
    metrics = {}
    with open("/code/rundir/coverage.log") as f:
        lines = f.readlines()
    column = re.split(r'\s{2,}', lines[0].strip())
    for line in lines[2:]:
        info = re.split(r'\s{2,}', line.strip())
        inst = info[0].lstrip('|-')
        metrics[inst] = {column[i]: info[i].split('%')[0] for i in range(1, len(column))}

    if "Overall Average" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Overall Average"]) >= float(os.getenv("TARGET")), "Coverage below target."
    elif "Assertion" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Assertion"]) >= 100.0, "Assertion coverage below 100%."
    elif "Toggle" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Toggle"]) >= float(os.getenv("TARGET")), "Toggle coverage below target."
    elif "Block" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Block"]) >= float(os.getenv("TARGET")), "Block coverage below target."
    else:
        assert False, "No recognized coverage metric found."

if __name__ == "__main__":
    test_simulate()
