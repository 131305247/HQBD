import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import random

@cocotb.test()
async def test_iir_filter(dut):
    """Test the IIR filter with various input patterns and monitor assertions."""

    # Start the clock (10ns period = 100MHz)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Apply reset
    dut.rst.value = 1
    dut.x.value = 0
    print("[INFO] Applying reset")
    await Timer(20, unit="ns")  # Wait for two clock cycles
    dut.rst.value = 0
    print("[INFO] Deasserting reset")

    # Wait for the system to stabilize
    for _ in range(3):
        await RisingEdge(dut.clk)

    # Apply an impulse response (dirac delta function)
    dut.x.value = 1 << 14  # Large single impulse
    print(f"[STIM] Impulse applied: {dut.x.value.signed_integer}")
    await RisingEdge(dut.clk)
    dut.x.value = 0  # Zero input after impulse
    print(f"[STIM] Input set to zero after impulse")

    # Wait for response propagation
    for _ in range(10):
        await RisingEdge(dut.clk)

    # Apply random noise input
    print("[INFO] Applying random noise input")
    for _ in range(20):
        rand_val = random.randint(-32768, 32767)
        dut.x.value = rand_val
        print(f"[STIM] Random input: {rand_val}")
        await RisingEdge(dut.clk)

    # Ensure shift registers are updating correctly (wait a few cycles)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)  # Extra cycle for propagation

    print(f"[CHECK] x_prev1: {dut.x_prev1.value.signed_integer}, Expected: {dut.x.value.signed_integer}")
    print(f"[CHECK] x_prev2: {dut.x_prev2.value.signed_integer}, Expected: {dut.x_prev1.value.signed_integer}")
    
    assert dut.x_prev1.value.signed_integer == dut.x.value.signed_integer, "Shift register failure in x_prev1"
    assert dut.x_prev2.value.signed_integer == dut.x_prev1.value.signed_integer, "Shift register failure in x_prev2"

    print("[TEST PASSED] IIR filter shift registers updated correctly.")
