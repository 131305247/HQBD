import os
import harness_library as hrs_lb
import random
import pytest
import math

# Environment configuration
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = bool(os.getenv("WAVE"))


def call_runner(INPUT_DATA_WIDTH: int=32, INPUT_ADDR_WIDTH: int=16, BUFFER_DEPTH: int=8):
    parameters = {
        "INPUT_DATA_WIDTH": INPUT_DATA_WIDTH,
        "INPUT_ADDR_WIDTH": INPUT_ADDR_WIDTH,
        "BUFFER_DEPTH": BUFFER_DEPTH,
    }
    plusargs = []
    try:
        args = []
        if sim == "xcelium":
            args = ("-coverage all", " -covoverwrite", "-sv", "-covtest test", "-svseed random")

        hrs_lb.runner(
            wave=wave,
            toplevel=toplevel,
            plusargs=plusargs,
            module=module,
            src=verilog_sources,
            sim=sim,
            args=args,
            parameter=parameters
        )
        hrs_lb.coverage_report("assertion")
        hrs_lb.covt_report_check()
    except SystemExit:
        # hrs_lb.save_vcd(wave, toplevel, new_name=f"waveform_test")
        raise SystemError("simulation failed due to assertion failed in your test")

# ---------------------------------------------------------------------------
# Random Parameterized Write Buffer Merge Tests
# ---------------------------------------------------------------------------
# Generate random parameters for the write_buffer_merge testbench and run the test multiple times.
@pytest.mark.parametrize("random_test", range(3))
def test_random_write_buffer_merge(random_test):
  # Generate random parameters
  INPUT_DATA_WIDTH = random.randint(8, 32)  # Random input data width (8 to 32 bits)
  INPUT_ADDR_WIDTH = random.randint(8, 32)  # Random input address width (8 to 32 bits)
  BUFFER_DEPTH = 2**(math.ceil(math.log2(random.randint(2, 8))))

  # Run the test with the generated parameters
  call_runner(INPUT_DATA_WIDTH=INPUT_DATA_WIDTH, INPUT_ADDR_WIDTH=INPUT_ADDR_WIDTH, BUFFER_DEPTH=BUFFER_DEPTH)
