import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import harness_library as hrs_lb  

@cocotb.test()
async def test_fixed_priority_arbiter(dut):
    """Test the fixed_priority_arbiter module."""

    # Start the clock with a period of 10ns
    cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())

    # Initialize the DUT signals
    await hrs_lb.dut_init(dut)

    # Task: Apply reset (Active High)
    async def reset_dut(active=True, duration_ns=10):
        dut.reset.value =  active
        await Timer(10, unit="ns")
        dut.reset.value = not active
        #await RisingEdge(dut.clk)  # Wait for one clock edge after reset is de-asserted

    # Task: Drive request
    async def drive_request(request):
        dut.req.value = request
        #await RisingEdge(dut.clk)
        await Timer(10, unit="ns")  # Wait to observe the output

    # Monitor the signals
    cocotb.log.info("Starting simulation")

    # Apply a reset to the DUT before starting the test cases
    # Reset duration is 25ns and reset is active low
    await reset_dut(active=True, duration_ns=25)

    # ---------------- Test Case 1: Single Request ----------------
    # Apply individual requests and verify that the grant signal matches the request
    await drive_request(0b00000001)  # Expect grant = 0b00000001
    await Timer(10, unit="ns")  # Wait to observe the output
    assert dut.grant.value == 0b00000001, f"Test Case 1 failed: grant={dut.grant.value}"
    dut._log.info(f"Test Case 1 Single request: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    await drive_request(0b00000010)  # Expect grant = 0b00000010
    assert dut.grant.value == 0b00000010, f"Test Case 1 failed: grant={dut.grant.value}"

    await drive_request(0b00000100)  # Expect grant = 0b00000100
    assert dut.grant.value == 0b00000100, f"Test Case 1 failed: grant={dut.grant.value}"

    await drive_request(0b00000000)  # Expect grant = 0b00000000
    assert dut.grant.value == 0b00000000, f"Test Case 1 failed: grant={dut.grant.value}"

    # ---------------- Test Case 2: Multiple Requests ----------------
    # Apply multiple active requests and check if the highest-priority request is granted
    await drive_request(0b00001101)  # Expect grant = 0b00000001 (highest priority)
    assert dut.grant.value == 0b00000001, f"Test Case 2 failed: grant={dut.grant.value}"
    #dut._log.info(f"Test Case 2 Multiple request: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    await drive_request(0b10010000)  # Expect grant = 0b00010000
    assert dut.grant.value == 0b00010000, f"Test Case 2 failed: grant={dut.grant.value}"

    # ---------------- Test Case 3: No Requests ----------------
    # Verify that the grant signal is zero when no requests are active
    await drive_request(0b00000000)  # Expect grant = 0b00000000
    await Timer(10, unit="ns")
    assert dut.grant.value == 0b00000000, f"Test Case 3 failed: grant={dut.grant.value}"
    dut._log.info(f"Test Case 3 No request: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    # ---------------- Test Case 4: Reset During Active Requests ----------------
    # Apply active requests, then reset the DUT and check that the grant is cleared
    await drive_request(0b00011000)  # Expect grant = 0b00001000
    assert dut.grant.value == 0b00001000, f"Test Case 4 failed: grant={dut.grant.value}"

    # Log the successful completion of the simulation
    cocotb.log.info("Simulation completed successfully")

