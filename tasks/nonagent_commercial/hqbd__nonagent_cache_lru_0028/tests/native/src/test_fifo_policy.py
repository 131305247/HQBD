
import cocotb
from cocotb.clock import Clock
import harness_library as hrs_lb
import random


async def test_fifo_behavior(dut):
    """Test the replacement order."""
    cocotb.log.info("Starting test_fifo_behavior...")

    await hrs_lb.dut_init(dut)
    await hrs_lb.reset(dut)

    nindexes = int(dut.NINDEXES.value)
    nways = int(dut.NWAYS.value)

    index = random.randint(0, nindexes-1)
    target_way = random.randint(0, nways-1)

    dut.index.value = index
    dut.way_select.value = target_way

    for n in range((nways * 2) + 1):
        cocotb.log.debug(f"Target index: {index}, Target way: {target_way}")
        if n > nways - 2:
            await hrs_lb.access_hit(dut, index, target_way)
        else:
            await hrs_lb.access_miss(dut, index, target_way)

    cocotb.log.debug(f"Target index: {index}, Target way: {target_way}")
    await hrs_lb.access_miss(dut, index, target_way)
    await hrs_lb.access_miss(dut, index, target_way)

    cocotb.log.info("test_fifo_behavior passed.")


@cocotb.test()
async def test_policy_working(dut):
    """Main test function to call all tests."""
    cocotb.log.setLevel("DEBUG")
    cocotb.log.info("Starting test_policy_working...")

    clock_period = 10  # ns
    await cocotb.start(Clock(dut.clock, clock_period, unit="ns", period_high=(clock_period+1)//2 if clock_period%2 else clock_period//2).start())

    nways = int(dut.NWAYS.value)
    nindexes = int(dut.NINDEXES.value)
    cocotb.log.info(f"NWAYS: {nways}  NINDEXES: {nindexes}")

    await test_fifo_behavior(dut)

    cocotb.log.info("All tests passed.")
