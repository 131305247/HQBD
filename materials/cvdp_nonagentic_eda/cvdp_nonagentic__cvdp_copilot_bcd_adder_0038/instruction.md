Can you add an immediate assertion in the RTL design of the `multi_digit_bcd_add_sub` module to verify the correctness of the BCD addition and subtraction outputs? The assertion should check the following conditions:

## 1. Valid BCD Result:
Ensure that each digit in the result remains within the valid BCD range (0–9). If any digit exceeds 9, the assertion should trigger an error.

## 2. Carry/Borrow Behavior:
- **Addition:** The carry-out (`carry_borrow`) should correctly reflect the propagated carry from the final digit.
- **Subtraction:** The borrow-out (`carry_borrow`) should either be asserted correctly or the result should not be zero, preventing an invalid subtraction case.

## 3. Valid Parameter N:
Ensure that the parameter `N` (number of BCD digits) is always greater than zero.

Additionally, the design uses a register check_done to delay the assertions until all inputs (a and b) have stabilized. The check_done register is set to 1'b1 whenever inputs are updated, ensuring that the assertions are evaluated only after input stabilization. This mechanism prevents false assertion failures during transitional states of the inputs.

The assertion should use System Verilog constructs and display appropriate error messages if any of the above conditions are violated.

## Interface

### Module Name:
The module must be named `multi_digit_bcd_add_sub`.

### Parameters:
- **N**: Defines the number of BCD digits to process, with a default value of 4. This must be a positive integer greater than or equal to 1.

### Inputs:
- `[4*N-1:0] A`: N-digit Binary-Coded Decimal (BCD) input, with each digit represented as a 4-bit binary value
- `[4*N-1:0] B`: N-digit Binary-Coded Decimal (BCD) input, with each digit represented as a 4-bit binary value
- `add_sub`: Operation selection signal. A high signal (1) selects addition, and a low signal (0) selects subtraction.
  
### Outputs:
- `[4*N-1:0] result`: N-digit Binary-Coded Decimal (BCD) result of the operation, each digit represented as a 4-bit binary value
- `carry_borrow`: Indicates a carry-out from addition or a borrow-out from subtraction.
     - For addition (add_sub = 1), carry_borrow is high when there is a carry-out from the most significant digit, otherwise remains low
     - For subtraction (add_sub = 0), carry_borrow is high when no borrow is required (i.e., when A ≥ B), and low when a borrow is required (i.e., when A < B).

The assertion should be integrated into the RTL design to verify these constraints during simulation and trigger error messages when violations occur.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
