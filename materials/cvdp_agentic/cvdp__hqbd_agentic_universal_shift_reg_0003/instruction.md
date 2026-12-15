You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
  - **Find current working directory** by using:
    - `pwd`

Your task is to modify the existing RTL design based on the provided specifications to improve Quality of Results (QoR) such as timing, area, or power efficiency. Ensure the modifications are verified against the provided testbench and meet the updated specifications.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Modify the `universal_shift_register` module to expand its functionality by incorporating additional shift and bitwise operation capabilities while retaining its original functionality (including hold, shift, rotate, and parallel load operations). The module should now support arithmetic shifts, bitwise logical operations (AND, OR, XOR, XNOR), bit reversal, bitwise inversion, parity checking, zero detection, and overflow indication for shifts and rotations.
## Added/Modified  Inputs

- **[1:0] bitwise_op**: 2-bit input signal selects the bitwise logical operation.
- **en**: 1-bit Enable signal controls the register operation explicitly.
- **[2:0] op_sel**: Expanded from the previous 2-bit mode_sel to a 3-bit selector supporting additional modes:
     - 000: Hold (retain current value)
     - 001: Logical Shift (shift bits in/out)
     - 010: Rotate (rotate bits within the register)
     - 011: Parallel Load (load from input)
     - 100: Arithmetic Shift (shift with sign bit handling)
     - 101: Bitwise Logical Operations (AND, OR, XOR, XNOR)
     - 110: Bit Reversal (reverse bit order)
     - 111: Bitwise Inversion (invert all bits)

## Added/Modified Outputs:
- **Overflow**: 1-bit output that captures and outputs the bit shifted or rotated out during shift and rotate operations.
- **parity_out**: 1-bit output that computes and outputs the XOR of all bits in the register (parity checking).
- **zero_flag**: 1-bit output indicates when the register content is zero.
- **msb_out**: 1-bit direct output of the most significant bit of the register.
- **lsb_out**: 1-bit direct output of the least significant bit of the register.

## Design Modifications

### Expanded Operation Modes:

1. **Hold (000)**: Retains the current value in the register.
2. **Logical Shift (001)**: 
   - Right/Left shift controlled by `shift_dir`, using `serial_in` as input.
   - Overflow captures shifted-out bit.
3. **Rotate (010)**:
   - Right/Left rotate controlled by `shift_dir`.
   - Overflow captures rotated bit.
4. **Parallel Load (011)**: 
   - Loads the register directly from `parallel_in`.
5. **Arithmetic Shift (100)**:
   - Arithmetic shift right retains MSB.
   - Arithmetic shift left shifts in 0.
   - Overflow captures shifted-out bit.
6. **Bitwise Logical Operations (101)**:
   - Performs AND, OR, XOR, XNOR selected by `bitwise_op` against `parallel_in`.
7. **Bit Reversal (110)**:
   - Reverses the bit order of the register content.
8. **Bitwise Inversion (111)**:
   - Inverts all bits in the register.

### Behavioral Changes:
- The module behavior is expanded to include arithmetic shifts and bitwise logical operations while maintaining previous behaviors for existing operations.
- Overflow bit handling is clearly defined during shifts and rotations.
- Parity checking and zero detection provide additional status indicators based on the current register content.
- MSB (msb_out) provides the direct output of the register's most significant bit.
- LSB (lsb_out) provides the direct output of the register's least significant bit.
## Example Usage:

1. **Arithmetic Shift Left**:
   - `op_sel = 100`, `shift_dir = 1` (left), register shifts left logically, shifting in 0 from the right, capturing overflow bit from MSB.
   
2. **Bitwise XOR Operation**:
   - `op_sel = 101`, `bitwise_op = 10` (XOR), performs XOR between current register content and `parallel_in`.

3. **Bit Reversal**:
   - `op_sel = 110`, reverses the bit order of the current register content.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
