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


def call_runner(WIDTH):
    parameters = {
        "WIDTH": WIDTH,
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


def get_powers_of_two_pairs(iterations):
    value = 2
    pairs = []
    for _ in range(iterations):
        pairs.append(value)
        value *= 2
    return pairs

# Test the function
pairs = get_powers_of_two_pairs(1)
#print(pairs)

# random test
@pytest.mark.parametrize("WIDTH",pairs)
def test(WIDTH):
    print(f'Running with: WIDTH = {WIDTH}')
    call_runner(WIDTH)
