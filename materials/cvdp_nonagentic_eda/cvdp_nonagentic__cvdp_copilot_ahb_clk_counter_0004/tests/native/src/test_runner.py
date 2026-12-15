import os
import harness_library as hrs_lb
import random
import pytest

# Environment configuration
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = bool(os.getenv("WAVE"))


def call_runner(data_width: int = 32, addr_width: int = 32):
    parameters = {
        "ADDR_WIDTH": addr_width,
        "DATA_WIDTH": data_width
    }
    encoder_in = random.randint(0, 255)
    plusargs = [f'+encoder_in={encoder_in}']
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


# random test
@pytest.mark.parametrize("test", range(1))
def test_run(test):
    call_runner()

    # Test with different parameter values
    call_runner(8, 8)
    call_runner(8, 16)
    call_runner(8, 32)
    call_runner(16, 32)
