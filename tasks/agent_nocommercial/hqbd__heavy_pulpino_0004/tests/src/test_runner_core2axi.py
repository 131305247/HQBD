import os
from cocotb_tools.runner import get_runner
import pytest

verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = os.getenv("WAVE")

def test_runner(request):
    parameters = {}
    parameters['AXI_ADDR_WIDTH'] = 32
    parameters['AXI_DATA_WIDTH'] = 64
    parameters['AXI_ID_WIDTH'] = 1
    parameters['AXI_USER_WIDTH'] = 6

    runner = get_runner(sim)
    runner.build(
        sources=verilog_sources,
        hdl_toplevel=toplevel,
        # Arguments
        parameters=parameters,
        always=True,
        clean=True,
        verbose=True,
        timescale=("1ns", "1ns"),
        log_file="build.log")

    runner.test(hdl_toplevel=toplevel,
                test_module=module,
                waves=True)

if __name__ == "__main__":
    test_runner()
