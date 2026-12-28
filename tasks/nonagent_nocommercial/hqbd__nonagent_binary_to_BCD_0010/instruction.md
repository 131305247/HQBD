Enhance the existing binary-to-BCD converter RTL module `binary_to_bcd` by adding support for both binary-to-BCD and BCD-to-binary conversions. Keep the Double Dabble algorithm for the binary-to-BCD functionality. In the modified module `binary_bcd_converter_twoway`, introduce an 1-bit input `switch` to select the conversion mode with HIGH representing binary-to-BCD and LOW indicating BCD-to-binary conversions.

The following interface signals are to be added in the modified RTL code.

**Parameters**
- `BCD_DIGITS`: Number of BCD digits for deciding the BCD input `bcd_in` and BCD output `bcd_out`. Minimum value is 1 and the default value is 3.
- `INPUT_WIDTH`: Width of the binary bits for deciding binary input `binary_in` and binary output `binary_out`. The default value is 9.

**Input**
- `bcd_in [(BCD_DIGITS*4)-1:0]`: BCD value which has to be converted into a binary value
- `binary_in[INPUT_WIDTH-1:0]` : Binary input value which has to be converted into a BCD value

**Output**
- `binary_out [INPUT_WIDTH-1:0]`: Binary output value after conversion
- `bcd_out [(BCD_DIGITS*4)-1:0]` : BCD output value after conversion

### BCD-to-Binary Conversion Logic

BCD-to-binary conversion involves taking a BCD input (Binary-Coded Decimal) and producing its decimal equivalent in binary form. The logic iteratively processes each 4-bit BCD digit, multiplies the accumulated binary value by 10, and adds the digit to build the final result. The design should follow combinational logic.

**1. Initialization:**
  - Initialize `binary_out` as 0

**2. Iterate Over BCD Digits:**
  - Loop through the `bcd_in` from the most significant digit (MSD) to the least significant digit (LSD). A BCD digit has a 4-bit value.
  - For every non-overlapping 4-bit BCD digit from MSB, perform the following:
    - `binary_out` = (`binary_out` * 1010<sub>2</sub>) + `bcd_in[(i*4):((i*4)+4)]`

**3. Final Result:**
  - Once all 4-bit digits are processed, `binary_out` contains the decimal equivalent of the BCD input, represented in binary.
 
### Constraints
- Either BCD to binary conversion or Binary to BCD conversion can only happen based on the `switch` value at a time. Updation of the input will affect only the corresponding output 
- Parameters have to be chosen carefully for proper output

### Example

`BCD_DIGIT` = 3
`SWITCH` = 0
`bcd_in` = 0010 0101 0111

 **Steps:**
  1. Initialization:
     - `binary_out` = 0.
  2. Process MSD of `bcd_in` (0010 = 2):
     - `binary_out` = (0 × 1010) + 0010 = 0010
  3. Process Middle Digit of `bcd_in` (0101 = 5):
     - `binary_out` = (0010 × 1010) + 0101 = 11001
  4. Process LSD of `bcd_in` (0111 = 7):
     - `binary_out` = (11001 × 1010) + 0111 = 1_0000_0001.
  5. Final Output:
      - `binary_out`: 1_0000_0001 (Decimal 257 in binary).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
