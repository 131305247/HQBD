import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from collections import deque
import random

# Special character code values
K28d0 = "00011100"
K28d1 = "00111100"
K28d2 = "01011100"
K28d3 = "01111100"
K28d4 = "10011100"
K28d5 = "10111100"
K28d6 = "11011100"
K28d7 = "11111100"
K23d7 = "11110111"
K27d7 = "11111011"
K29d7 = "11111101"
K30d7 = "11111110"

async def initialize_dut(dut):
    """Initialize the DUT and start the clock."""
    dut.reset_in.value = 1
    dut.control_in.value = 0
    dut.encoder_in.value = 0

    clock = Clock(dut.clk_in, 50, unit="ns")
    cocotb.start_soon(clock.start())

    await RisingEdge(dut.clk_in)
    await RisingEdge(dut.clk_in)

    dut.reset_in.value = 0

async def check_output(dut, expected_value, expected_disparity, input_value):
    """Check the output of the DUT against the expected value."""
    print(f"Expected: {hex(int(expected_value, 2)):>6}, Got: {hex(int(str(dut.encoder_out.value), 2)):>6}, Input: {hex(int(input_value, 2)):>6}")
    assert str(dut.encoder_out.value) == expected_value, f"Expected {expected_value}, got {str(dut.encoder_out.value)}"
    assert dut.disparity_out.value == expected_disparity, f"Expected disparity {expected_disparity}, got {dut.disparity_out.value}"

def calculate_expected_value(control_symbol, rd):
    """Calculate the expected value based on the control symbol and running disparity."""
    if control_symbol == K28d0:
        return "0011110100" if rd == -1 else "1100001011"
    elif control_symbol == K28d1:
        return "0011111001" if rd == -1 else "1100000110"
    elif control_symbol == K28d2:
        return "0011110101" if rd == -1 else "1100001010"
    elif control_symbol == K28d3:
        return "0011110011" if rd == -1 else "1100001100"
    elif control_symbol == K28d4:
        return "0011110010" if rd == -1 else "1100001101"
    elif control_symbol == K28d5:
        return "0011111010" if rd == -1 else "1100000101"
    elif control_symbol == K28d6:
        return "0011110110" if rd == -1 else "1100001001"
    elif control_symbol == K28d7:
        return "0011111000" if rd == -1 else "1100000111"
    elif control_symbol == K23d7:
        return "1110101000" if rd == -1 else "0001010111"
    elif control_symbol == K27d7:
        return "1101101000" if rd == -1 else "0010010111"
    elif control_symbol == K29d7:
        return "1011101000" if rd == -1 else "0100010111"
    elif control_symbol == K30d7:
        return "0111101000" if rd == -1 else "1000010111"
    else:
        return "0000000000"


def calculate_expected_rd(codeword):
    #Calculate the expected running disparity (RD) for a given 10-bit codeword.
    
    # Hardcoded values from the table
    rd_0_table = {
        "0011110100": 0, "0011111001": 0, "0011110101": 0, "0011110011": 0,
        "0011110010": 0, "0011111010": 0, "0011110110": 0, "0011111000": 0,
        "1110101000": 0, "1101101000": 0, "1011101000": 0, "0111101000": 0
    }
    rd_1_table = {
        "1100001011": 1, "1100000110": 1, "1100001010": 1, "1100001100": 1,
        "1100001101": 1, "1100000101": 1, "1100001001": 1, "1100000111": 1,
        "0001010111": 1, "0010010111": 1, "0100010111": 1, "1000010111": 1
    }
    
    # Check if the codeword exists in either of the tables
    if codeword in rd_0_table:
        return rd_0_table[codeword]  # RD = 0
    elif codeword in rd_1_table:
        return rd_1_table[codeword]  # RD = 1
    else:
        return 0  # Default to RD=0 if no match is found


