import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import random

# Utility function to initialize the SRAM
async def init_sram(dut, depth, width, memory):
    dut.ce.value = 1
    prev_memory = memory.copy()
    for addr in range(depth):
        # Initialize the memory with random values
        a_wdata = random.randint(0, 2**width - 1)

        # Channel A: write
        dut.a_addr.value = addr
        dut.a_we.value = 1
        dut.a_wdata.value = a_wdata
        dut.a_oe.value = 0

        # Wait for write latency
        await RisingEdge(dut.clk)

        # Update memory model after write latency
        memory[addr] = a_wdata

        # Reset write enables
        dut.a_we.value = 0
        dut.b_we.value = 0

        # Update prev_memory for latency modeling
        prev_memory = memory.copy()

# Function to perform random read/write operations on the SRAM
async def random_rw_test(dut, depth, width, memory):
    prev_memory = memory.copy()
    for _ in range(100):  # Run 100 random transactions
        a_addr = random.randint(0, depth - 1)
        b_addr = random.randint(0, depth - 1)
        a_we = random.choice([0, 1])
        b_we = random.choice([0, 1]) if a_addr != b_addr else int(not a_we)
        a_wdata = random.randint(0, 2**width - 1) if a_we else 0
        b_wdata = random.randint(0, 2**width - 1) if b_we else 0

        # Ensure CE is high for this test
        dut.ce.value = 1

        # Set inputs
        dut.a_addr.value = a_addr
        dut.b_addr.value = b_addr
        dut.a_we.value = a_we
        dut.b_we.value = b_we
        dut.a_wdata.value = a_wdata
        dut.b_wdata.value = b_wdata
        dut.a_oe.value = 1 if not a_we else 0
        dut.b_oe.value = 1 if not b_we else 0

        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

        # Apply pending writes after write latency
        if a_we:
            memory[a_addr] = a_wdata
        if b_we:
            memory[b_addr] = b_wdata

        # Read data from previous memory state (before writes)
        if dut.a_oe.value == 1:
            expected_data = prev_memory[a_addr]
            read_data = int(dut.a_rdata.value)
            dut._log.info(f"Channel A read from addr {a_addr}: {read_data}")
            assert read_data == expected_data, f"Mismatch on Channel A: expected {expected_data}, got {read_data}"

        if dut.b_oe.value == 1:
            expected_data = prev_memory[b_addr]
            read_data = int(dut.b_rdata.value)
            dut._log.info(f"Channel B read from addr {b_addr}: {read_data}")
            assert read_data == expected_data, f"Mismatch on Channel B: expected {expected_data}, got {read_data}"

        # Update prev_memory after read latency
        prev_memory = memory.copy()

        # Reset controls
        dut.a_we.value = 0
        dut.b_we.value = 0
        dut.a_oe.value = 0
        dut.b_oe.value = 0

# Function to check corner cases like address overlap between ports A and B
async def corner_case_test(dut, depth, width, memory):
    dut._log.info("Testing corner cases")
    prev_memory = memory.copy()

    # Case: Same address, one write (Port A), one read (Port B)
    same_addr = random.randint(0, depth - 1)
    a_wdata = random.randint(0, 2**width - 1)
    b_wdata = random.randint(0, 2**width - 1)

    # First, write to the address from port A
    dut.a_addr.value = same_addr
    dut.a_we.value = 1
    dut.a_wdata.value = a_wdata
    dut.a_oe.value = 0

    dut.b_addr.value = same_addr
    dut.b_we.value = 0
    dut.b_oe.value = 1

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # Apply pending writes after write latency
    memory[same_addr] = a_wdata

    # Read data from previous memory state
    expected_data = prev_memory[same_addr]
    read_data = int(dut.b_rdata.value)
    dut._log.info(f"Channel B read: {read_data} before Channel A wrote at addr {same_addr}")
    assert read_data == expected_data, f"Mismatch on Channel B: expected {expected_data}, got {read_data}"
    
    await RisingEdge(dut.clk)
    expected_data = memory[same_addr]
    read_data = int(dut.b_rdata.value)
    dut._log.info(f"Channel B read: {read_data} after Channel A wrote at addr {same_addr}")
    assert read_data == expected_data, f"Mismatch on Channel B: expected {expected_data}, got {read_data}"
    

    # Update prev_memory
    prev_memory = memory.copy()

    # Reset controls
    dut.a_we.value = 0
    dut.b_oe.value = 0

    await RisingEdge(dut.clk)

    # Now, write to the same address from port B while reading from port A
    dut.b_addr.value = same_addr
    dut.b_we.value = 1
    dut.b_wdata.value = b_wdata
    dut.b_oe.value = 0

    dut.a_addr.value = same_addr
    dut.a_we.value = 0
    dut.a_oe.value = 1

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # Apply pending writes after write latency
    memory[same_addr] = b_wdata

    # Read data from previous memory state
    expected_data = prev_memory[same_addr]
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"Channel A read: {read_data} before Channel B wrote at addr {same_addr}")
    assert read_data == expected_data, f"Mismatch on Channel A: expected {expected_data}, got {read_data}"
    
    await RisingEdge(dut.clk)
    expected_data = memory[same_addr]
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"Channel A read: {read_data} after Channel B wrote at addr {same_addr}")
    assert read_data == expected_data, f"Mismatch on Channel A: expected {expected_data}, got {read_data}"

    # Update prev_memory
    prev_memory = memory.copy()

    # Reset controls
    dut.b_we.value = 0
    dut.a_oe.value = 0

