import cocotb
from cocotb.triggers import RisingEdge, Timer
import random

# Clock generation coroutine
async def generate_clock(dut, period=10, unit='ns'):
    """Generate clock with a period of `period` time units."""
    while True:
        dut.clk.value = 0
        await Timer(period // 2, unit=unit)
        dut.clk.value = 1
        await Timer(period // 2, unit=unit)

async def reset_dut(dut):
    """Reset DUT and verify initial conditions."""
    dut.rst.value = 1
    dut.data_in.value = 0
    dut.has_data_to_send.value = 0
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)

    assert dut.token.value == 0b0001, f"Reset failure: expected token 0001, got {dut.token.value}"
    assert dut.token_received.value == 0b0001, f"Reset failure: expected token_received 0001, got {dut.token_received.value}"
    assert int(dut.current_state.value) == 0, f"Reset failure: expected NODE0, got {int(dut.current_state.value)}"
    assert dut.data_out.value == 0, f"Reset failure: expected data_out 0, got {dut.data_out.value}"

@cocotb.test()
async def test_token_passing(dut):
    """Test FSM token passing and state transitions."""
    cocotb.start_soon(generate_clock(dut))
    await reset_dut(dut)

    expected_tokens = [0b0010, 0b0100, 0b1000, 0b0001]
    expected_states = [1, 2, 3, 0]

    for expected_token, expected_state in zip(expected_tokens, expected_states):
        await RisingEdge(dut.clk)
        assert dut.token.value == expected_token, f"Token transition error: expected {bin(expected_token)}, got {bin(dut.token.value)}"
        assert int(dut.current_state.value) == expected_state, f"State transition error: expected {expected_state}, got {int(dut.current_state.value)}"

@cocotb.test()
async def test_data_transmission(dut):
    """Test that data is only transmitted when the node has the token."""
    cocotb.start_soon(generate_clock(dut))
    await reset_dut(dut)

    for _ in range(10):
        data = random.randint(0, 15)
        dut.data_in.value = data
        dut.has_data_to_send.value = 1
        await RisingEdge(dut.clk)

        expected_data_out = data if (int(dut.token_received.value) & (1 << int(dut.current_state.value))) else 0
        assert dut.data_out.value == expected_data_out, f"Data mismatch: expected {expected_data_out}, got {dut.data_out.value}"

        dut.has_data_to_send.value = 0
        await RisingEdge(dut.clk)

@cocotb.test()
async def test_boundary_conditions(dut):
    """Check boundary conditions for data_in from 0 to 15."""
    cocotb.start_soon(generate_clock(dut))
    await reset_dut(dut)

    for data_in_value in range(16):
        dut.data_in.value = data_in_value
        dut.has_data_to_send.value = 1
        await RisingEdge(dut.clk)

        expected_data_out = data_in_value if (int(dut.token_received.value) & (1 << int(dut.current_state.value))) else 0
        assert dut.data_out.value == expected_data_out, f"Boundary test failed at data_in={data_in_value}, expected {expected_data_out}, got {dut.data_out.value}"

        dut.has_data_to_send.value = 0
        await RisingEdge(dut.clk)
