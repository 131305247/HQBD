import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import harness_library as hrs_lb  

# Task to apply reset
async def apply_reset(dut):
    """Apply reset to the DUT."""
    dut.reset.value = 1  # Set reset signal high
    dut.enable.value = 0  
    dut.clear.value = 0  
    dut.req.value = 0  # Clear all request signals
    await Timer(10, unit="ns")  # Wait for 10 ns
    dut.reset.value = 0  # De-assert reset
    dut.enable.value = 1  
    await RisingEdge(dut.clk)  # Wait for a clock edge

# Task to drive request and check outputs
async def drive_request(dut, request, expected_grant, expected_active_grant):
    """Drive the request and check grant outputs."""
    dut.req.value = request  # Apply the request signal
    await RisingEdge(dut.clk)  # Wait for a clock edge
    await Timer(10, unit="ns")  # Wait for grant to stabilize

    # Verify the grant matches the expected value
    assert dut.grant.value == expected_grant, (
        f"Grant mismatch: Req={bin(request)} | Expected Grant={bin(expected_grant)}, Observed Grant={bin(dut.grant.value)}"
    )

    # Verify the active grant index matches the expected value
    assert dut.active_grant.value == expected_active_grant, (
        f"Active Grant mismatch: Req={bin(request)} | Expected Active Grant={bin(expected_active_grant)}, Observed Active Grant={bin(dut.active_grant.value)}"
    )

@cocotb.test()
async def test_fixed_priority_arbiter(dut):
    """Cocotb testbench for fixed_priority_arbiter."""

    # Generate the clock with a 10 ns period
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Initialize the DUT signals using a predefined library function
    await hrs_lb.dut_init(dut)

    # Apply reset
    dut._log.info("Applying reset")
    await apply_reset(dut)

    # Test Case 1: Single request
    dut._log.info("Starting Test Case 1: Single request")
    # Apply a single request and verify the grant and active grant index
    await drive_request(dut, 0b00000001, 0b00000001, 0b000)
    dut._log.info(f"Test Case 1 Single request: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    # Test Case 2: Multiple requests (priority handling)
    dut._log.info("Starting Test Case 2: Multiple requests")
    # Apply multiple requests and verify the highest-priority request is granted
    await drive_request(dut, 0b00001101, 0b00000001, 0b000)  # Priority: Req[0]
    dut._log.info(f"Test Case 2 Multiple request: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    # Test Case 3: Clear grant manually
    dut._log.info("Starting Test Case 3: Clear grant manually")
    # Apply a request, then manually clear the grant
    dut.req.value = 0b00000100  # Active request
    dut.clear.value = 1  # Set clear signal high
    await Timer(10, unit="ns") 
    dut.clear.value = 0 
    await RisingEdge(dut.clk)  
    # Verify the grant is cleared
    assert dut.grant.value == 0, f"Clear failed. Grant={bin(dut.grant.value)} (Expected 0)"
    dut._log.info(f"Test Case 3 Clear grant manually: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    # Test Case 4: Disable arbiter
    dut._log.info("Starting Test Case 4: Disable arbiter")
    # Disable the arbiter and verify no grant is provided
    dut.enable.value = 0  # Disable the arbiter
    dut.req.value = 0b00000100  # Active request
    await Timer(15, unit="ns")
    # Verify the grant is not provided when disabled
    assert dut.grant.value == 0, f"Arbiter not disabled. Grant={dut.grant.value}"
    dut._log.info(f"Test Case 4 Disable arbiter: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")
    dut.enable.value = 1  # Re-enable the arbiter

    # Test Case 5: No requests active
    dut._log.info("Starting Test Case 5: No requests active")
    # Apply no request and verify no grant is provided
    await drive_request(dut, 0b00000000, 0b00000000, 0b000)
    dut._log.info(f"Test Case 5 No requests active: dut.req.value = {dut.req.value}, dut.grant.value = {dut.grant.value}")

    # Finish simulation
    dut._log.info("All test cases completed.")
