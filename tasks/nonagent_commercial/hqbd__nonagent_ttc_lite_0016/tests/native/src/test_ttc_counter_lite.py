import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import harness_library as hrs_lb

# Constants for address map
ADDR_MATCH_VALUE = 0x1
ADDR_RELOAD_VALUE = 0x2
ADDR_CONTROL = 0x3
ADDR_STATUS = 0x4

@cocotb.test()
async def test_ttc_counter_lite(dut):
    
    # Generate a clock signal for the DUT (10 ns period, 100 MHz frequency)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Initialize the DUT signals using a helper library (reset all signals to defaults)
    await hrs_lb.dut_init(dut)

    # Reset the DUT to ensure a clean start
    dut.reset.value = 1
    await Timer(20, unit="ns")  # Wait for the reset pulse
    dut.reset.value = 0
    await RisingEdge(dut.clk)  # Wait for the next clock edge
    dut._log.info("[INFO] Reset completed and deasserted")

    # Helper function to write data to a register
    async def write_register(dut, addr, data):
       
        dut.axi_addr.value = addr  # Set the address
        dut.axi_wdata.value = data  # Set the write data
        dut.axi_write_en.value = 1  # Enable the write
        await RisingEdge(dut.clk)  # Wait for one clock cycle
        dut.axi_write_en.value = 0  # Disable the write
        await RisingEdge(dut.clk)  # Wait for the next clock edge

    # Helper function to read data from a register
    async def read_register(dut, addr):
       
        dut.axi_addr.value = addr  # Set the address
        dut.axi_read_en.value = 1  # Enable the read
        await RisingEdge(dut.clk)  # Wait for one clock cycle
        dut.axi_read_en.value = 0  # Disable the read
        await RisingEdge(dut.clk)  # Wait for the next clock edge
        return int(dut.axi_rdata.value)  # Return the read data as an integer

    # Test: Write match value to the register and verify it
    await write_register(dut, ADDR_MATCH_VALUE, 0x14)  # Set match_value = 20
    match_value = await read_register(dut, ADDR_MATCH_VALUE)
    assert match_value == 0x14, f"[ERROR] Match value mismatch: {match_value}"
    dut._log.info(f"[CHECK] Match value correctly set to {match_value}")

    # Test: Write reload value to the register and verify it
    await write_register(dut, ADDR_RELOAD_VALUE, 0x0A)  # Set reload_value = 10
    reload_value = await read_register(dut, ADDR_RELOAD_VALUE)
    assert reload_value == 0x0A, f"[ERROR] Reload value mismatch: {reload_value}"
    dut._log.info(f"[CHECK] Reload value correctly set to {reload_value}")

    # Test: Configure control register and verify the settings
    await write_register(dut, ADDR_CONTROL, 0x7)  # Enable=1, Interval_Mode=1, Interrupt_Enable=1
    control_value = await read_register(dut, ADDR_CONTROL)
    assert control_value == 0x7, f"[ERROR] Control register mismatch: {control_value}"
    dut._log.info(f"[CHECK] Control register configured: Enable={dut.enable.value}, Interval Mode={dut.interval_mode.value}, Interrupt Enable={dut.interrupt_enable.value}")
    dut._log.info("[CHECK] Control register correctly configured")

    # Wait and verify counter operation (observe counting within range)
    await Timer(200, unit="ns")  # Allow the counter to run for 200 ns
    count = int(dut.count.value)  # Read the current counter value
    reload_value = int(dut.reload_value.value)  # Reload value
    match_value = int(dut.match_value.value)  # Match value
    assert reload_value <= count <= match_value, f"[ERROR] Counter value {count} is out of range [{reload_value}, {match_value}]"
    dut._log.info(f"[CHECK] Counter is running within range: {count}, Reload Value: {reload_value}, Match Value: {match_value}")

    # Wait and verify interrupt generation when counter matches the match value
    await Timer(100, unit="ns")  # Wait for an interrupt to be generated
    interrupt_status = await read_register(dut, ADDR_STATUS)
    assert interrupt_status & 0x1, "[ERROR] Interrupt not asserted"
    dut._log.info(f"[CHECK] Interrupt asserted at match: {dut.interrupt.value}")
    dut._log.info("[CHECK] Interrupt correctly asserted at match")

    # Test: Clear the interrupt and verify it is deasserted
    await write_register(dut, ADDR_CONTROL, 0x8)  # Set interrupt_clear
    interrupt_status = await read_register(dut, ADDR_STATUS)
    assert not (interrupt_status & 0x1), "[ERROR] Interrupt not cleared"
    dut._log.info(f"[CHECK] Interrupt cleared successfully: {dut.interrupt.value}")
    dut._log.info("[CHECK] Interrupt cleared successfully")

    # Test: Write to an invalid address and verify fault flag
    await write_register(dut, 0xF, 0x1234)  # Write to invalid address
    fault_status = await read_register(dut, ADDR_STATUS)
    assert fault_status & 0x2, "[ERROR] Fault flag not asserted for invalid address"
    dut._log.info(f"[CHECK] Fault flag correctly asserted for invalid address: {dut.fault_flag.value}")

    # Test: Verify the debug flag for correctness
    debug_flag = int(dut.debug_flag.value)
    expected_debug = ((int(dut.enable.value) << 15) |
                    (int(dut.interval_mode.value) << 14) |
                    (int(dut.interrupt_enable.value) << 13) |
                    (int(dut.interrupt_clear.value) << 12) |
                    (int(dut.match_flag.value) << 11) |
                    (int(dut.count.value) & 0x7FF))
    assert debug_flag == expected_debug, f"[ERROR] Debug flag mismatch: {debug_flag} != {expected_debug}"
    dut._log.info(f"[CHECK] Debug Flag: debug_flag = {int(dut.debug_flag.value)}, expected_debug = {expected_debug}")
    dut._log.info("[CHECK] Debug flag is functioning correctly")

    # Final message indicating simulation success
    dut._log.info("[INFO] Simulation finished successfully.")
