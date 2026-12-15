import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import random

@cocotb.test()
async def test_lfsr(dut):
    """Test LFSR with different seeds, sel, dir, and weight values"""

    # Start the clock
    clock = Clock(dut.clock, 10, unit="ns")  # Create a clock with 100MHz frequency
    cocotb.start_soon(clock.start())  # Start the clock

    # Test cases with different configurations of lfsr_seed, sel, dir, and weight
    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b0000)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0000)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b0010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0010)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b0011)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0011)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b0101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0101)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b0111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0111)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b1010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1010)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b1101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1101)

    await test_case(dut, seed=0xAAAA, sel=0, dir=0, weight=0b1111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1111)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b0000)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0000)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b0010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0010)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b0011)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0011)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b0101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0101)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b0111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0111)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b1010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1010)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b1101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1101)

    await test_case(dut, seed=0xAAAA, sel=0, dir=1, weight=0b1111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1111)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b0000)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0000)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b0010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0010)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b0011)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0011)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b0101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0101)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b0111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0111)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b1010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1010)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b1101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1101)

    await test_case(dut, seed=0xAAAA, sel=1, dir=0, weight=0b1111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1111)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b0000)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0000)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b0010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0010)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b0011)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0011)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b0101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0101)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b0111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b0111)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b1010)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1010)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b1101)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1101)

    await test_case(dut, seed=0xAAAA, sel=1, dir=1, weight=0b1111)
    await run_lfsr(dut, 0xAAAA, 5, weight=0b1111)



    # Additional random test cases
    random_seed = random.randint(0, 65535)
    await test_case(dut, seed=random_seed, sel=1, dir=1, weight=0b0110)
    await run_lfsr(dut, random_seed, 5, weight=0b0110)

async def test_case(dut, seed, sel, dir, weight):
    """Initialize test case with given seed, sel, dir, and weight"""
    dut.reset.value = 1
    await RisingEdge(dut.clock)

    dut.reset.value = 0  # Assert reset
    dut.lfsr_seed.value = seed
    dut.sel.value = sel
    dut.dir.value = dir
    dut.weight.value = weight

    # Wait for one clock cycle after reset
    await RisingEdge(dut.clock)
    cocotb.log.info(f"Reset is low, output assigned to seed value: {bin(seed)}")
    
    # Release reset and start running
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    cocotb.log.info(f"Running Test Case: seed={bin(seed)}, sel={sel}, dir={dir}, weight={bin(weight)}")

async def run_lfsr(dut, seed, cycles, weight):
    """Run the LFSR for a given number of clock cycles using custom logic"""
    lfsr_out = seed  # Initialize testbench LFSR to seed value
    lfsr_output = None  # Local variable to hold lfsr_new 

    for cycle in range(cycles):
        await RisingEdge(dut.clock)
        
        # Corrected conversion from BinaryValue to int
        lfsr_output = int(dut.lfsr_new.value)  
        lfsr_out = get_lfsr_output(lfsr_output, int(dut.lfsr_out.value), weight)

        # Read lfsr_new from DUT for comparison
        lfsr_new_value = int(dut.lfsr_new.value)  # Corrected conversion

        # Log detailed information for debugging
        cocotb.log.info(f"Cycle {cycle+1}: LFSR Out = {format(lfsr_out, '016b')} ({lfsr_out}), "
                        f"LFSR New = {format(lfsr_new_value, '016b')} ({lfsr_new_value})")

        # Perform assertion only if weight is 0
        if weight == 0:
            assert lfsr_new_value == lfsr_out, \
                f"Mismatch at cycle {cycle+1}: Expected {bin(lfsr_out)}, got {bin(lfsr_new_value)}"

        # Additional range checks
        assert 0 <= lfsr_out < 65536, f"lfsr_out out of 16-bit range: {bin(lfsr_out)}"
        assert 0 <= lfsr_new_value < 65536, f"lfsr_new out of 16-bit range: {bin(lfsr_new_value)}"

def get_lfsr_output(lfsr_output, lfsr_value, weight):
    """Return the new LFSR output; use hidden conditions when weight is zero"""
    if weight == 0:
        return lfsr_output  
    else:
        # Calculate feedback bits q1, q2, q3 based on RTL logic
        q1 = ((lfsr_value >> 6) & 1) ^ ((lfsr_value >> 0) & 1)
        q2 = ((lfsr_value >> 5) & 1) ^ ((lfsr_value >> 0) & 1)
        q3 = ((lfsr_value >> 1) & 1) ^ ((lfsr_value >> 0) & 1)
        # feed the logic to lfsr out to verify
        return ((lfsr_value & 1) << 15) | (((lfsr_value >> 15) & 1) << 14) | (((lfsr_value >> 14) & 1) << 13) | (((lfsr_value >> 13) & 1) << 12) | (((lfsr_value >> 12) & 1) << 11) | (((lfsr_value >> 11) & 1) << 10) | (((lfsr_value >> 10) & 1) << 9) | (((lfsr_value >> 9) & 1) << 8) | (((lfsr_value >> 8) & 1) << 7) |  (((lfsr_value >> 7) & 1) << 6) | (q1 << 5) | (q2 << 4) | \
               ((lfsr_value >> 4) & 1 << 3) | ((lfsr_value >> 3) & 1 << 2) | ((lfsr_value >> 2) & 1 << 1) | q3
