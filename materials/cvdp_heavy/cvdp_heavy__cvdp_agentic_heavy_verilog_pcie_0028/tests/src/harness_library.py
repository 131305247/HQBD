import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
import random

async def dut_init(dut):
    # iterate all the input signals and initialize with 0
    for signal in dut:
        try:
            signal.value = 0
        except Exception:
            pass

# Reset the DUT (design under test)
async def reset_dut(reset_n, duration_ns=10):
    reset_n.value = 1
    await Timer(duration_ns, unit="ns")
    reset_n.value = 0
    await Timer(duration_ns, unit='ns')
    reset_n._log.debug("Reset complete")   

async def axi_lite_write(dut, addr, data):
    """Perform a single AXI-Lite write transaction."""
    dut.s_axil_ctrl_awaddr.value = addr
    dut.s_axil_ctrl_wdata.value = data
    dut.s_axil_ctrl_awvalid.value = 1
    dut.s_axil_ctrl_wvalid.value = 1
    dut.s_axil_ctrl_bready.value = 1
    ack = 0

    while ack == 0:    
        await RisingEdge(dut.clk)
        ack = 1 if (dut.s_axil_ctrl_awready.value and dut.s_axil_ctrl_wready.value) else 0
    await RisingEdge(dut.clk)

    dut.s_axil_ctrl_awvalid.value = 0
    dut.s_axil_ctrl_wvalid.value = 0
    await RisingEdge(dut.clk)