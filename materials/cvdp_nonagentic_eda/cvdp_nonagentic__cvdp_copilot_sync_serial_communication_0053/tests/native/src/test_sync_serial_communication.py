import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge,FallingEdge,Timer
import harness_library as hrs_lb
import random




# Main test for sync_communication top module
@cocotb.test()
async def test_sync_communication(dut):
    data_wd = int(dut.DATA_WIDTH.value)                                    # Get the data width from the DUT (Device Under Test)
    crc_width = int(dut.CRC_WIDTH.value)
    poly = int(dut.POLY.value)
    # Start the clock with a 10ns time period

    if data_wd == 8:
        range_value = 8
        data_in = random.randint(0, 127)
        sel = 1
    elif data_wd == 16:
        range_value = 16
        data_in = random.randint(0,4196)
        sel = 2
    elif data_wd == 32:
        range_value = 32
        data_in = random.randint(0,18192)
        sel = 3
    elif data_wd == 64:
        range_value = 64
        data_in = random.randint(0,154097)
        sel = 4

    cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())

    # Initialize the DUT signals with default 0
    await hrs_lb.dut_init(dut)

    # Reset the DUT rst_n signal
    await hrs_lb.reset_dut(dut.reset_n, duration_ns=25, active=False)

    # Ensure all control signals are low initially before starting the test
    dut.sel.value = 0
    dut.data_in.value = 0
    dut.received_1.value = 0
    dut.received_2.value = 0
    dut.enable_crc_error.value = 0

    # Main test loop to validate both PISO and SIPO functionality
    for _ in range(1):
        await drive_byte(dut,sel,range_value,data_in,data_wd,crc_width,poly)
        await FallingEdge(dut.clk)
        await hrs_lb.reset_dut(dut.reset_n, duration_ns=25, active=False)
        await RisingEdge(dut.clk)
        await drive_rx_error(dut,sel,range_value,data_in,data_wd,crc_width,poly)
        await FallingEdge(dut.clk)
        await hrs_lb.reset_dut(dut.reset_n, duration_ns=25, active=False)
        await RisingEdge(dut.clk)

    #await inject_parity_error(dut)


async def drive_byte(dut,sel,range_value,data_in,data_wd,crc_width,poly):
    dut.enable_crc_error.value = 0
    dut._log.info(f" DRIVE TRANSACTION NORMAL MODE")
    await RisingEdge(dut.clk)
    dut.data_in.value = data_in  # Assign a random byte (0-127)
    dut.sel.value  = sel
    await RisingEdge(dut.clk)
    data_in_bits = f'{data_in:0{range_value}b}'
    dut._log.info(f" data_in = {int(dut.data_in.value)}, sel = {dut.sel.value}")
    await RisingEdge(dut.clk)
    encoded_1 = int(dut.encoded_received_TX.value)
    dut.received_1.value = encoded_1
    
    await RisingEdge(dut.clk)
    #dut.enable_crc_error.value = 0
    error_corrected_1 = int(dut.error_corrected_1.value)
    error_detected_1 = int(dut.error_detected_1.value)
    if error_detected_1:
            assert error_corrected_1, "Error detected but not corrected!"
    dut._log.info(f" ecc_hamming_TX = {encoded_1}")
    #dut._log.info(f" data_out1 = {int(dut.uut_onebit_ecc1.data_out.value)}")
    await RisingEdge(dut.clk)
    crc_out = int(dut.crc_out.value)
    for i in range(range_value):
        dut.sel.value  = sel
        await RisingEdge(dut.clk)  
    await RisingEdge(dut.done)
    #await RisingEdge(dut.clk) 
    #dut._log.info(f"  data_out_rx = {int(dut.data_out_rx.value)} ")
    
    encoded_2 = int(dut.encoded_received_TX.value)
    dut.received_2.value = encoded_2
    
    
    await RisingEdge(dut.clk)
    
    
    error_corrected_2 = int(dut.error_corrected_2.value)
    error_detected_2 = int(dut.error_detected_2.value)
    await FallingEdge(dut.clk)
    data_out_rx = int(dut.data_out_rx_temp.value)
    expected_crc = compute_expected_crc(data_out_rx, data_wd, crc_width, poly)
    #dut._log.info(f" CHECK:: crc_out = {crc_out}, expected_crc = {expected_crc}, crc_error_detected = {dut.crc_error_detected.value}")
    if error_detected_2:
            assert error_corrected_2, "Error detected but not corrected!"
    dut._log.info(f" AFTER RX RECIVED DATA FROM TX")

    dut._log.info(f" ecc_hamming_RX = {encoded_2}, ecc_hamming_received_TX = {int(dut.received_2.value)} ")
    
    dut._log.info(f" data_in = {int(dut.data_in.value)}, sel = {dut.sel.value}, data_out = {int(dut.data_out.value)}, done = {dut.done.value}")
    
    
    expected_data_out = dut.data_in.value
    assert int(dut.data_out.value) == expected_data_out, f"Test failed: Expected {expected_data_out}, got {int(dut.data_out.value)}"
    dut._log.info(f" data_in = {int(dut.data_in.value)}, expected_data_out = {int(expected_data_out)}, data_out = {int(dut.data_out.value)}")
    dut._log.info(f" enable_crc_error = {dut.enable_crc_error.value} ")
    dut._log.info(f" actual_crc_out = {crc_out}, expected_crc = {expected_crc}, actual_crc_error_detected = {dut.crc_error_detected.value}, expected_crc_error_detected = {int(crc_out != expected_crc)}")
    assert crc_out == expected_crc, f" TEST FAILED actual_crc_out = {crc_out}, expected_crc = {expected_crc}"
    if crc_out != expected_crc:
         assert dut.crc_error_detected.value ==1, f"EST FAILED actual_crc_out = {crc_out}, expected_crc = {expected_crc}"
    #await RisingEdge(dut.clk)
    
    #assert int(dut.data_out.value) == expected_data_out, f"Test failed: Expected {expected_data_out}, got {int(dut.data_out.value)}"
    data_out = int(dut.data_out.value)
    data_out_bits = f'{data_out:0{range_value}b}'
    got_parity = {data_out_bits.count('1') % 2}
    expected_parity = {data_in_bits.count('1') % 2}
    #await RisingEdge(dut.clk)
    

    '''
    if expected_parity == got_parity:
        assert dut.parity_error.value == 0, f"Test passed: Got {dut.parity_error.value}"
    else:
        assert dut.parity_error.value == 1, f"Test failed: Got {dut.parity_error.value}" '''
    
    
    dut._log.info(f" ---------------------------------------------------------------------------------------------------------------------------")
    
