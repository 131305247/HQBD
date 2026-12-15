import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from cocotb.triggers import Timer


def reverse_bits(val, width):
    result = 0
    for i in range(width):
        if (val >> i) & 1:
            result |= 1 << (width - 1 - i)
    return result

@cocotb.test()
async def sanity_check(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)
    print("DUT is alive, test passes.")

@cocotb.test()
async def test_ecc_error_correction_flag(dut):
    """
    Test that whenever error_detected is 1, error_corrected is also 1 (assertion p_error_corrected).
    """
    # Start the clock
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Bring the design out of reset
    dut.rst.value = 1
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)

    # Put in a known data word
    test_data = 0xB  # Choose any value in range
    dut.data_in.value = test_data
    await RisingEdge(dut.clk)

    # Grab the ECC codeword output
    codeword = int(dut.encoded.value)

    # Flip one bit in codeword to simulate a single-bit error
    flip_bit = 0  # LSB for example
    corrupted_codeword = codeword ^ (1 << flip_bit)
    dut.received.value = corrupted_codeword   # <-- FIXED

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # Check: if error_detected, then error_corrected must be set
    if int(dut.error_detected.value) == 1:
        assert int(dut.error_corrected.value) == 1, (
            f"Assertion failed: error_detected=1 but error_corrected={int(dut.error_corrected.value)}"
        )
    else:
        # If error not detected, nothing to check for this assertion
        pass

@cocotb.test()
async def test_ecc_data_correct_no_error(dut):
    """
    Test that when encoded == received, data_out == ecc_data_out (assertion p_data_correct).
    """
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)

    width = int(dut.DATA_WIDTH.value)

    for test_data in [0x0, 0x1, 0xF, 0xA5, 0x5A]:
        dut.data_in.value = test_data
        await RisingEdge(dut.clk)

        encoded = int(dut.encoded.value)
        dut.received.value = encoded
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

        # Only compare the lower DATA_WIDTH bits (exclude parity)
        data_only = int(dut.data_out.value) & ((1 << width) - 1)
        ecc_data = int(dut.ecc_data_out.value)

        assert data_only == ecc_data, (
            f"Assertion failed: encoded==received, but data_out({bin(data_only)}) != ecc_data_out({bin(ecc_data)})"
        )

@cocotb.test()
async def test_ecc_error_flags_clear_when_no_error(dut):
    """
    Test that when encoded == received, both error_detected and error_corrected are 0 (assertion p_error_correct_check).
    """
    # Start the clock
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Apply reset
    dut.rst.value = 1
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)

    # Try a few patterns
    for test_data in [0x0, 0x1, 0x5, 0xA, 0xF]:
        dut.data_in.value = test_data
        await RisingEdge(dut.clk)

        encoded = int(dut.encoded.value)
        dut.received.value = encoded
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

        assert int(dut.error_detected.value) == 0, (
            f"Assertion failed: error_detected should be 0 when encoded==received for data_in=0x{int(test_data):x}"
        )
        assert int(dut.error_corrected.value) == 0, (
            f"Assertion failed: error_corrected should be 0 when encoded==received for data_in=0x{int(test_data):x}"
        )

@cocotb.test()
async def test_swizzling_sel_00_assertion_pass(dut):
    """
    Test the assertion for sel == 00: data_out must be reversed data_in, and data_out[DATA_WIDTH] is parity.
    """
    # No clock needed for pure combinational, but okay if you have one.
    width = int(dut.DATA_WIDTH.value) if hasattr(dut, "DATA_WIDTH") else 16  # Fallback

    # Try a few values for data_in
    test_vectors = [0x0, 0x1, 0xA5, 0xFFFF, 0x8001, 0x1234, 0x5555, 0xAAAA]
    for val in test_vectors:
        dut.data_in.value = val
        dut.sel.value = 0b00
        await Timer(1, unit="ns")  # let combinational logic settle

        expected_data = reverse_bits(val, width)
        expected_parity = bin(val).count("1") % 2

        dout = int(dut.data_out.value)
        data_bits = dout & ((1 << width) - 1)
        parity_bit = (dout >> width) & 0x1

        assert data_bits == expected_data, (
            f"sel=00: data_out reversed({hex(val)}) = {hex(data_bits)}, expected {hex(expected_data)}"
        )
        assert parity_bit == expected_parity, (
            f"sel=00: data_out parity({hex(val)}) = {parity_bit}, expected {expected_parity}"
        )

