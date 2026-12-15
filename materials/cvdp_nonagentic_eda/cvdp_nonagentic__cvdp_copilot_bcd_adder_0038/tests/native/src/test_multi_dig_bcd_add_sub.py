import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, ReadOnly , Timer

import harness_library as hrs_lb
import random

def int_to_bcd(value, N):

    bcd = 0
    for i in range(N):
        digit = value % 10
        value = value // 10
        bcd |= (digit << (4 * i))
    return bcd

def bcd_to_str(bcd, N):

    digits = []
    for i in reversed(range(N)):
        digit = (bcd >> (4 * i)) & 0xF
        digits.append(str(digit))
    return ''.join(digits)

@cocotb.test()
async def test_multi_digit_bcd_add_sub(dut):

    # Initialize the DUT signals
    dut.A.value = 0
    dut.B.value = 0
    dut.add_sub.value = 0
    # Determine the number of digits (N) from the width of input A
    N = len(dut.A.value) // 4
    max_value = 10 ** N
    for _ in range(100):  

        # Generate random integers within the range of N-digit numbers
        A_int = random.randint(0, max_value - 1)
        B_int = random.randint(0, max_value - 1)
        add_sub = random.randint(0, 1)  # 1 for addition, 0 for subtraction

        # Convert integers to BCD representation
        A_bcd = int_to_bcd(A_int, N)
        B_bcd = int_to_bcd(B_int, N)

        # Assign values to DUT
        dut.A.value = A_bcd
        dut.B.value = B_bcd
        dut.add_sub.value = add_sub

        # Wait for the combinational logic to settle
        await Timer(1, unit='ns')

        # Read outputs
        result_bcd = int(dut.result.value)
        carry_borrow = int(dut.carry_borrow.value)

        # Compute expected result
        if add_sub == 1:
            # Addition
            expected_result_int = A_int + B_int
            expected_carry_out = 1 if expected_result_int >= max_value else 0
            expected_result_int = expected_result_int % max_value
        else:
            # Subtraction
            expected_result_int = A_int - B_int
            if expected_result_int < 0:
                expected_result_int += max_value
                expected_carry_out = 0
            else:
                expected_carry_out = 1

        # Convert expected result to BCD
        expected_result_bcd = int_to_bcd(expected_result_int, N)

        # Compare DUT outputs with expected values
        if result_bcd != expected_result_bcd or carry_borrow != expected_carry_out:
            A_str = bcd_to_str(A_bcd, N)
            B_str = bcd_to_str(B_bcd, N)
            result_str = bcd_to_str(result_bcd, N)
            expected_str = bcd_to_str(expected_result_bcd, N)
            operation = 'Addition' if add_sub else 'Subtraction'
            error_msg = (f"Test failed for A={A_str}, B={B_str}, Operation={operation}.\n"
                         f"Expected result={expected_str}, carry_out={expected_carry_out}, "
                         f"Got result={result_str}, carry_out={carry_borrow}")
            raise AssertionError(error_msg)
        else:
            if add_sub:
                # Addition
                dut._log.info(f"Addition: A={bcd_to_str(A_bcd, N)}, B={bcd_to_str(B_bcd, N)}, "
                              f"Result={bcd_to_str(result_bcd, N)}, Carry_Out={carry_borrow}")
            else:
                # Subtraction
                dut._log.info(f"Subtraction: A={bcd_to_str(A_bcd, N)}, B={bcd_to_str(B_bcd, N)}, "
                              f"Result={bcd_to_str(result_bcd, N)}, Borrow_Out={carry_borrow}")

        # Wait before next iteration
        await Timer(1, unit='ns')