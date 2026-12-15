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


def call_runner(NUM_INPUT: int=2, PIPE_DEPTH: int=1):
    parameters = {
        "NUM_INPUT": NUM_INPUT,
        "PIPE_DEPTH": PIPE_DEPTH,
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


# Random Synchronous Muller C Element Tests
# Generate random parameters for the Synchronous Muller C Element testbench and run the test multiple times
@pytest.mark.parametrize("random_test", range(3))
def test_random_sync_muller_c_element(random_test):
  # Generate random dimensions for the matrices
  NUM_INPUT = random.randint(1, 8)
  PIPE_DEPTH = random.randint(1, 8)

  # Run the test with the generated parameters
  call_runner(NUM_INPUT=NUM_INPUT, PIPE_DEPTH=PIPE_DEPTH)

