import os
import harness_library as hrs_lb
import random
import pytest

# Fetch environment variables for Verilog source setup
verilog_sources = os.getenv("VERILOG_SOURCES").split()
toplevel_lang   = os.getenv("TOPLEVEL_LANG")
sim             = os.getenv("SIM", "icarus")
toplevel        = os.getenv("TOPLEVEL")
module          = os.getenv("MODULE")
wave            = os.getenv("WAVE")

@pytest.mark.parametrize("WIDTH", [random.randint(4, 32)])
@pytest.mark.parametrize("N", [random.randint(4, 32)])
def test_runner(WIDTH,N):
    plusargs = [f'+start_val={0}', f'+step_size={0}', f'+enable={0}', f'+reverse={0}']
    if N > 2**WIDTH-1:
        N = 2**WIDTH-1
    parameters = { "WIDTH": WIDTH, "N": N }
    try:
        args = []
        if sim == "xcelium":
            args=("-coverage all"," -covoverwrite", "-sv", "-covtest test", "-svseed random")
        hrs_lb.runner(wave = wave, toplevel = toplevel, plusargs=plusargs, parameters=parameters, module = module, src=verilog_sources, sim=sim, args=args)
        hrs_lb.coverage_report("assertion", rtype="text")
        hrs_lb.covt_report_check()
    except SystemExit:
        # hrs_lb.save_vcd(wave, toplevel, new_name=f"prioroty_encoder_{tst_seq}_test")
        raise SystemError("simulation failed due to assertion failed in your test")

# if __name__ == "__main__":
#     test_simulate()