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



def call_runner(DATA_WIDTH, ARRAY_SIZE):
   
    plusargs = []
    try:
        args = []
        if sim == "xcelium":
            args = ("-coverage all", " -covoverwrite", "-sv", "-covtest test", "-svseed random")

        hrs_lb.runner(
            wave=wave,
            toplevel=toplevel,
            plusargs=plusargs,
            parameter={'DATA_WIDTH': DATA_WIDTH, 'ARRAY_SIZE' : ARRAY_SIZE},
            module=module,
            src=verilog_sources,
            sim=sim,
            args=args
        )
        hrs_lb.coverage_report("assertion")
        hrs_lb.covt_report_check()
        hrs_lb.xrun_tb()
    except SystemExit:
        # hrs_lb.save_vcd(wave, toplevel, new_name=f"waveform_test")
        raise SystemError("simulation failed due to assertion failed in your test")


# Parametrize test for different WIDTH and SIGNED_EN
@pytest.mark.parametrize("DATA_WIDTH", [6,32])
@pytest.mark.parametrize("ARRAY_SIZE", [8,15])

def test_bst(DATA_WIDTH, ARRAY_SIZE):
    # Log the randomized WIDTH
    print(f'Running with: DATA_WIDTH = {DATA_WIDTH}, ARRAY_SIZE = {ARRAY_SIZE}')

    # Call the runner function with the randomized WIDTH
    call_runner(DATA_WIDTH,ARRAY_SIZE)