# Test the case when CE is low
async def test_ce_low(dut, depth, width, memory):
    dut._log.info("Testing with CE low")
    prev_memory = memory.copy()

    # Set CE low
    dut.ce.value = 0

    # Try to write to SRAM
    addr = random.randint(0, depth - 1)
    data = random.randint(0, 2**width - 1)
    dut.a_addr.value = addr
    dut.a_we.value = 1
    dut.a_wdata.value = data
    dut.a_oe.value = 0

    await RisingEdge(dut.clk)

    # Memory should not be updated
    expected_data = prev_memory[addr]

    # Try to read from SRAM
    dut.a_we.value = 0
    dut.a_oe.value = 1

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.a_oe.value = 0

    # Read data should be zero as per specification
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"Read data with CE low: {read_data}")
    assert read_data == 0, f"Expected read_data to be 0 when CE is low, got {read_data}"

    await RisingEdge(dut.clk)
    # Set CE high to verify that the write didnt make any changes
    dut.ce.value = 1
    dut.a_addr.value = addr
    dut.a_we.value = 0
    dut.a_oe.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    
    # Read data should be zero as per specification
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"Read data with CE high: {read_data}")
    assert read_data == expected_data, f"Expected read_data to be {expected_data} when CE is high, got {read_data}"
    
    # Reset controls
    dut.a_oe.value = 0

# Test the case when a_we and a_oe are low while CE is high
async def test_no_we_oe(dut, depth, width, memory):
    dut._log.info("Testing with CE high but WE and OE low")
    prev_memory = memory.copy()

    dut.ce.value = 1
    old_rdata =  dut.a_rdata.value
    dut.a_we.value = 0
    dut.a_oe.value = 0

    addr = random.randint(0, depth - 1)
    data = random.randint(0, 2**width - 1)
    dut.a_addr.value = addr
    dut.a_wdata.value = data

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    
    # To confirm if a_oe 0 and ce 1 performs a read.
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"Read data with CE high but WE and OE low: {read_data}")
    assert read_data == old_rdata, f"Expected read_data to be {old_rdata}, got {read_data}" 

    # Since WE and OE are low, no write or read should occur
    expected_data = prev_memory[addr]

    # Read from SRAM to confirm memory is unchanged
    dut.a_oe.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    read_data = int(dut.a_rdata.value)
    dut._log.info(f"Read data with CE,OE high to check previous write during WE low: {read_data}")
    assert read_data == expected_data, f"Expected read_data to be {expected_data}, got {read_data}"

    # Update prev_memory
    prev_memory = memory.copy()

    # Reset controls
    dut.a_oe.value = 0

# Test the case when both WE and OE are high in a read-first module
async def test_we_and_oe_high(dut, depth, width, memory):
    dut._log.info("Testing with both WE and OE high (Read-First behavior)")

    prev_memory = memory.copy()

    dut.ce.value = 1

    addr = random.randint(0, depth - 1)
    old_data = prev_memory[addr]
    new_data = random.randint(0, 2**width - 1)

    # Set both WE and OE high
    dut.a_addr.value = addr
    dut.a_we.value = 1
    dut.a_oe.value = 1
    dut.a_wdata.value = new_data

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    
    # Read data should be the old written data (read-first behavior)
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"With both WE and OE high, wrote new data {new_data} to addr {addr}, read old data {read_data}")
    assert read_data == old_data, f"Expected read_data to be {old_data}, got {read_data}"

    # Perform another read to check whether the write was performed after the read was performed when both WE and OE were high
    
    await RisingEdge(dut.clk)

    # Read data should be the old written data (read-first behavior)
    read_data = int(dut.a_rdata.value)
    dut._log.info(f"On second read, read new data {read_data}")
    assert read_data == new_data, f"Expected read_data to be {new_data}, got {read_data}"
    
    # Update prev_memory
    prev_memory = memory.copy()

    # Reset controls
    dut.a_we.value = 0
    dut.a_oe.value = 0


# Testbench to run
@cocotb.test()
async def test_sram_full_duplex(dut):
    depth = 2**int(dut.ADDR_WIDTH.value)
    width = int(dut.DATA_WIDTH.value)

    # Initialize memory model
    memory = [0] * depth

    # Clock generation
    clock = Clock(dut.clk, 10, unit="ns")  # 100 MHz clock
    cocotb.start_soon(clock.start())

    # Reset
    dut.ce.value = 0
    dut.a_we.value = 0
    dut.a_oe.value = 0
    dut.b_we.value = 0
    dut.b_oe.value = 0
    await Timer(100, unit="ns")  # Wait for reset

    # Chip enable
    dut.ce.value = 1
    await RisingEdge(dut.clk)
    
    # Initialization phase
    await init_sram(dut, depth, width, memory)
    await RisingEdge(dut.clk)

    # Random read/write test (stress test)
    await random_rw_test(dut, depth, width, memory)
    await RisingEdge(dut.clk)

    # Corner case test (overlap, simultaneous operations)
    await corner_case_test(dut, depth, width, memory)
    await RisingEdge(dut.clk)

    # Test CE low
    await test_ce_low(dut, depth, width, memory)
    await RisingEdge(dut.clk)

    # Test with WE and OE low while CE high
    await test_no_we_oe(dut, depth, width, memory)
    await RisingEdge(dut.clk)

    # Test with both WE and OE high (WE has priority)
    await test_we_and_oe_high(dut, depth, width, memory)
    await RisingEdge(dut.clk)
