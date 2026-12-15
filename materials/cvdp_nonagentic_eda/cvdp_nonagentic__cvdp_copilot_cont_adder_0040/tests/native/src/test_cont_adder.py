import cocotb
from cocotb.utils import get_sim_time
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import random

async def reset_dut(dut, cycles=2):
    dut.reset.value = 1
    dut.data_in.value = 0
    dut.data_valid.value = 0
    for _ in range(cycles):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)

async def apply_input(dut, data_val, valid_val=1, wait_cycles=1):
    dut.data_in.value = data_val
    dut.data_valid.value = valid_val
    for _ in range(wait_cycles):
        await RisingEdge(dut.clk)
    dut.data_valid.value = 0
    cocotb.log.info(
        f"[{get_sim_time('ns')} ns] data_in={data_val}, data_valid={valid_val}, "
        f"sum_out={int(dut.sum_out.value)}, sum_ready={int(dut.sum_ready.value)}, sum_accum={int(dut.sum_accum.value)}"
    )

@cocotb.test()
async def direct_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)
    cocotb.log.info("Starting DIRECT test")
    await apply_input(dut, 50)
    await apply_input(dut, 10)
    await apply_input(dut, 40)
    await apply_input(dut, 5)
    # Wait a bit to see final results
    for _ in range(2):
        await RisingEdge(dut.clk)

@cocotb.test()
async def boundary_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)
    cocotb.log.info("Starting BOUNDARY test")
    await apply_input(dut, 99)
    await apply_input(dut, 1)
    await apply_input(dut, 100)
    await apply_input(dut, 0)
    for _ in range(2):
        await RisingEdge(dut.clk)

@cocotb.test()
async def random_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)
    cocotb.log.info("Starting RANDOM test")
    for i in range(10):
        val = random.randint(0, 255)
        # Toggle data_valid every iteration or randomly
        valid = 1 if (i % 2 == 0) else 0
        await apply_input(dut, val, valid)
    for _ in range(2):
        await RisingEdge(dut.clk)