@cocotb.test()
async def test_swizzling_sel_01_assertion_pass(dut):
    """
    Test assertion for sel == 01: data_out lower half is reversed lower half, upper half is reversed upper half, and parity bit is correct.
    """
    width = int(dut.DATA_WIDTH.value) if hasattr(dut, "DATA_WIDTH") else 16

    test_vectors = [0x0, 0x1, 0xA5, 0xFFFF, 0x8001, 0x1234, 0x5555, 0xAAAA]
    for val in test_vectors:
        dut.data_in.value = val
        dut.sel.value = 0b01
        await Timer(1, unit="ns")  # let combinational logic settle

        half_width = width // 2
        lower_mask = (1 << half_width) - 1

        first_half = val & lower_mask
        second_half = (val >> half_width) & lower_mask

        reversed_first = reverse_bits(first_half, half_width)
        reversed_second = reverse_bits(second_half, half_width)

        expected_data = (reversed_second << half_width) | reversed_first
        expected_parity = bin(val).count("1") % 2

        dout = int(dut.data_out.value)
        data_bits = dout & ((1 << width) - 1)
        parity_bit = (dout >> width) & 0x1

        assert data_bits == expected_data, (
            f"sel=01: data_out for data_in {hex(val)} = {hex(data_bits)}, expected {hex(expected_data)}"
        )
        assert parity_bit == expected_parity, (
            f"sel=01: parity for data_in {hex(val)} = {parity_bit}, expected {expected_parity}"
        )

@cocotb.test()
async def test_swizzling_sel_10_assertion_pass(dut):
    """
    Test assertion for sel == 10: data_out is quarter-swizzled and parity is correct.
    """
    width = int(dut.DATA_WIDTH.value) if hasattr(dut, "DATA_WIDTH") else 16

    test_vectors = [0x0, 0x1, 0xA5, 0xFFFF, 0x8001, 0x1234, 0x5555, 0xAAAA]
    for val in test_vectors:
        dut.data_in.value = val
        dut.sel.value = 0b10
        await Timer(1, unit="ns")  # let combinational logic settle

        quarter = width // 4
        mask = (1 << quarter) - 1

        q1 = val & mask
        q2 = (val >> quarter) & mask
        q3 = (val >> (2 * quarter)) & mask
        q4 = (val >> (3 * quarter)) & mask

        reversed_q1 = reverse_bits(q1, quarter)
        reversed_q2 = reverse_bits(q2, quarter)
        reversed_q3 = reverse_bits(q3, quarter)
        reversed_q4 = reverse_bits(q4, quarter)

        expected_data = (
            (reversed_q4 << (3 * quarter)) |
            (reversed_q3 << (2 * quarter)) |
            (reversed_q2 << (1 * quarter)) |
            (reversed_q1 << 0)
        )
        expected_parity = bin(val).count("1") % 2

        dout = int(dut.data_out.value)
        data_bits = dout & ((1 << width) - 1)
        parity_bit = (dout >> width) & 0x1

        assert data_bits == expected_data, (
            f"sel=10: data_out for data_in {hex(val)} = {hex(data_bits)}, expected {hex(expected_data)}"
        )
        assert parity_bit == expected_parity, (
            f"sel=10: parity for data_in {hex(val)} = {parity_bit}, expected {expected_parity}"
        )

