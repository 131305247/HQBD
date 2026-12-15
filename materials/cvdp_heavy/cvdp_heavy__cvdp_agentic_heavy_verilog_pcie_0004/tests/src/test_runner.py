import cocotb
import os
import pytest
import random
from cocotb_tools.runner import get_runner

# Environment configuration
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = bool(os.getenv("WAVE"))

def runner(INPUT_WIDTH: int = 2, COUNT_WIDTH: int = 4):
    # Simulation parameters
    parameter = {
        "INPUT_WIDTH": INPUT_WIDTH,
        "COUNT_WIDTH": COUNT_WIDTH
    }

    # Debug information
    print(f"[DEBUG] Running simulation with INPUT_WIDTH={INPUT_WIDTH}, COUNT_WIDTH={COUNT_WIDTH}")
    print(f"[DEBUG] Parameters: {parameter}")

    # Configure and run the simulation
    sim_runner = get_runner(sim)
    sim_runner.build(
        sources=verilog_sources,
        hdl_toplevel=toplevel,
        parameters=parameter,
        always=True,
        clean=True,
        verbose=True,
        timescale=("1ns", "1ns"),
        log_file="sim.log"
    )

    # Run the test
    sim_runner.test(hdl_toplevel=toplevel, test_module=module, waves=True)

def generate_param_set(default_val, min_val=2, max_val=8, extra=3):
    values = {default_val, min_val}
    while len(values) < extra + 2:
        values.add(random.randint(min_val + 1, max_val))
    return sorted(values)

INPUT_WIDTH_vals = generate_param_set(default_val=2,extra=1)
COUNT_WIDTH_vals = generate_param_set(default_val=4,extra=1)

# Parametrize test for combinations of INPUT_WIDTH and COUNT_WIDTH
@pytest.mark.parametrize("INPUT_WIDTH", INPUT_WIDTH_vals)
@pytest.mark.parametrize("COUNT_WIDTH", COUNT_WIDTH_vals)
@pytest.mark.parametrize("test", range(3))
def test_pulse_merge(INPUT_WIDTH, COUNT_WIDTH, test):
    # Run the simulation with specified parameters
    runner(INPUT_WIDTH=INPUT_WIDTH, COUNT_WIDTH=COUNT_WIDTH)
