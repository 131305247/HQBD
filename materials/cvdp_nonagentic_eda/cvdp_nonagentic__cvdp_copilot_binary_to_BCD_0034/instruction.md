Can you add immediate assertions in the RTL design of the `binary_to_bcd` module to ensure its correct functionality during simulation? The assertions should cover the key aspects of the Double Dabble algorithm, ensuring that the output (`bcd_out`) remains within valid bounds (each 4-bit BCD digit should be between `0 to 9`) after the binary-to-BCD conversion process.
___
### Key Assertions
##
**1. BCD Output Validity**
  - Condition:
    - Each 4-bit BCD digit must be within the valid decimal range (`0–9`).
    - If any BCD digit exceeds `1001`, the assertion should trigger an error message that includes:
      - Binary input (`binary_in`).
      - Faulty BCD output (`bcd_out`).
  -  Assertion Implementation:
     - Check each BCD digit (hundreds, tens, ones):
      - `bcd_out[11:8]` (Hundreds)
      - `bcd_out[7:4]` (Tens)
      - `bcd_out[3:0]` (Ones)
  - Error Message:
    - The display message of actual value of result.

___
### Implementation Requirements
**1. Placement**
  - Assertions must be placed inside the RTL module (`binary_to_bcd`) to check for violations at runtime.

**2. Immediate Assertions**
  - Use `assert()` inside `always` for real-time verification of the BCD conversion.

**3. Failure Handling**
  - If an assertion fails, the simulation should:
    - Display debug information (`$display`).

___
### Interface
##
**INPUT**
  - `binary_in[7:0]`: A 8-bit Binary input value to be converted into BCD.

**OUTPUT**
  - `bcd_out[11:0]`: A 3-digit BCD output converted from binary input, each digit represented by 4 bits.
___

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
