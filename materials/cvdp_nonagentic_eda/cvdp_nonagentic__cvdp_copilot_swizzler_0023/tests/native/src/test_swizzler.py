import os
import random
import cocotb
from cocotb.triggers import Timer

@cocotb.test()
async def test_swizzler_random(dut):
   
    N = int(os.getenv("N", "8"))
   
    cocotb.log.info(f"Starting swizzler random test with N={N}")
    for cycle in range(16):
        val = random.randint(0, (1 << N) - 1)
        dut.data_in.value = val
        await Timer(10, unit="ns")
        cocotb.log.info(f"Cycle: {cycle}, data_in={val:0{N}b}, data_out={int(dut.data_out.value):0{N}b}")

    cocotb.log.info("All random cycles completed.")
