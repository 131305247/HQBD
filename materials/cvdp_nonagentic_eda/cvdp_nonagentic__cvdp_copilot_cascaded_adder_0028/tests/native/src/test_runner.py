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


def call_runner(IN_DATA_NS, IN_DATA_WIDTH, REG):
    parameters = {
        "IN_DATA_NS": IN_DATA_NS,
        "IN_DATA_WIDTH": IN_DATA_WIDTH,
        "REG": REG,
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
        raise SystemError("simulation failed due to assertion failed in your test")

@pytest.mark.parametrize("random_test", range(3))
def test_tree_adder(random_test):
    IN_DATA_NS = (random.randint(1, 32))
    IN_DATA_WIDTH = (random.randint(1, 64))
    REG_random = random.getrandbits(IN_DATA_NS)
    print(f'Running with: IN_DATA_NS = {IN_DATA_NS}, IN_DATA_WIDTH = {IN_DATA_WIDTH}, REG (random) = {REG_random}')
    call_runner(IN_DATA_NS, IN_DATA_WIDTH, REG_random)
