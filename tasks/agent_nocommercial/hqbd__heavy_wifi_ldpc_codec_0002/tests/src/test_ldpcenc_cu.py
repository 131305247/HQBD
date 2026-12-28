"""
Enhanced Cocotb testbench for LDPC Encoder Control Unit Bug Detection
Will FAIL for buggy RTL and PASS for fixed RTL
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

# State machine states
ST_IDLE = 0
ST_MSG = 1
ST_WAIT = 2
ST_PRT = 3

class LDPCTestbench:
    def __init__(self, dut):
        self.dut = dut
        self.error_count = 0
        
    async def reset_dut(self):
        """Reset the DUT"""
        self.dut.srst.value = 1
        await RisingEdge(self.dut.clk)
        self.dut.srst.value = 0
        await RisingEdge(self.dut.clk)
        
        # Clear all inputs
        self.dut.vld_in.value = 0
        self.dut.sop_in.value = 0
        self.dut.data_in.value = 0
        await RisingEdge(self.dut.clk)
        
    async def wait_for_state(self, target_state, max_cycles=30):
        """Wait for specific state with timeout."""
        wait_cycles = 0
        while int(self.dut.state.value) != target_state and wait_cycles < max_cycles:
            await RisingEdge(self.dut.clk)
            await Timer(1, unit="ns")
            wait_cycles += 1

        if int(self.dut.state.value) != target_state:
            self.dut._log.error(f"Timeout waiting for state {target_state}")
            self.error_count += 1
            
    def log_error(self, message):
        """Log error and increment counter"""
        self.dut._log.error(f"ERROR: {message}")
        self.error_count += 1
        
    def log_pass(self, message):
        """Log pass message"""
        self.dut._log.info(f"PASS: {message}")

@cocotb.test()
async def test_msg_counter_bug_enhanced(dut):
    """Test Case 1: Enhanced MSG State Counter Bug Detection (BUG 1)"""
    
    tb = LDPCTestbench(dut)
    
    # Start clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    
    # Initialize
    dut.rst_n.value = 0
    await Timer(50, unit="ns")
    dut.rst_n.value = 1
    await Timer(20, unit="ns")
    
    dut._log.info("=== Test Case 1: Enhanced MSG State Counter Bug Detection ===")
    
    # Reset and configure
    await tb.reset_dut()
    dut.mode_in.value = 0b0100  # Rate 1/2, Length 1296 (cnt_vld_max = 1)
    
    # Start sequence
    dut.sop_in.value = 1
    dut.vld_in.value = 1
    dut.data_in.value = 0x1111111
    
    await RisingEdge(dut.clk)
    dut.sop_in.value = 0
    
    # Create specific test pattern to expose BUG 1
    # BUG 1: cnt_sym increments when cnt_vld=cnt_vld_max even without vld_in
    cycle_count = 0
    
    while int(dut.state.value) == ST_MSG and cycle_count < 30:
        prev_cnt_sym = int(dut.cnt_sym.value)
        prev_cnt_vld = int(dut.cnt_vld.value)
        
        # Create specific condition: cnt_vld will reach cnt_vld_max but vld_in=0
        if cycle_count % 4 == 0:
            dut.vld_in.value = 1  # This will increment cnt_vld
        elif cycle_count % 4 == 1:
            dut.vld_in.value = 0  # This cycle: cnt_vld=cnt_vld_max but vld_in=0
        else:
            dut.vld_in.value = 0
            
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        cycle_count += 1

        current_cnt_sym = int(dut.cnt_sym.value)
        current_cnt_vld = int(dut.cnt_vld.value)
        
        # BUG 1 DETECTION: cnt_sym should NOT increment when vld_in=0
        if current_cnt_sym != prev_cnt_sym:
            # Check if increment happened without vld_in (this is the bug)
            if int(dut.vld_in.value) == 0 and prev_cnt_vld == int(dut.cnt_vld_max.value):
                tb.log_error(f"BUG 1 DETECTED - cnt_sym incremented without vld_in!")
                tb.log_error(f"  Cycle {cycle_count}: cnt_sym {prev_cnt_sym}->{current_cnt_sym}")
                tb.log_error(f"  vld_in=0, prev_cnt_vld={prev_cnt_vld}, cnt_vld_max={int(dut.cnt_vld_max.value)}")
        
        dut.data_in.value = int(dut.data_in.value) + 1
    
    dut.vld_in.value = 0
    
    if tb.error_count == 0:
        tb.log_pass("MSG state counter test completed - no bugs detected")
    else:
        tb.log_error(f"MSG state counter test failed with {tb.error_count} errors")
        
    dut._log.info("MSG state counter test completed")
    
    # FAIL if bugs detected (for buggy RTL)
    assert tb.error_count == 0, f"BUG 1 detected in RTL - {tb.error_count} errors found"

@cocotb.test()
async def test_prt_counter_bug_enhanced(dut):
    """Test Case 2: Enhanced PRT State Counter Bug Detection (BUG 2)"""
    
    tb = LDPCTestbench(dut)
    
    # Start clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    
    # Initialize
    dut.rst_n.value = 0
    await Timer(50, unit="ns")
    dut.rst_n.value = 1
    await Timer(20, unit="ns")
    
    dut._log.info("=== Test Case 2: Enhanced PRT State Counter Bug Detection ===")
    
    # Reset and configure
    await tb.reset_dut()
    dut.mode_in.value = 0b0100  # Rate 1/2, Length 1296 (cnt_vld_max = 1)
    
    # Start sequence and get through MSG state quickly
    dut.sop_in.value = 1
    dut.vld_in.value = 1
    dut.data_in.value = 0x2222222
    
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    dut.sop_in.value = 0

    await tb.wait_for_state(ST_MSG, 5)

    # Keep valid data flowing until the controller leaves MSG. Sampling after
    # the clock edge avoids depending on cocotb scheduler delta ordering.
    msg_cycles = 0
    while int(dut.state.value) == ST_MSG and msg_cycles < 80:
        dut.vld_in.value = 1
        dut.data_in.value = int(dut.data_in.value) + 1
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        msg_cycles += 1

    if int(dut.state.value) == ST_MSG:
        tb.log_error("Timeout leaving MSG state before PRT test")

    dut.vld_in.value = 0

    # Wait for PRT state
    await tb.wait_for_state(ST_PRT, 10)
    
    cycle_count = 0
    
    # Monitor counter behavior during PRT state with specific vld_in patterns
    while int(dut.state.value) == ST_PRT and cycle_count < 25:
        prev_cnt_sym = int(dut.cnt_sym.value)
        prev_cnt_vld = int(dut.cnt_vld.value)
        
        # Create specific test pattern: alternate vld_in to expose the bug
        if cycle_count % 4 == 0:
            dut.vld_in.value = 1  # Set vld_in=1 when cnt_vld will reach max
        else:
            dut.vld_in.value = 0  # Set vld_in=0 when cnt_vld will reach max
            
        await RisingEdge(dut.clk)
        cycle_count += 1
        
        current_cnt_sym = int(dut.cnt_sym.value)
        current_cnt_vld = int(dut.cnt_vld.value)
        current_vld_in = int(dut.vld_in.value)
        
        # BUG 2 DETECTION: In PRT state, cnt_sym should increment regardless of vld_in
        # But buggy RTL only increments when vld_in=1
        if prev_cnt_vld == int(dut.cnt_vld_max.value) and current_cnt_vld == 0:
            # This means cnt_vld wrapped, so cnt_sym should have incremented
            if current_cnt_sym == prev_cnt_sym:
                # cnt_sym didn't increment - this indicates the bug
                if not current_vld_in:  # Only flag if vld_in was 0
                    tb.log_error(f"BUG 2 DETECTED - cnt_sym failed to increment in PRT state!")
                    tb.log_error(f"  Cycle {cycle_count}: cnt_sym stayed at {prev_cnt_sym}")
                    tb.log_error(f"  vld_in={current_vld_in}, cnt_vld wrapped from {prev_cnt_vld} to {current_cnt_vld}")
    
    dut.vld_in.value = 0
    
    if tb.error_count == 0:
        tb.log_pass("PRT state counter test completed - no bugs detected")
    else:
        tb.log_error(f"PRT state counter test failed with {tb.error_count} errors")
        
    dut._log.info("PRT state counter test completed")
    
    # FAIL if bugs detected (for buggy RTL)
    assert tb.error_count == 0, f"BUG 2 detected in RTL - {tb.error_count} errors found"

@cocotb.test()
async def test_data_register_bug_enhanced(dut):
    """Test Case 3: Enhanced Data Register Bug Detection (BUG 3)"""
    
    tb = LDPCTestbench(dut)
    
    # Start clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    
    # Initialize
    dut.rst_n.value = 0
    await Timer(50, unit="ns")
    dut.rst_n.value = 1
    await Timer(20, unit="ns")
    
    dut._log.info("=== Test Case 3: Enhanced Data Register Bug Detection ===")
    
    # Reset and configure
    await tb.reset_dut()
    dut.mode_in.value = 0b1001  # Rate 2/3, Length 1944 (cnt_vld_max = 2)
    
    # Start encoding with distinctive data pattern
    dut.sop_in.value = 1
    dut.vld_in.value = 1
    dut.data_in.value = 0x3333333
    
    await RisingEdge(dut.clk)
    dut.sop_in.value = 0
    
    # Feed more data to populate data registers
    dut.data_in.value = 0x4444444
    await RisingEdge(dut.clk)
    dut.data_in.value = 0x5555555
    await RisingEdge(dut.clk)
    dut.data_in.value = 0x6666666
    await RisingEdge(dut.clk)
    
    # Continue through message phase to get stable data register values
    msg_cycle_count = 0
    while int(dut.state.value) == ST_MSG and msg_cycle_count < 60:
        await RisingEdge(dut.clk)
        msg_cycle_count += 1
        dut.vld_in.value = 1
        dut.data_in.value = int(dut.data_in.value) + 1
    
    dut.vld_in.value = 0
    
    # Capture data register values at end of MSG state
    final_msg_data_r1 = int(dut.data_r1.value)
    final_msg_data_r2 = int(dut.data_r2.value)
    final_msg_data_r3 = int(dut.data_r3.value)
    
    dut._log.info("Final MSG state data registers:")
    dut._log.info(f"  data_r1: 0x{final_msg_data_r1:07x}, data_r2: 0x{final_msg_data_r2:07x}, data_r3: 0x{final_msg_data_r3:07x}")
    
    # Wait for PRT state
    await tb.wait_for_state(ST_PRT, 10)
    
    # Monitor data registers during PRT state - they should NOT change
    prt_cycle_count = 0
    while int(dut.state.value) == ST_PRT and prt_cycle_count < 30:
        await RisingEdge(dut.clk)
        prt_cycle_count += 1
        
        current_data_r1 = int(dut.data_r1.value)
        current_data_r2 = int(dut.data_r2.value)
        current_data_r3 = int(dut.data_r3.value)
        current_cnt_vld = int(dut.cnt_vld.value)
        
        # BUG 3 DETECTION: Data registers should NOT change during PRT state
        if (current_data_r1 != final_msg_data_r1 or 
            current_data_r2 != final_msg_data_r2 or 
            current_data_r3 != final_msg_data_r3):
            tb.log_error("BUG 3 DETECTED - Data registers changed during PRT state!")
            tb.log_error(f"  PRT Cycle {prt_cycle_count}, cnt_vld={current_cnt_vld}:")
            tb.log_error(f"  Expected data_r1: 0x{final_msg_data_r1:07x}, Got: 0x{current_data_r1:07x}")
            tb.log_error(f"  Expected data_r2: 0x{final_msg_data_r2:07x}, Got: 0x{current_data_r2:07x}")
            tb.log_error(f"  Expected data_r3: 0x{final_msg_data_r3:07x}, Got: 0x{current_data_r3:07x}")
            break  # Stop on first detection
    
    if tb.error_count == 0:
        tb.log_pass("Data register preservation test completed - no bugs detected")
    else:
        tb.log_error(f"Data register preservation test failed with {tb.error_count} errors")
        
    dut._log.info("Data register preservation test completed")
    
    # FAIL if bugs detected (for buggy RTL)
    assert tb.error_count == 0, f"BUG 3 detected in RTL - {tb.error_count} errors found"

@cocotb.test()
async def test_comprehensive_sequence(dut):
    """Test Case 4: Comprehensive encoding sequence test"""
    
    tb = LDPCTestbench(dut)
    
    # Start clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())
    
    # Initialize
    dut.rst_n.value = 0
    await Timer(50, unit="ns")
    dut.rst_n.value = 1
    await Timer(20, unit="ns")
    
    dut._log.info("=== Test Case 4: Comprehensive Sequence Test ===")
    
    # Reset and configure
    await tb.reset_dut()
    dut.mode_in.value = 0b1000  # Rate 1/2, Length 1944
    
    # Start encoding
    # Record state sequence starting from IDLE (before sop_in transition)
    state_sequence = []
    state_sequence.append(int(dut.state.value))

    dut.sop_in.value = 1
    dut.vld_in.value = 1
    dut.data_in.value = 0x5555555
    
    await RisingEdge(dut.clk)
    dut.sop_in.value = 0
    
    total_cycles = 0
    
    # Run through complete encoding sequence
    while total_cycles < 200:
        await RisingEdge(dut.clk)
        total_cycles += 1
        
        current_state = int(dut.state.value)
        
        # Provide data during MSG state
        if current_state == ST_MSG:
            dut.vld_in.value = 1
            dut.data_in.value = int(dut.data_in.value) + 1
        else:
            dut.vld_in.value = 0
        
        # Record state changes
        if current_state != state_sequence[-1]:
            state_sequence.append(current_state)
            dut._log.info(f"State transition: {state_sequence[-2]} -> {state_sequence[-1]}")
        
        # Break if back to IDLE
        if current_state == ST_IDLE and len(state_sequence) > 1:
            break
        
        # Timeout protection
        if total_cycles >= 150:
            tb.log_error("Sequence appears stuck - possible bug")
            break
    
    # Verify expected state sequence: IDLE -> MSG -> WAIT -> PRT -> IDLE
    sequence_valid = True
    if len(state_sequence) >= 4:
        if (state_sequence[0] != ST_IDLE or state_sequence[1] != ST_MSG or 
            state_sequence[2] != ST_WAIT or state_sequence[3] != ST_PRT):
            sequence_valid = False
        if len(state_sequence) >= 5 and state_sequence[4] != ST_IDLE:
            sequence_valid = False
    else:
        sequence_valid = False
    
    if not sequence_valid:
        tb.log_error("Invalid state transition sequence!")
        for i, state in enumerate(state_sequence):
            dut._log.error(f"  State[{i}] = {state}")
        tb.error_count += 1
    else:
        tb.log_pass("Valid state transition sequence")
    
    if tb.error_count == 0:
        tb.log_pass(f"Comprehensive sequence completed in {total_cycles} cycles")
    else:
        tb.log_error(f"Comprehensive sequence failed with {tb.error_count} errors")
        
    dut._log.info("Comprehensive sequence test completed")
    
    # FAIL if bugs detected
    assert tb.error_count == 0, f"Sequence bugs detected in RTL - {tb.error_count} errors found"
