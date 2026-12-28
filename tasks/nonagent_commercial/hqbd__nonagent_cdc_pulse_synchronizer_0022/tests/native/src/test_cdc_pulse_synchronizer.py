import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import random

# Initialize DUT
async def init_dut(dut):
    dut.rst_in.value = 1
    dut.src_pulse.value = 0
    await RisingEdge(dut.src_clock)
    await RisingEdge(dut.src_clock)
    await RisingEdge(dut.src_clock)
    await RisingEdge(dut.src_clock)

# Test Case Run: src_pulse toggles and observe des_pulse
async def run_test(dut):
    await RisingEdge(dut.src_clock)
    dut.rst_in.value = 0

    # Toggle src_pulse once
    for _ in range(1):
        await RisingEdge(dut.src_clock)
        dut.src_pulse.value = 1
        await RisingEdge(dut.src_clock)
        dut.src_pulse.value = 0

    # Monitor des_pulse
    des_pulse_received = False
    des_clock_cycles = 0
    while not des_pulse_received and des_clock_cycles < 5:
        await RisingEdge(dut.des_clock)
        des_clock_cycles += 1
        dut._log.info(f"des_pulse = {dut.des_pulse.value}")
        if dut.des_pulse.value == 1:
            des_pulse_received = True

    assert des_pulse_received, "des_pulse was not received within 4 des_clock cycles"

# Test Case 1: src_clock and des_clock same speed, same phase
@cocotb.test()
async def test_src_100MHz_des_100MHz_same_phase(dut):
    cocotb.start_soon(Clock(dut.src_clock, 10, unit='ns').start())  # src_clock, 100MHz
    cocotb.start_soon(Clock(dut.des_clock, 10, unit='ns').start())  # des_clock, 100MHz same phase
    await init_dut(dut)
    await run_test(dut)

# Test Case 2: src_clock fast, des_clock slow
@cocotb.test()
async def test_src_100MHz_des_50MHz(dut):
    cocotb.start_soon(Clock(dut.src_clock, 10, unit='ns').start())  # Fast src_clock, 100 MHz
    cocotb.start_soon(Clock(dut.des_clock, 20, unit='ns').start())  # Slow des_clock, 50 MHz
    await init_dut(dut)
    await run_test(dut)

# Test Case 3: src_clock slow, des_clock fast
@cocotb.test()
async def test_src_50MHz_des_100MHz(dut):
    cocotb.start_soon(Clock(dut.src_clock, 20, unit='ns').start())  # Slow src_clock, 50MHz
    cocotb.start_soon(Clock(dut.des_clock, 10, unit='ns').start())   # Fast des_clock, 100MHz
    await init_dut(dut)
    await run_test(dut)

# Test Case 4: src_clock and des_clock same speed, different phase
@cocotb.test()
async def test_src_100MHz_des_100MHz_and_different_phase(dut):
    cocotb.start_soon(Clock(dut.src_clock, 10, unit='ns').start())  # src_clock, 100MHz
    await Timer(5, unit='ns')  # Add manual phase shift
    cocotb.start_soon(Clock(dut.des_clock, 10, unit='ns').start())  # des_clock, 100MHz with phase shift
    await init_dut(dut)
    await run_test(dut)

# Test Case 5: src_clock slow, des_clock fast
@cocotb.test()
async def test_RTL_Bug_src_100MHz_des_250MHz(dut):
    cocotb.start_soon(Clock(dut.src_clock, 10, unit='ns').start())  # Slow src_clock, 100MHz
    cocotb.start_soon(Clock(dut.des_clock, 4, unit='ns').start())   # Fast des_clock, 250MHz
    await init_dut(dut)
    await run_test(dut)


# Test Case 6: Reset Test
@cocotb.test()
async def test_reset(dut):
    src_period = 10  # Fixed period for src_clock
    des_period = 10  # Fixed period for des_clock

    cocotb.start_soon(Clock(dut.src_clock, src_period, unit='ns', period_high=(src_period+1)//2 if src_period%2 else src_period//2).start())
    cocotb.start_soon(Clock(dut.des_clock, des_period, unit='ns', period_high=(des_period+1)//2 if des_period%2 else des_period//2).start())

    # Initialize DUT with reset
    await init_dut(dut)

    # De-assert reset and toggle src_pulse
    dut.rst_in.value = 0
    await RisingEdge(dut.src_clock)
    dut.src_pulse.value = 1
    await RisingEdge(dut.src_clock)
    dut.src_pulse.value = 0

    # Assert & De-assert reset
    await RisingEdge(dut.src_clock)
    await RisingEdge(dut.src_clock)
    dut.rst_in.value = 1
    await RisingEdge(dut.src_clock)
    dut.rst_in.value = 0
    await RisingEdge(dut.src_clock)


    # Ensure des_pulse is not asserted after reset
    des_pulse_received = False
    des_clock_cycles = 0
    while not des_pulse_received and des_clock_cycles < 5:
        await RisingEdge(dut.des_clock)
        des_clock_cycles += 1
        dut._log.info(f"des_pulse = {dut.des_pulse.value}")
        if dut.des_pulse.value == 0:
            des_pulse_received = True

    assert des_pulse_received, "des_pulse should not be asserted after reset"


# Test Case 7: distance frequencies
@cocotb.test()
async def test_src_1MHz_des_100MHz(dut):
    cocotb.start_soon(Clock(dut.src_clock, 1000, unit='ns').start())  # Slow src_clock, 1MHz
    cocotb.start_soon(Clock(dut.des_clock, 10, unit='ns').start())   # Fast des_clock, 100MHz
    await init_dut(dut)
    await run_test(dut)

# Test Case 8: Inverse frequencies
@cocotb.test()
async def test_src_100MHz_des_1MHz(dut):
    cocotb.start_soon(Clock(dut.src_clock, 10, unit='ns').start())  # Slow src_clock, 100MHz
    cocotb.start_soon(Clock(dut.des_clock, 1000, unit='ns').start())   # Fast des_clock, 1MHz
    await init_dut(dut)
    await run_test(dut)



