import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import harness_library as hrs_lb


@cocotb.test()
async def test_cpl_fifo_blocks_rd_req(dut):
    """Check if tx_rd_req_tlp_ready is incorrectly blocked by cpl_fifo fullness."""

    # Start clock and reset
    cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())
    await hrs_lb.dut_init(dut)
    await hrs_lb.reset_dut(dut.rst)
    await RisingEdge(dut.clk)

    # Step 1: Flood completion FIFO with fake data (simulate full watermark)
    dut.tx_cpl_tlp_valid.value = 1
    dut.tx_cpl_tlp_sop.value = 1
    dut.tx_cpl_tlp_eop.value = 1
    dut.tx_cpl_tlp_strb.value = 0xFF  # 8-bit for 256-bit interface
    dut.tx_cpl_tlp_data.value = 0xDEADBEEFDEADBEEFDEADBEEFDEADBEEF

    for i in range(36):  # 2^5 = 32 slots + a few extra
        await RisingEdge(dut.clk)

    dut.tx_cpl_tlp_valid.value = 0
    await RisingEdge(dut.clk)

    # Step 2: Trigger a read request — FIFO is empty, so ready should be high
    dut.tx_rd_req_tlp_valid.value = 1
    dut.tx_rd_req_tlp_sop.value = 1
    dut.tx_rd_req_tlp_eop.value = 1
    dut.tx_rd_req_tlp_hdr.value = 0xCAFEBABECAFEBABECAFEBABECAFEBABE
    dut.tx_rd_req_tlp_seq.value = 0x11

    await RisingEdge(dut.clk)
    is_ready = int(dut.tx_rd_req_tlp_ready.value)
    cocotb.log.info(f"tx_rd_req_tlp_ready = {is_ready}")

    # Assertion: should be 1 unless bug is present
    assert is_ready == 1, (
        "FAIL: tx_rd_req_tlp_ready is low while read FIFO is empty — likely blocked by cpl_fifo (BUG)"
    )

    # Clean up
    dut.tx_rd_req_tlp_valid.value = 0
    await RisingEdge(dut.clk)
