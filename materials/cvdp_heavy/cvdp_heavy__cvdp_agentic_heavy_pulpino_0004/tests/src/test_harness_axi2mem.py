import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import logging

def check_condition(condition, fail_msg, pass_msg, test_failures):
    if not condition:
        cocotb.log.error(fail_msg)
        test_failures.append(fail_msg)
    else:
        cocotb.log.info(pass_msg)

@cocotb.test()
async def test_axi_write_single_transaction(dut):
    """Test a simple AXI write transaction"""

    # Setup logging
    logger = dut._log
    logger.setLevel(logging.INFO)

    # Start clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())

    # Apply reset
    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)

    # Initialize all inputs
    dut.mem_gnt_i.value = 1
    dut.ar_valid.value = 0
    dut.aw_valid.value = 0
    dut.w_valid.value  = 0
    dut.b_ready.value  = 1
    dut.w_last.value   = 1
    dut.mem_rdata_i.value = 0x12345678

    # Simulate a write transaction
    dut.aw_valid.value = 1
    dut.aw_addr.value = 0x00000010
    dut.aw_id.value = 0x1

    await RisingEdge(dut.clk)

    # Simulate slave accepting the address
    dut.aw_valid.value = 0
    dut.w_valid.value = 1
    dut.w_data.value = 0xAABBCCDDEEFF0011
    dut.w_strb.value = 0xFF

    await RisingEdge(dut.clk)

    dut.w_valid.value = 0
    await RisingEdge(dut.clk)

    test_failures = []

    # Check if memory request is asserted
    check_condition(
        int(dut.mem_req_o.value) == 1,
        "FAIL: mem_req_o was not asserted during write",
        "PASS: mem_req_o was correctly asserted",
        test_failures
    )

    # Check if write enable is asserted
    check_condition(
        int(dut.mem_we_o.value) == 1,
        "FAIL: mem_we_o was not asserted",
        "PASS: mem_we_o was correctly asserted",
        test_failures
    )

    # Wait a few cycles to collect outputs
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # Check the written data
    check_condition(
        int(dut.mem_wdata_o.value) == 0xEEFF0011,
        f"FAIL: mem_wdata_o mismatch: {dut.mem_wdata_o.value}",
        f"PASS: mem_wdata_o correct: {dut.mem_wdata_o.value}",
        test_failures
    )

    # Check byte enable
    check_condition(
        int(dut.mem_be_o.value) == 0xF,
        f"FAIL: mem_be_o mismatch. Expected: 0xF, Got: 0x{int(dut.mem_be_o.value):X}",
        f"PASS: mem_be_o correct: 0x{int(dut.mem_be_o.value):X}",
        test_failures
    )

    # Final report
    if test_failures:
        logger.error("Write transaction test failed:\n" + "\n".join(test_failures))
        assert False, "Some checks failed. See log for details."
    else:
        logger.info("AXI write test completed successfully.")

@cocotb.test()
async def test_axi_write_several_transactions(dut):
    """Test a simple AXI writing several transactions"""
    
    # Setup logging
    logger = dut._log
    logger.setLevel(logging.INFO)

    # Start clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())

    wstrb_cases = [
        (0xF0, 0xF0),  # Upper 4 bytes
        (0x0F, 0x0F),  # Lower 4 bytes
        (0x3C, 0x3C),  # Middle 4 bits
        (0x01, 0x01),  # Only LSB
        (0x80, 0x80),  # Only MSB
    ]

    for strb_in, expected_be in wstrb_cases:
        # Reset and prepare for next write
        dut.rst_n.value = 0
        await RisingEdge(dut.clk)
        dut.rst_n.value = 1
        await RisingEdge(dut.clk)

        # Start write transaction
        dut.mem_gnt_i.value = 1
        dut.aw_valid.value = 1
        dut.aw_addr.value = 0x00000000
        dut.aw_id.value = 0x0
        await RisingEdge(dut.clk)
        dut.aw_valid.value = 0

        # Write data and strobe
        dut.w_valid.value = 1
        dut.w_data.value = 0xDEADBEEFCAFEBABE
        dut.w_strb.value = strb_in
        dut.w_last.value = 1
        await RisingEdge(dut.clk)
        dut.w_valid.value = 0
        await RisingEdge(dut.clk)

        # Allow time for mem_req_o/mem_be_o to settle
        await RisingEdge(dut.clk)

        # Determine which half of the write we are in
        addr_offset = int(dut.mem_addr_o.value) & 0x4

        if addr_offset == 0x0:
            expected_be = strb_in & 0x0F  # Lower 4 bits
        else:
            expected_be = (strb_in >> 4) & 0x0F  # Upper 4 bits

        check_condition(
            int(dut.mem_be_o.value) == expected_be,
            f"FAIL: For w_strb=0x{strb_in:X}, mem_be_o was 0x{int(dut.mem_be_o.value):X}, expected 0x{expected_be:X}",
            f"PASS: mem_be_o matched expected 0x{expected_be:X} for w_strb=0x{strb_in:X}",
            test_failures=[]
        )

        # Optional: wait a few more cycles before the next case
        for _ in range(2):
            await RisingEdge(dut.clk)