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

def runner(DMA_IMM_ENABLE: int = 0, DMA_IMM_WIDTH: int = 32):
    # Simulation parameters
    parameter = {
        "DMA_IMM_ENABLE": DMA_IMM_ENABLE,
        "DMA_IMM_WIDTH": DMA_IMM_WIDTH
    }

    # Debug information
    print(f"[DEBUG] Running simulation with DMA_IMM_ENABLE={DMA_IMM_ENABLE}, DMA_IMM_WIDTH={DMA_IMM_WIDTH}")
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

# Parameter values to test
DMA_IMM_ENABLE_vals = [0, 1]
DMA_IMM_WIDTH_vals = [16, 32]

# Parametrize test for combinations of DMA_IMM_ENABLE and DMA_IMM_WIDTH
@pytest.mark.parametrize("DMA_IMM_ENABLE", DMA_IMM_ENABLE_vals)
@pytest.mark.parametrize("DMA_IMM_WIDTH", DMA_IMM_WIDTH_vals)
@pytest.mark.parametrize("test", range(3))
def test_example_core(DMA_IMM_ENABLE, DMA_IMM_WIDTH, test):
    # Run the simulation with specified parameters
    runner(DMA_IMM_ENABLE=DMA_IMM_ENABLE, DMA_IMM_WIDTH=DMA_IMM_WIDTH)
