import os
from pathlib import Path
from cocotb_tools.runner import get_runner
import pytest

# Fetch environment variables for simulation setup
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang = os.getenv("TOPLEVEL_LANG", "verilog")
sim = os.getenv("SIM", "icarus")
toplevel = os.getenv("TOPLEVEL", "sm_top")
module = os.getenv("MODULE", "test_sm_top")
wave = os.getenv("WAVE", "1")

def runner():
    """Runs the simulation for the sm_top design."""
    simulation_runner = get_runner(sim)

    simulation_runner.build(
        sources=verilog_sources,
        hdl_toplevel=toplevel,
        always=True,
        clean=True,
        waves=(wave == "1"),
        verbose=True,
        timescale=("1ns", "1ns"),
        log_file="build.log"
    )

    simulation_runner.test(
        hdl_toplevel=toplevel,
        test_module=module,
        waves=(wave == "1")
    )

# Pytest entry point
@pytest.mark.simulation
def test_sm_top():
    """Pytest function to execute the sm_top testbench."""
    print("Running sm_top testbench...")
    runner()