@cocotb.test()
async def test_encoder_8b10b_reset(dut):
    """Test sending any random control symbol continuously out of 12 symbols and reset HIGH."""
    await initialize_dut(dut)

    control_symbols = [K28d0, K28d1, K28d2, K28d3, K28d4, K28d5, K28d6, K28d7, K23d7, K27d7, K29d7, K30d7]
    rd = -1  # Initial running disparity

    # Queue to store previous ebi values
    ebi_queue = deque([0, 0], maxlen=2)

    for _ in range(10):  # Adjust the range as needed
        random_symbol = random.choice(control_symbols)
        dut.control_in.value = 1
        dut.encoder_in.value = int(random_symbol, 2)
        await RisingEdge(dut.clk_in)

        # Store the current ebi value in the queue
        ebi_queue.append(dut.encoder_in.value)

        ebi_binstr = f"{int(ebi_queue[0]):08b}"  # Use the delayed ebi value
        if dut.disparity_out.value == 1:
            rd = 1
        else:
            rd = -1
                
    dut.reset_in.value = 1
    await RisingEdge(dut.clk_in)
    await RisingEdge(dut.clk_in)
    expected_value = "0000000000"
    expected_disparity = calculate_expected_rd(expected_value)
    await check_output(dut, expected_value, expected_disparity, str(dut.encoder_in.value))

    await RisingEdge(dut.clk_in)

@cocotb.test()
async def test_continuous_control_symbol(dut):
    await initialize_dut(dut)

    # Initialize signals for TestBench control functions
    kcounter = 0
    dcounter = 0
    tks = 1
    dk = 0
    rd = -1  # Initial running disparity

    # Queue to store previous ebi values
    ebi_queue = deque([0, 0], maxlen=2)

    # List to store KXX values
    k_values = [
        int(K28d0, 2), int(K28d1, 2), int(K28d2, 2), int(K28d3, 2),
        int(K28d4, 2), int(K28d5, 2), int(K28d6, 2), int(K28d7, 2),
        int(K23d7, 2), int(K27d7, 2), int(K29d7, 2), int(K30d7, 2)
    ]

    # Test loop
    for _ in range(28):  # Adjust the range as needed

        # Update control signals
        dk = tks
        dut.control_in.value = dk

        if tks:  # Output K characters
            dcounter = 0
            case_value = kcounter % 12
            dut.encoder_in.value = k_values[case_value]
        else:  # Output D values
            dcounter += 1
            dut.encoder_in.value = dcounter
            if dcounter == 255:
                tks = 1  # Repeat K portion
                kcounter = 0  # Reset K counter

        # Store the current ebi value in the queue
        ebi_queue.append(dut.encoder_in.value)

        ebi_binstr = f"{int(ebi_queue[0]):08b}"  # Use the delayed ebi value
        
        if tks:
            # Control characters
            expected_value = calculate_expected_value(ebi_binstr, rd)
            expected_disparity = calculate_expected_rd(str(dut.encoder_out.value))
        else:
            # Data characters
            high_nibble = ebi_binstr[:5]
            low_nibble = ebi_binstr[5:]
            expected_value = high_encoded + low_encoded

        await check_output(dut, expected_value, expected_disparity, ebi_binstr)
        await RisingEdge(dut.clk_in)
        if dut.disparity_out.value == 1:
           rd = 1
        else:
           rd = -1

        kcounter += 1
    await Timer(100, unit="ns")

@cocotb.test()
async def test_initial_default_output(dut):
    """Test initial default output if no input/control input is given."""
    await initialize_dut(dut)

    dut.control_in.value = 0
    dut.encoder_in.value = 0
    await RisingEdge(dut.clk_in)
    expected_value = "0000000000"
    expected_disparity = calculate_expected_rd(str(dut.encoder_out.value))
    await check_output(dut, expected_value, expected_disparity, str(dut.encoder_in.value))