@cocotb.test()
async def test_swizzling_sel_11_assertion_pass(dut):
    """
    Test assertion for sel == 11: data_out is octal-swizzled and parity is correct.
    """
    width = int(dut.DATA_WIDTH.value) if hasattr(dut, "DATA_WIDTH") else 16
    eighth = width // 8

    test_vectors = [0x0, 0x1, 0xA5, 0xFFFF, 0x8001, 0x1234, 0x5555, 0xAAAA]
    for val in test_vectors:
        dut.data_in.value = val
        dut.sel.value = 0b11
        await Timer(1, unit="ns")

        # Extract 8 chunks as per RTL
        e1 = (val >> 0)             & ((1 << eighth) - 1)
        e2 = (val >> (1 * eighth))  & ((1 << eighth) - 1)
        e3 = (val >> (2 * eighth))  & ((1 << eighth) - 1)
        e4 = (val >> (3 * eighth))  & ((1 << eighth) - 1)
        e5 = (val >> (4 * eighth))  & ((1 << eighth) - 1)
        e6 = (val >> (5 * eighth))  & ((1 << eighth) - 1)
        e7 = (val >> (6 * eighth))  & ((1 << eighth) - 1)
        e8 = (val >> (7 * eighth))  & ((1 << eighth) - 1)

        expected_data = 0
        # e1 goes into lowest bits, e8 into MSB
        expected_data |= reverse_bits(e1, eighth) << (0 * eighth)
        expected_data |= reverse_bits(e2, eighth) << (1 * eighth)
        expected_data |= reverse_bits(e3, eighth) << (2 * eighth)
        expected_data |= reverse_bits(e4, eighth) << (3 * eighth)
        expected_data |= reverse_bits(e5, eighth) << (4 * eighth)
        expected_data |= reverse_bits(e6, eighth) << (5 * eighth)
        expected_data |= reverse_bits(e7, eighth) << (6 * eighth)
        expected_data |= reverse_bits(e8, eighth) << (7 * eighth)

        expected_parity = bin(val).count("1") % 2

        dout = int(dut.data_out.value)
        data_bits = dout & ((1 << width) - 1)
        parity_bit = (dout >> width) & 0x1

        assert data_bits == expected_data, (
            f"sel=11: data_out for data_in {hex(val)} = {hex(data_bits)}, expected {hex(expected_data)}"
        )
        assert parity_bit == expected_parity, (
            f"sel=11: parity for data_in {hex(val)} = {parity_bit}, expected {expected_parity}"
        )

@cocotb.test()
async def test_crc_reset_assertion_pass(dut):
    """
    Test that after asserting rst, crc_out is zero on next clk (reset_crc SVA).
    """
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Give a nonzero crc_out first (by stimulating with some input)
    dut.rst.value = 0
    dut.data_in.value = 0xABCD  
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # Now assert reset
    dut.rst.value = 1
    await RisingEdge(dut.clk)

    # Check on next clock edge
    assert int(dut.crc_out.value) == 0, (
        f"After reset, crc_out is {int(dut.crc_out.value)}, expected 0"
    )

    dut.rst.value = 0
    dut.data_in.value = 0x1234
    await RisingEdge(dut.clk)

@cocotb.test()
async def test_crc_data_width_assertion_pass(dut):
    """
    Test that data_in and crc_out always have the correct width (p_data_width assertion).
    """
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    # Deassert reset after one clock
    dut.rst.value = 1
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)

    # Check widths for a few clocks and random data
    for val in [0, 0x1, 0xAAAA, 0xFFFF]:
        dut.data_in.value = val
        await RisingEdge(dut.clk)

        # Check data_in width
        width_data_in = len(dut.data_in.value)
        expected_data_width = int(dut.DATA_WIDTH.value) if hasattr(dut, "DATA_WIDTH") else 16

        # Check crc_out width
        width_crc_out = len(dut.crc_out.value)
        expected_crc_width = int(dut.CRC_WIDTH.value) if hasattr(dut, "CRC_WIDTH") else 8

        assert width_data_in == expected_data_width, (
            f"data_in width is {width_data_in}, expected {expected_data_width}"
        )
        assert width_crc_out == expected_crc_width, (
            f"crc_out width is {width_crc_out}, expected {expected_crc_width}"
        )