async def drive_tx_error(dut,sel,range_value,data_in,data_wd):
    """Drive a byte of data to the DUT"""
    
    dut._log.info(f" INJECT ERROR AT BEFORE TX START")
    await RisingEdge(dut.clk)
    dut.data_in.value = data_in  # Assign a random byte (0-127)
    dut.sel.value  = sel
    await RisingEdge(dut.clk)
    data_in_bits = f'{data_in:0{range_value}b}'
    dut._log.info(f" data_in = {int(dut.data_in.value)}, sel = {dut.sel.value}")
    await RisingEdge(dut.clk)
    encoded_1 = int(dut.encoded_received_TX.value)
    dut.received_1.value = encoded_1
    received_1 = int(dut.received_1.value)
    random_bit_position = random.randint(0, data_wd - 1)
    received_1 ^= (1 << random_bit_position) 
    dut.received_1.value  = received_1
    await RisingEdge(dut.clk)
    error_corrected_1 = int(dut.error_corrected_1.value)
    error_detected_1 = int(dut.error_detected_1.value)
    if error_detected_1:
            assert error_corrected_1, "Error detected but not corrected!"
    dut._log.info(f" encoded_1 = {encoded_1}, received_1 = {int(dut.received_1.value)}, error_corrected_1 = {error_corrected_1} , error_detected_1 = {error_detected_1}")
    dut._log.info(f" data_out1 = {int(dut.uut_onebit_ecc1.data_out.value)}")
    await RisingEdge(dut.clk)
    for i in range(range_value):
        dut.sel.value  = sel
        await RisingEdge(dut.clk)  
    await RisingEdge(dut.done)
    dut._log.info(f"  data_out_rx = {int(dut.data_out_rx.value)} ")
    encoded_2 = int(dut.encoded_2.value)
    dut.received_2.value = encoded_2
    await RisingEdge(dut.clk)
    error_corrected_2 = int(dut.error_corrected_2.value)
    error_detected_2 = int(dut.error_detected_2.value)
    if error_detected_2:
        assert error_corrected_2, "Error detected but not corrected!"
    dut._log.info(f" encoded_2 = {encoded_2}, received_2 = {int(dut.received_2.value)} , error_corrected_2 = {error_corrected_2} , error_detected_2 = {error_detected_2}")
    dut._log.info(f" data_in = {int(dut.data_in.value)}, sel = {dut.sel.value}, data_out = {int(dut.data_out.value)}, done = {dut.done.value}")

    expected_data_out = dut.data_in.value
    dut._log.info(f" data_in = {int(dut.data_in.value)}, expected_data_out = {int(expected_data_out)}, data_out = {int(dut.data_out.value)}")

    assert int(dut.data_out.value) == expected_data_out, f"Test failed: Expected {expected_data_out}, got {int(dut.data_out.value)}"
    data_out = int(dut.data_out.value)
    data_out_bits = f'{data_out:0{range_value}b}'
    got_parity = {data_out_bits.count('1') % 2}
    expected_parity = {data_in_bits.count('1') % 2}
    dut._log.info(f"  expected_parity = {data_in_bits.count('1') % 2}, got_parity = {data_out_bits.count('1') % 2} parity_error = {dut.parity_error.value}")
    '''
    if expected_parity == got_parity:
        assert dut.parity_error.value == 0, f"Test passed: Got {dut.parity_error.value}"
    else:
        assert dut.parity_error.value == 1, f"Test failed: Got {dut.parity_error.value}" '''
    dut._log.info(f" ---------------------------------------------------------------------------------------------------------------------------")
    

