import os
import random
import pytest
import coverage

# Environment configuration
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = bool(os.getenv("WAVE"))

def call_runner(NWAYS: int = 4, NINDEXES: int = 32):
    parameters = {
        "NWAYS": NWAYS,
        "NINDEXES": NINDEXES
    }

    encoder_in = random.randint(0, 255)
    plusargs = [f'+encoder_in={encoder_in}']
    try:
        args = []
        if sim == "xcelium":
            args = ("-coverage all", " -covoverwrite", "-sv", "-covtest test", "-svseed random")

        coverage.runner(
            wave=wave,
            toplevel=toplevel,
            plusargs=plusargs,
            module=module,
            src=verilog_sources,
            sim=sim,
            args=args,
            parameter=parameters
        )
        coverage.coverage_report("assertion")
        coverage.covt_report_check()
    except SystemExit:
        raise SystemError("simulation failed due to assertion failed in your test")

@pytest.mark.parametrize("test", range(1))
def test_data(test):
    # Run the simulation
    call_runner()

    # # Run the simulation with different parameters
    call_runner(8, 32)
    call_runner(16, 32)
    call_runner(32, 32)
