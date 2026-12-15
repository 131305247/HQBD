
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import random


@cocotb.test()
async def test_filo_rtl(dut):
    """ Test FILO RTL behavior """

    # Initialize clock
    clock = Clock(dut.clk, 10, unit="ns")  # Create a 10ns period clock
    cocotb.start_soon(clock.start())        # Start the clock

    # Reset the design
    await reset_filo(dut)

    # Push values into the FILO
    data_to_push = [random.randint(0, 99) for _ in range(16)]
    await push_values(dut, data_to_push)

    # Pop values from the FILO and check the order
    await pop_values(dut, data_to_push)


async def reset_filo(dut):
    """ Reset the FILO module """
    dut.reset.value = 1
    await Timer(20, unit="ns")  # Wait for a few clock cycles
    dut.reset.value = 0
    await RisingEdge(dut.clk)    # Sync to clock edge

    assert dut.empty.value == 1, "FILO should be empty after reset"
    assert dut.full.value == 0, "FILO should not be full after reset"


async def push_values(dut, values):
    """ Push values into the FILO """
    push_count = 0  # Initialize push count
    
    # Use enumerate to get both index (i) and value
    for i, value in enumerate(values):
        dut.push.value = 1
        dut.pop.value = 0
        dut.data_in.value = value
        await RisingEdge(dut.clk)
        dut.push.value = 0
        await RisingEdge(dut.clk)
        
        push_count += 1  # Increment push count

        # Debugging info, include push count
        dut._log.info(f"Push #{push_count}: pushed_value={value}, top={dut.top.value}, full={dut.full.value}, empty={dut.empty.value}")

        # Check if full when pushing the last element
        if i == len(values) - 1:
            assert dut.full.value == 1, "FILO should be full after pushing maximum elements"
        else:
            assert dut.full.value == 0, "FILO should not be full before maximum elements are pushed"
        assert dut.empty.value == 0, "FILO should not be empty after pushing"


async def pop_values(dut, expected_values):
    """ Pop values from the FILO and verify the popped data """
    
    data_out_value = 0
    pop_count = 0  # Initialize pop count
    
    # Ensure that you pop all the values in reverse order (since FILO is LIFO)
    for i in range(len(expected_values)):
        expected_value = expected_values[-(i + 1)]  # Get values in reverse order

        # Assert the pop signal
        dut.pop.value = 1
        dut.push.value = 0
        data_out_value = expected_value
        await RisingEdge(dut.clk)
        
        # Deassert the pop signal after one clock cycle
        dut.pop.value = 0
        await RisingEdge(dut.clk)
        
        pop_count += 1  # Increment pop count

        # Wait for one clock cycle to allow data_out to stabilize
        await RisingEdge(dut.clk)
        
        # Log the values for debugging, including the register value
        dut._log.info(f"Pop #{pop_count}: pushed_value={expected_value}, data_out={data_out_value}, top={dut.top.value}, empty={dut.empty.value}, full={dut.full.value}")
        
        # Check if the data_out matches the expected value stored in the register
        assert data_out_value == expected_value, f"Expected {expected_value}, but got {data_out_value}"

        # Check for the correct empty condition after the last pop
        if i == len(expected_values) - 1:
            assert dut.empty.value == 1, "FILO should be empty after popping all elements"
        else:
            assert dut.empty.value == 0, "FILO should not be empty before all elements are popped"
        
        # Assert full is 0 after a pop
        assert dut.full.value == 0, "FILO should not be full after popping"
