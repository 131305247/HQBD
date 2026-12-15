Complete the given partial System Verilog module `binary_to_bcd` to implement the Binary to BCD (Binary-Coded Decimal) Converter using the Double Dabble algorithm. Binary to BCD Converter translates an 8-bit binary input into a 12-bit BCD output using combinational logic. The BCD representation allows the binary input to be displayed in a decimal form that is more human-readable. This design uses the Double Dabble algorithm, which processes the binary input bit-by-bit and applies BCD corrections as necessary to ensure that each BCD digit remains within the range of 0 to 9.

**Functionality:**

  - A 20-bit internal register is used, with the binary input in the rightmost 8 bits ([7:0]) and 12 leading zeros ([19:8]) to process the BCD conversion
  - For each binary bit (from MSB to LSB), the register is shifted left by 1 bit. If any non-overlapping 4-bit BCD digit in the bit range [19:12] has a value of 5 or greater, 3 is added to keep it within the BCD range (0–9). After 8 iterations of 1-bit left shift and conditional addition by 3, the upper 12 bits of the shift register hold the BCD equivalent of the binary input.
  - The design is implemented as combinational logic to ensure an immediate output when the input changes.

The algorithm of the Binary to BCD to be followed in the RTL design is given below:

**Algorithm:**
   
1. Initialize the 20-bit register:
       - Set up a 20-bit register with the binary input in the rightmost 8 bits and the leftmost 12 bits initialized to zero (for the BCD result).
2. Process Each Bit of the Binary Input (from MSB to LSB):
       - The binary number is left-shifted once for each of its bits, with bits shifted out of the MSB of the binary number and into the LSB of the accumulating BCD number.
       - Before every shift, all BCD digits are examined, and 3 is added to any BCD digit that is currently 5 or greater.
3. Return the Final BCD Result:
       - The leftmost 12 bits of the 20-bit register ([19:8]) now contain the BCD equivalent of the binary input, representing each decimal digit in 4-bit BCD format.

### Example Computation
Assume we want to convert `binary_in` = 255 (binary 1111 1111) into BCD.

**Initialization:**
  - **Binary Input:** binary_in = 1111 1111
  - **shift_reg** 0000 0000 0000 1111 1111 (20 bits with 12 leading zeros for the BCD result)

**Iteration 1:**
  - **shift_reg (before left shift):** 0000 0000 0000 1111 1111
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0000 0000 0001 1111 1110
  - **Adjustment:** Check each BCD digit.
    - None of the BCD digits (0000, 0000, 0001) are 5 or greater, so no adjustment is needed.
  - **shift_reg (after iteration):** 0000 0000 0001 1111 1110

**Iteration 2 :**
  - **shift_reg (before shift):** 0000 0000 0001  1111 1110
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0000 0000 0011  1111 1100
  - **Adjustment:** Check each BCD digit.
    - None of the BCD digits (0000, 0000, 0011) are 5 or greater, so no adjustment is needed.
  - **shift_reg (after iteration):** 0000 0000 0011 11111 1100

**Iteration 3 :**
  - **shift_reg (before shift):** 0000 0000 0011 11111 1100
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0000 0000 0111 1111 1000
  - **Adjustment:** The third BCD digit (0111) is 7, which is greater than 5, so add 3 to this digit:
    - **After Adjustment:** 0000 0000 1010 1111 1000
  - **shift_reg (after iteration):** 0000 0000 1010 1111 1000

**Iteration 4 :**
  - **shift_reg (before shift):** 0000 0000  1010 1111 1000
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0000 0001 0101 1111 0000
  - **Adjustment:** The third BCD digit (0101) is 5, so add 3 to this digit
    - **After Adjustment:** 0000 0001 1000 1111 0000
  - **shift_reg (after iteration):** 0000 0001 1000 1111 0000

**Iteration 5 :**
  - **shift_reg (before shift):** 0000 0001 1000 1111 0000
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0000 0011 0001 1110 0000
  - **Adjustment:**Check each BCD digit
  -  None of the BCD digits (0000, 0011, 0001) are 5 or greater, so no adjustment is needed.
  - **shift_reg (after iteration):** 0000 0011 0001 1110 0000

**Iteration 6:**
  - **shift_reg (before shift):** 0000 0011 0001 1110 0000
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0000 0110 0011 1100 0000
  - **Adjustment:** The second BCD digit (0110) is 6, which is greater than 5, so add 3 to this digit
    - **After Adjustment:** 0000 1001 0011 1100 0000
  - **shift_reg (after iteration)**: 0000 1001 0011 1100 0000

**Iteration 7 :**
  - **shift_reg (before shift):** 0000 1001 0011 1100 0000
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0001 0010 0111 1000 0000
  - **Adjustment:** The third BCD digit (0111) is 7, which is greater than 5, so add 3 to this digit
    - **After Adjustment:** 0001 0010 1010 1000 0000
  - **shift_reg (after iteration):** 0001 0010 1010 1000 0000

**Iteration 8 :**
  - **shift_reg (before shift):** 0001 0010 1010 1000 0000
  - **Shift:** Left shift the entire register by 1 bit.
    - **After Shift:** 0010 0101 0101 0000 0000
  - **shift_reg (after iteration):** 0010 0101 0101 0000 0000

**Final Step:**
  - After all bits of the binary input have been processed, the leftmost 12 bits of the shift_reg i.e. shift_reg[19:8] hold the BCD result.
  - **Final BCD Output:** 0010 0101 0101, representing the decimal number 255.

 
```verilog
    module binary_to_bcd (
        input logic [7:0] binary_in,  // 8-bit binary input
        output logic [11:0] bcd_out   // 12-bit BCD output (3 digits)
        );

    // Intermediate shift register to hold binary and BCD values
    logic [19:0] shift_reg;  // 20-bit register: 12 for BCD and 8 for binary input
    integer I;

    always_comb begin
    // Step 1: Initialize the shift register
    shift_reg = {12'd0, binary_in}; 

    // Insert code here for Double Dabble algorithm
       
    bcd_out = shift_reg[19:8];

    endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
