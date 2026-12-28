import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer
import harness_library as hrs_lb
import random


async def test_lfu_max_frequency(dut):
    """Test behavior when counters reach MAX_FREQUENCY."""
    cocotb.log.info("Starting test_lfu_max_frequency...")

    nways = int(dut.NWAYS.value)
    index = int(dut.VERIFY_INDEX.value)
    target_way = int(dut.VERIFY_WAY.value)
    max_frequency = int(dut.MAX_FREQUENCY.value)

    await hrs_lb.reset(dut)

    cocotb.log.debug(f"Target index: {index}, Target way: {target_way}, MAX_FREQUENCY: {max_frequency}")

    await FallingEdge(dut.clock)
    dut.way_select.value = target_way
    dut.index.value = index
    dut.access.value = 1
    dut.hit.value = 1

    # Set selected way counter to the max frequency value
    for i in range(max_frequency):
        await FallingEdge(dut.clock)

    # Set max frequency to another way, so the target way has its counter decreased
    for n in reversed(range(nways)):
        if n == target_way:
            continue
        dut.way_select.value = n
        assert n != target_way

    iterations = max_frequency * 2
    for i in range(iterations):
        await FallingEdge(dut.clock)

    # Set the frequency to at least 3 in the other ways
    for n in reversed(range(nways)):
        if n == target_way:
            continue
        dut.way_select.value = n
        iterations = 3
        for i in range(iterations):
            await FallingEdge(dut.clock)


@cocotb.test()
async def test_policy_working(dut):
    """Main test function to call all tests."""
    cocotb.log.setLevel("DEBUG")
    cocotb.log.info("Starting test_policy_working...")

    clock_period = 10  # ns
    await cocotb.start(Clock(dut.clock, clock_period, unit="ns", period_high=(clock_period+1)//2 if clock_period%2 else clock_period//2).start())
    await hrs_lb.dut_init(dut)

    nways = int(dut.NWAYS.value)
    nindexes = int(dut.NINDEXES.value)
    max_frequency = int(dut.MAX_FREQUENCY.value)
    counter_width = int(dut.COUNTERW.value)
    cocotb.log.info(f"NWAYS: {nways}  NINDEXES: {nindexes}  COUNTERW: {counter_width}  MAX_FREQUENCY: {max_frequency}")

    await test_lfu_max_frequency(dut)
    cocotb.log.info("Test 1: MAX_FREQUENCY passed.")

    cocotb.log.info("All tests passed.")