async def drive_rx_error(dut,sel,range_value,data_in,data_wd,crc_width,poly):
    """Drive a byte of data to the DUT"""
    dut._log.info(f" INJECT ERROR AT RX")
    
    await RisingEdge(dut.clk)
    
    dut.data_in.value = data_in  # Assign a random byte (0-127)
    dut.sel.value  = sel
    await RisingEdge(dut.clk)
    data_in_bits = f'{data_in:0{range_value}b}'
    dut._log.info(f" data_in = {int(dut.data_in.value)}, sel = {dut.sel.value}")
    await RisingEdge(dut.clk)
    encoded_1 = int(dut.encoded_received_TX.value)
    dut.received_1.value = encoded_1
    await RisingEdge(dut.clk)
    error_corrected_1 = int(dut.error_corrected_1.value)
    error_detected_1 = int(dut.error_detected_1.value)
    if error_detected_1:
            assert error_corrected_1, "Error detected but not corrected!"
    dut._log.info(f" ecc_hamming_TX = {encoded_1}")
    #dut._log.info(f" data_out1 = {int(dut.uut_onebit_ecc1.data_out.value)}")
    await RisingEdge(dut.clk)
    dut.enable_crc_error.value = 1
    for i in range(range_value):
        dut.sel.value  = sel
        await RisingEdge(dut.clk)   
    await RisingEdge(dut.done)
    await FallingEdge(dut.clk) 
    #dut._log.info(f"  data_out_rx = {int(dut.data_out_rx.value)} ")
    calculated_crc = int(dut.crc_out.value)
    encoded_2 = int(dut.encoded_received_TX.value)
    #dut.received_crc.value = calculated_crc
    
    #await RisingEdge(dut.clk)
    dut.received_2.value = encoded_2
    received_2 = int(dut.received_2.value)
    random_bit_position = random.randint(0, data_wd - 1)
    received_2 ^= (1 << random_bit_position) 
    dut.received_2.value  = received_2
    dut._log.info(f" data_in = {int(dut.data_in.value)}, sel = {dut.sel.value}, data_out = {int(dut.data_out.value)}, done = {dut.done.value}")
    await FallingEdge(dut.clk)
    data_out_rx_temp = int(dut.data_out_rx_temp.value)
    dut._log.info(f" enable_crc_error = {dut.enable_crc_error.value} ")
    expected_crc = compute_expected_crc(data_out_rx_temp, data_wd, crc_width, poly)
    await FallingEdge(dut.clk)
    crc_error_detected = int(dut.crc_error_detected.value)
    #dut._log.info(f" check::calculated_crc = {calculated_crc}, expected_crc = {expected_crc}, crc_error_detected = {dut.crc_error_detected.value}")
    error_corrected_2 = int(dut.error_corrected_2.value)
    error_detected_2 = int(dut.error_detected_2.value)
    if error_detected_2:
        assert error_corrected_2, "Error detected but not corrected!"
    dut._log.info(f" AFTER RX RECIVED DATA FROM TX")
    dut._log.info(f" ecc_hamming_RX = {int(encoded_2)}, ecc_hamming_received_TX = {int(dut.received_2.value)}")
    dut._log.info(f" actual_crc = {calculated_crc}, expected_crc = {expected_crc}, actual_crc_error_detected = {crc_error_detected},expected_crc_error_detected = {int(calculated_crc != expected_crc )}")
    if calculated_crc == poly:
        assert calculated_crc == expected_crc, f"Test failed: calculated_crc =  {calculated_crc}, expected_crc {expected_crc}"
        assert crc_error_detected == 0, f"Test failed: crc_error_detected =  {crc_error_detected}"
    elif calculated_crc == 0:
        assert calculated_crc != expected_crc, f"Test failed: calculated_crc =  {calculated_crc}, expected_crc {expected_crc}"
        assert crc_error_detected == 0, f"Test failed: crc_error_detected =  {crc_error_detected}"
    else:
        assert calculated_crc != expected_crc, f"Test failed: calculated_crc =  {calculated_crc}, expected_crc {expected_crc}"
        assert crc_error_detected == 1, f"Test failed: crc_error_detected =  {crc_error_detected}"
         
    expected_data_out = dut.data_in.value
    dut._log.info(f" data_in = {int(dut.data_in.value)}, expected_data_out = {int(expected_data_out)}, data_out = {int(dut.data_out.value)}")

    assert int(dut.data_out.value) == expected_data_out, f"Test failed: Expected {expected_data_out}, got {int(dut.data_out.value)}"
    data_out = int(dut.data_out.value)
    data_out_bits = f'{data_out:0{range_value}b}'
    got_parity = {data_out_bits.count('1') % 2}
    expected_parity = {data_in_bits.count('1') % 2}
    '''
    if expected_parity == got_parity:
        assert dut.parity_error.value == 0, f"Test passed: Got {dut.parity_error.value}"
    else:
        assert dut.parity_error.value == 1, f"Test failed: Got {dut.parity_error.value}" '''

    dut._log.info(f" ---------------------------------------------------------------------------------------------------------------------------")

