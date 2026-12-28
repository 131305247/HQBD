# test_async_reset.py
import cocotb
from cocotb.utils import get_sim_time
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer

@cocotb.test()
async def test_async_reset(dut):
    """Testbench for async_reset module using cocotb."""

    # Initialize test counters
    test_pass = 0
    test_fail = 0
    total_tests = 0

    # Function to check conditions
    async def check_condition(test_name, condition):
        nonlocal test_pass, test_fail, total_tests
        total_tests += 1
        if condition:
            dut._log.info(f"[PASS] {test_name}")
            test_pass += 1
        else:
            dut._log.error(f"[FAIL] {test_name}")
            test_fail += 1

    # Start the clock at 100MHz (10ns period)
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())

    # Initialize signals
    dut.reset.value = 1
    # cnt_q and other outputs are not driven by the testbench

    dut._log.info("Starting async_reset cocotb Testbench...")

    # Wait for 6 posedges clk to hold reset high
    for i in range(6):
        await RisingEdge(dut.clk)
        dut._log.info(f"Holding reset high. Cycle: {i+1}, Time: {get_sim_time(unit='ns')}, cnt_q: {dut.cnt_q.value}")

    # Deassert reset on FallingEdge clk to ensure it's low before next posedge clk
    await FallingEdge(dut.clk)
    dut.reset.value = 0
    dut._log.info(f"Deasserting reset on falling edge at time {get_sim_time(unit='ns')} ns.")

    # Wait for a small delay to allow reset to propagate
    await Timer(5, unit='ns')  # Increased delay for better synchronization

    # Immediately check cnt_q ==0x11 after reset deassertion
    await check_condition(
        "Test 1: cnt_q initialized to 0x11 after reset deassertion",
        int(dut.cnt_q.value) == 0x11
    )

    # Log current state
    await RisingEdge(dut.clk)
    dut._log.info(f"After first posedge clk post-reset deassertion. Time: {get_sim_time(unit='ns')} ns, cnt_q: {int(dut.cnt_q.value)}")

    # Wait for next posedge clk to allow cnt_q to decrement
    await RisingEdge(dut.clk)
    dut._log.info(f"After second posedge clk post-reset deassertion. Time: {get_sim_time(unit='ns')} ns, cnt_q: {int(dut.cnt_q.value)}")

    # Now, check that cnt_q has decremented to 0x10
    await check_condition(
        "Test 2: cnt_q decremented to 0x10 after reset",
        int(dut.cnt_q.value) == 0x10
    )

    # Test Case 3: Check release_reset_o is inactive (cnt_q >=8)
    await check_condition(
        "Test 3: release_reset_o is inactive (cnt_q >= 8)",
        int(dut.release_reset_o.value) == 0
    )

    # Wait until cnt_q reaches 0x07
    while int(dut.cnt_q.value) > 0x7:
        await RisingEdge(dut.clk)
        dut._log.info(f"Counting down. Time: {get_sim_time(unit='ns')}, cnt_q: {int(dut.cnt_q.value)}")

    # Test Case 4: Check release_reset_o is active (cnt_q <8)
    await check_condition(
        "Test 4: release_reset_o is active (cnt_q < 8)",
        int(dut.release_reset_o.value) == 1
    )

    # Wait until cnt_q reaches 0
    while int(dut.cnt_q.value) > 0x0:
        await RisingEdge(dut.clk)
        dut._log.info(f"Counting down. Time: {get_sim_time(unit='ns')}, cnt_q: {int(dut.cnt_q.value)}")

    # Test Case 5: Check that cnt_q does not go below 0
    await check_condition(
        "Test 5: cnt_q is 0 and does not decrement further",
        int(dut.cnt_q.value) == 0x0
    )

    # Check outputs when cnt_q is 0
    await check_condition(
        "Test 6: gate_clk_o is inactive when cnt_q is 0",
        int(dut.gate_clk_o.value) == 0
    )
    await check_condition(
        "Test 6: release_reset_o is active when cnt_q is 0",
        int(dut.release_reset_o.value) == 1
    )

    # Test Case 7: Assert reset asynchronously
    dut.reset.value = 1
    dut._log.info(f"Asserting reset asynchronously at time {get_sim_time(unit='ns')} ns.")

    # Wait for 5 ns to allow reset to propagate
    await Timer(5, unit='ns')

    # Deassert reset on FallingEdge clk to ensure it's low before next posedge clk
    await FallingEdge(dut.clk)
    dut.reset.value = 0
    dut._log.info(f"Deasserting reset asynchronously on falling edge at time {get_sim_time(unit='ns')} ns.")

    # Wait for a small delay to allow reset to propagate
    await Timer(5, unit='ns')  # Increased delay for better synchronization

    # Immediately check cnt_q ==0x11 after reset deassertion
    await check_condition(
        "Test 7: cnt_q initialized to 0x11 after reset deassertion",
        int(dut.cnt_q.value) == 0x11
    )

    # Log current state
    await RisingEdge(dut.clk)
    dut._log.info(f"After first posedge clk post-reset deassertion. Time: {get_sim_time(unit='ns')} ns, cnt_q: {int(dut.cnt_q.value)}")

    # Wait for next posedge clk to allow cnt_q to decrement
    await RisingEdge(dut.clk)
    dut._log.info(f"After second posedge clk post-reset deassertion. Time: {get_sim_time(unit='ns')} ns, cnt_q: {int(dut.cnt_q.value)}")

    # Now, check that cnt_q has decremented to 0x10
    await check_condition(
        "Test 8: cnt_q decremented to 0x10 after reset",
        int(dut.cnt_q.value) == 0x10
    )

    # Test Case 9: Hold reset for exactly 6 cycles (to satisfy min_reset_duration)
    dut.reset.value = 1
    dut._log.info(f"Asserting reset for exactly 6 cycles at time {get_sim_time(unit='ns')} ns.")

    for i in range(6):
        await RisingEdge(dut.clk)
        dut._log.info(f"Holding reset high. Cycle: {i+1}, Time: {get_sim_time(unit='ns')} ns, cnt_q: {int(dut.cnt_q.value)}")

    # Deassert reset on FallingEdge clk to satisfy min_reset_duration
    await FallingEdge(dut.clk)
    dut.reset.value = 0
    dut._log.info(f"Deasserting reset after holding for 6 cycles on falling edge at posedge clk {get_sim_time(unit='ns')} ns.")

    # Wait for a small delay to allow reset to propagate
    await Timer(5, unit='ns')  # Increased delay for better synchronization

    # Immediately check cnt_q ==0x11 after reset deassertion
    await check_condition(
        "Test 9: cnt_q reset to 0x11 after 6-cycle reset",
        int(dut.cnt_q.value) == 0x11
    )

    # Wait for next posedge clk
    await RisingEdge(dut.clk)
    dut._log.info(f"After posedge clk post-6-cycle reset deassertion. Time: {get_sim_time(unit='ns')} ns, cnt_q: {int(dut.cnt_q.value)}")

    # ---------------------------
    # Final Results
    # ---------------------------
    dut._log.info("==================================")
    dut._log.info("Cocotb Testbench Completed")
    dut._log.info(f"Total Tests: {total_tests}")
    dut._log.info(f"Passed: {test_pass}")
    dut._log.info(f"Failed: {test_fail}")
    dut._log.info("==================================")

    # Use assert statements to reflect test results
    assert test_fail == 0, f"Some tests failed: {test_fail} failed out of {total_tests}"
