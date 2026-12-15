import os

from cocotb_tools.runner import get_runner

import harness_library as hrs_lb
import pytest
import random

verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = bool(os.getenv("WAVE"))

def runner(NBW_DLY: int = 5, NBW_BEANS: int = 2, NS_BEANS: int = 4):
    # Simulation parameters
    parameter = {
        "NBW_DLY": NBW_DLY,
        "NBW_BEANS": NBW_BEANS,
        "NS_BEANS": NS_BEANS
    }

    # Debug information
    print(f"\n[DEBUG] Running simulation with NBW_DLY={NBW_DLY}")
    print(f"[DEBUG] Running simulation with NBW_BEANS={NBW_BEANS}")
    print(f"[DEBUG] Running simulation with NS_BEANS={NS_BEANS}")
    print(f"[DEBUG] Parameters: {parameter}")

    print("Inside Runner")
    runner = get_runner("xcelium")
    runner.build(
        sources=verilog_sources,
        hdl_toplevel=toplevel,
        build_args = ("-coverage all", " -covoverwrite", "-sv", "-covtest test", "-svseed random"),
        parameters = parameter,
        always=True,
        clean=True,
        verbose=False,
        timescale=("1ns", "1ns"),
        log_file="sim.log")
    print("Running")    
    runner.test(hdl_toplevel=toplevel, test_module=module, waves=True)
    hrs_lb.coverage_report("assertion")
    hrs_lb.covt_report_check()

# Generate default and a random size
random_nbw_dly   = [5] + [random.randint(3, 8) for _ in range(1)]
random_nbw_beans = [2] + [random.randint(3, 8) for _ in range(1)]

# Parametrize test for different random data sizes
@pytest.mark.parametrize("NBW_DLY", random_nbw_dly)
@pytest.mark.parametrize("NBW_BEANS", random_nbw_beans)
def test_data(NBW_DLY, NBW_BEANS):
    random_ns_beans = 2**NBW_BEANS
    # Run the simulation with specified parameters
    runner(NBW_DLY=NBW_DLY, NBW_BEANS=NBW_BEANS, NS_BEANS=random_ns_beans)