async def inject_parity_error(dut):
    """Simulate injecting a parity error into the communication process."""
    # Initialize DUT signals
    data_in = random.randint(0, 127)  # Generate random byte data
    range_value = 8  # Assuming 8 bits for a byte
    sel = 1          # Corresponding to the byte-level selection
    corrupted_parity = 0

    dut.sel.value = 0
    dut.data_in.value = 0

    # Reset the DUT
    await hrs_lb.reset_dut(dut.reset_n, duration_ns=25, active=False)

    # Drive the byte of data
    dut.data_in.value = data_in
    data_in_bits = f"{data_in:08b}"

    for _ in range(range_value):
        dut.sel.value = sel
        await RisingEdge(dut.clk)

    # Wait for the TX block to signal it's done
    await RisingEdge(dut.done)
    
    # Force corrupt the parity bit (simulate bit flip)
    #corrupted_parity = not dut.uut_tx_block.parity.value  # Invert the correct parity value
    if dut.parity.value == 1:
        corrupted_parity = 0
    else:
        corrupted_parity = 1

    dut._log.info(f"Original parity: {int(dut.parity.value)}, Injecting corrupted parity: {int(corrupted_parity)}")
    dut.parity.value = corrupted_parity

    # Wait for RX block to process the corrupted data
    await RisingEdge(dut.done)

    # Validate the output
    dut._log.info(f"SEL: {int(dut.sel.value)}, Data In: {int(dut.data_in.value)}, "
                  f"Data Out: {int(dut.data_out.value)}, Done: {int(dut.done.value)}, "
                  f"Parity Error: {int(dut.parity_error.value)}")

    # Expecting a parity error
    assert dut.parity_error.value == 1, f"Parity error not detected! Parity Error: {int(dut.parity_error.value)}"
    dut._log.info("Parity error successfully injected and detected.")

def compute_expected_crc(data, data_width, crc_width, poly):
    crc = 0  # Initialize the CRC register
    #print(f" data_in = {data}, data_wd = {data_width}, crc_width = {crc_width}, poly = {poly} ")
    for i in range(data_width - 1, -1, -1):  # Iterate through the data bits
        msb = (crc >> (crc_width - 1)) & 1  # Get the MSB of the current CRC
        data_bit = (data >> i) & 1  # Get the current data bit
        
        if msb ^ data_bit:  # If XOR of MSB and data bit is 1
            crc = ((crc << 1) ^ poly) & ((1 << crc_width) - 1)  # XOR with POLY
        else:
            crc = (crc << 1) & ((1 << crc_width) - 1)  # Just shift left
    
    return crc  # Return the computed CRC
