import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, NullTrigger
import random
import math

# AHB response definitions matching DUT parameters
H_OKAY  = 0
H_ERROR = 1

# Calculate the address-shift amount based on AHB_DATA_WIDTH (assumes power-of-2)
ADDR_SHIFT = int(math.log2(64//8))  # For 64-bit data: 64/8 = 8, shift by 3

async def drive_rdata(dut):
    """ Continuously drive rdata with a known 64-bit value. """
    while True:
        dut.rdata.value = 0x0123456789ABCDEF
        await Timer(1, unit="ns")

@cocotb.test()
async def test_srom_read(dut):
    """
    Test reading from the SROM.
    This test verifies:
      - The read response is OKAY and hreadyout is asserted.
      - hrdata_o follows rdata.
      - The chip select (cs) is asserted when a valid read transfer is initiated.
      - The ROM address (addr) is computed correctly from haddr_i.
    """
    cocotb.start_soon(Clock(dut.hclk, 10, unit="ns").start())
    cocotb.start_soon(drive_rdata(dut))

    # Apply reset (active low)
    dut.hreset_n.value = 0
    for _ in range(2):
        await RisingEdge(dut.hclk)
    dut.hreset_n.value = 1
    await RisingEdge(dut.hclk)

    # Drive default bus values
    dut.hsel_i.value   = 0
    dut.hwrite_i.value = 0  # Read transaction
    dut.hready_i.value = 1
    dut.htrans_i.value = 0
    dut.haddr_i.value  = 0
    dut.hwdata_i.value = 0
    dut.hsize_i.value  = 0

    num_reads = 5
    for addr in range(num_reads):
        # Initiate a read transfer
        dut.hsel_i.value   = 1
        dut.hwrite_i.value = 0
        dut.htrans_i.value = 2  # NONSEQ transfer (2'b10)
        dut.haddr_i.value  = addr
        dut._log.info(f"Initiating READ from address 0x{addr:08X}")

        await RisingEdge(dut.hclk)
        await Timer(1, unit="ns")  # Allow combinational logic to settle

        # Capture DUT outputs
        hresp     = int(dut.hresp_o.value)
        hreadyout = int(dut.hreadyout_o.value)
        read_data = int(dut.hrdata_o.value)
        cs_val    = int(dut.cs.value)
        calc_addr = int(dut.addr.value)
        expected_addr = addr >> ADDR_SHIFT

        dut._log.info(f"Address 0x{addr:08X}: hresp_o={hresp}, hreadyout_o={hreadyout}, hrdata_o=0x{read_data:016X}")
        dut._log.info(f"Chip Select (cs) = {cs_val}, Computed addr = 0x{calc_addr:08X} (expected: 0x{expected_addr:08X})")
        assert hresp == H_OKAY, f"Expected H_OKAY (0), got {hresp}"
        assert hreadyout == 1, f"Expected hreadyout_o=1, got {hreadyout}"
        assert read_data == 0x0123456789ABCDEF, "hrdata_o does not match rdata"
        assert cs_val == 1, f"Expected cs to be asserted (1), got {cs_val}"
        assert calc_addr == expected_addr, f"Expected addr = (haddr_i >> {ADDR_SHIFT}) = {expected_addr}, got {calc_addr}"

    # End the read transaction
    dut.hsel_i.value = 0
    dut._log.info("Read test completed successfully.")

@cocotb.test()
async def test_srom_write(dut):
    """
    Test writing to the SROM.
    Since the SROM is read-only, a write transaction should produce a two-cycle error:
      - First error cycle: hresp_o = H_ERROR and hreadyout_o = 0.
      - Second error cycle: hresp_o = H_ERROR and hreadyout_o = 1.
    """
    cocotb.start_soon(Clock(dut.hclk, 10, unit="ns").start())
    cocotb.start_soon(drive_rdata(dut))

    # Apply reset (active low)
    dut.hreset_n.value = 0
    for _ in range(2):
        await RisingEdge(dut.hclk)
    dut.hreset_n.value = 1
    await RisingEdge(dut.hclk)

    # Set default bus values
    dut.hready_i.value = 1
    dut.haddr_i.value  = 0
    dut.hwdata_i.value = 0
    dut.hsize_i.value  = 0

    # Pulse a write transaction for one clock cycle
    dut.hsel_i.value   = 1
    dut.hwrite_i.value = 1  # Write transaction
    dut.htrans_i.value = 2  # NONSEQ transfer (2'b10)
    dut.haddr_i.value  = 0
    dut.hwdata_i.value = 0xDEADBEEFDEADBEEF
    dut._log.info("Initiating WRITE transaction to read-only memory for one clock cycle...")

    await RisingEdge(dut.hclk)  # Transaction active in this cycle

    # Deassert transaction signals immediately after one cycle
    dut.hsel_i.value   = 0
    dut.hwrite_i.value = 0
    dut.htrans_i.value = 0

    # Wait for the first error cycle: wait for the next rising edge and a delta cycle for combinational updates
    await RisingEdge(dut.hclk)
    await NullTrigger()  # Zero-time delta (was Timer(0) in cocotb 1.x)
    hresp_cycle1     = int(dut.hresp_o.value)
    hreadyout_cycle1 = int(dut.hreadyout_o.value)
    dut._log.info(f"First error cycle => hresp_o={hresp_cycle1}, hreadyout_o={hreadyout_cycle1}")
    assert hresp_cycle1 == H_ERROR, f"Expected H_ERROR (1) in first error cycle, got {hresp_cycle1}"
    assert hreadyout_cycle1 == 0, f"Expected hreadyout_o=0 in first error cycle, got {hreadyout_cycle1}"

    # Wait for the second error cycle (next rising edge)
    await RisingEdge(dut.hclk)
    await NullTrigger()
    hresp_cycle2     = int(dut.hresp_o.value)
    hreadyout_cycle2 = int(dut.hreadyout_o.value)
    dut._log.info(f"Second error cycle => hresp_o={hresp_cycle2}, hreadyout_o={hreadyout_cycle2}")
    assert hresp_cycle2 == H_ERROR, f"Expected H_ERROR (1) in second error cycle, got {hresp_cycle2}"
    assert hreadyout_cycle2 == 1, f"Expected hreadyout_o=1 in second error cycle, got {hreadyout_cycle2}"

    await RisingEdge(dut.hclk)  # Let SVA complete evaluation
    dut._log.info("Write-to-ROM error response test completed successfully.")


