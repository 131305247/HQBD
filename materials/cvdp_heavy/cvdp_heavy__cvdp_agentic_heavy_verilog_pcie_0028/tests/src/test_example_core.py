import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import harness_library as hrs_lb
import random

@cocotb.test()
async def test_example_core_0(dut):
    """Check changes on Example Core."""

    # Start clock and reset
    cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())
    await hrs_lb.dut_init(dut)
    await hrs_lb.reset_dut(dut.rst)
    await RisingEdge(dut.clk)

    # Check interface signals and parameters
    assert hasattr(dut, 'DMA_IMM_ENABLE'), "Missing DMA_IMM_ENABLE Parameter"
    assert hasattr(dut, 'DMA_IMM_WIDTH'), "Missing DMA_IMM_WIDTH Parameter"
    assert hasattr(dut, 'RAM_ADDR_IMM_WIDTH'), "Missing RAM_ADDR_IMM_WIDTH Local Parameter"
    assert hasattr(dut, 'm_axis_dma_write_desc_imm'), "Missing m_axis_dma_write_desc_imm output"
    assert hasattr(dut, 'm_axis_dma_write_desc_imm_en'), "Missing m_axis_dma_write_desc_imm_en output"

    # Get parameter values
    dma_imm_enable = int(dut.DMA_IMM_ENABLE.value)
    dma_imm_width = int(dut.DMA_IMM_WIDTH.value)

    # Define RAM_ADDR_WIDTH manually (assumed from the design)
    RAM_ADDR_WIDTH = 16 

    # Derive actual width of comparison
    if dma_imm_enable and dma_imm_width > RAM_ADDR_WIDTH:
        compare_width = dma_imm_width
    else:
        compare_width = RAM_ADDR_WIDTH

    # Compute bitmask
    compare_mask = (1 << compare_width) - 1

    # Check output widths
    imm_width = len(dut.m_axis_dma_write_desc_imm.value)
    imm_en_width = len(dut.m_axis_dma_write_desc_imm_en.value)

    assert imm_width == dma_imm_width, "m_axis_dma_write_desc_imm width does not match DMA_IMM_WIDTH"
    assert imm_en_width == 1, "m_axis_dma_write_desc_imm_en width does not match 1"

    # Define simulation parameters
    runs = 10
    debug = False

    for i in range(runs):
        if i < runs / 2:
            addr = 0x0208
            wdata = random.getrandbits(32)
        else:
            addr = 0x0214
            wdata = random.randint(0, 1) << 16  # Only sets imm_en

        await hrs_lb.axi_lite_write(dut, addr, wdata)

        # Wait for change to propagate
        for _ in range(2):
            await RisingEdge(dut.clk)

        imm_value = int(dut.m_axis_dma_write_desc_imm.value)
        imm_en_value = int(dut.m_axis_dma_write_desc_imm_en.value)

        if debug:
            cocotb.log.info(f"addr: 0x{addr:04x} wdata: {wdata:#010x}")
            cocotb.log.info(f"m_axis_dma_write_desc_imm: {imm_value}")
            cocotb.log.info(f"m_axis_dma_write_desc_imm_en: {imm_en_value}\n")

        if addr == 0x0208:
            assert imm_value == (wdata & compare_mask), \
                f"Mismatch: expected {(wdata & compare_mask)} but got {imm_value}"
        if addr == 0x0214:
            assert imm_en_value == ((wdata >> 16) & 0x1), \
                f"imm_en value mismatch: expected {(wdata >> 16) & 0x1} but got {imm_en_value}"