@cocotb.test()
async def test_random_control_symbol(dut):
    """Test sending any random control symbol continuously out of 12 symbols."""
    await initialize_dut(dut)

    control_symbols = [K28d0, K28d1, K28d2, K28d3, K28d4, K28d5, K28d6, K28d7, K23d7, K27d7, K29d7, K30d7]
    rd = -1  # Initial running disparity

    # Queue to store previous ebi values
    ebi_queue = deque([0, 0], maxlen=2)

    for _ in range(10):  # Adjust the range as needed
        random_symbol = random.choice(control_symbols)
        dut.control_in.value = 1
        dut.encoder_in.value = int(random_symbol, 2)
        await RisingEdge(dut.clk_in)

        # Store the current ebi value in the queue
        ebi_queue.append(dut.encoder_in.value)

        ebi_binstr = f"{int(ebi_queue[0]):08b}"  # Use the delayed ebi value
        if dut.disparity_out.value == 1:
            rd = 1
        else:
            rd = -1
        # Calculate the expected value based on the control symbol and running disparity
        expected_value = calculate_expected_value(ebi_binstr, rd)
        expected_disparity = calculate_expected_rd(str(dut.encoder_out.value))
        await check_output(dut, expected_value, expected_disparity, str(dut.encoder_in.value))
        
@cocotb.test()
async def test_same_control_symbol(dut):
    """Test sending any random control symbol continuously out of 12 symbols."""
    await initialize_dut(dut)

    control_symbols = [K28d6]
    rd = -1  # Initial running disparity

    # Queue to store previous ebi values
    ebi_queue = deque([0, 0], maxlen=2)

    for _ in range(20):  # Adjust the range as needed
        random_symbol = random.choice(control_symbols)
        dut.control_in.value = 1
        dut.encoder_in.value = int(random_symbol, 2)
        await RisingEdge(dut.clk_in)

        # Store the current ebi value in the queue
        ebi_queue.append(dut.encoder_in.value)

        ebi_binstr = f"{int(ebi_queue[0]):08b}"  # Use the delayed ebi value
        if dut.disparity_out.value == 1:
            rd = 1
        else:
            rd = -1
        # Calculate the expected value based on the control symbol and running disparity
        expected_value = calculate_expected_value(ebi_binstr, rd)
        expected_disparity = calculate_expected_rd(str(dut.encoder_out.value))
        await check_output(dut, expected_value, expected_disparity, str(dut.encoder_in.value))


@cocotb.test()
async def test_random_invalid_control_input(dut):
    """Test sending any 8-bit input other than 12 control symbols."""
    await initialize_dut(dut)

    control_symbols = [K28d0, K28d1, K28d2, K28d3, K28d4, K28d5, K28d6, K28d7, K23d7, K27d7, K29d7, K30d7]
    rd = -1  # Initial running disparity

    for _ in range(10):  # Adjust the range as needed
        random_data = random.randint(0, 255)
        while f"{random_data:08b}" in control_symbols:
            random_data = random.randint(0, 255)
        dut.control_in.value = 0
        dut.encoder_in.value = random_data
        await RisingEdge(dut.clk_in)
        expected_value = "0000000000"  # Example for data characters
        expected_disparity = calculate_expected_rd(str(dut.encoder_out.value))
        await check_output(dut, expected_value, expected_disparity, f"{random_data:08b}")

        if dut.disparity_out.value == 1:
            rd = 1
        else:
            rd = -1

    await Timer(100, unit="ns")

@cocotb.test()
async def test_rtl_continuous_control_symbol_encoding(dut):
    """Test continuous input encoding issue for specific control inputs (K28d7, K28d6)."""
    await initialize_dut(dut)

    control_symbols = [K28d7, K28d6]
    rd = -1  # Initial running disparity

    ebi_queue = deque([0, 0], maxlen=2)

    for symbol in control_symbols:
        cycle_count = 10 if symbol == K28d7 else 11  # K28d7 for 4 cycles, K28d6 for 5 cycles
        for _ in range(cycle_count):  # Send each symbol for the specified number of clock cycles
            dut.control_in.value = 1  # Assert control input
            dut.encoder_in.value = int(symbol, 2)  # Set the control symbol
            await RisingEdge(dut.clk_in)

            ebi_queue.append(dut.encoder_in.value)

            ebi_binstr = f"{int(ebi_queue[0]):08b}"
            if dut.disparity_out.value == 1:
                rd = 1
            else:
                rd = -1

            expected_value = calculate_expected_value(ebi_binstr, rd)
            expected_disparity = calculate_expected_rd(str(dut.encoder_out.value))

            await check_output(dut, expected_value, expected_disparity, str(dut.encoder_in.value))
