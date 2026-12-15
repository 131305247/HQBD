Can you add immediate assertions in the RTL design of the `binary_to_gray` module to ensure its correct functionality during simulation? The assertions should validate the correctness of the Binary to Gray code conversion, ensuring that the Gray code output (`gray_out`) follows the expected XOR-based transformation rules and maintains one-bit change property between successive binary inputs.

___
Key Assertions
**1. Correct Gray Code Conversion**
  - **Condition:**
    - Each bit of the Gray code output should follow the rule:
                                   `G[i]=B[i+1] XOR B[i]`
     where the most significant bit (MSB) remains unchanged:
                              `G[WIDTH−1]=B[WIDTH−1]`
    - If the computed `gray_out` does not match the expected value, the assertion should trigger an error message that includes:
      - Binary input (`binary_in`).
      - Faulty Gray code output (`gray_out`).
      - Expected correct Gray code value.

  - **Assertion Implementation:**
    - Verify that the generated Gray code follows the `XOR` transformation for all bits.
    - Ensure the `MSB` remains the same as the binary input's `MSB`.
 
  - **Error Message:**
    - The assertion should display the actual and expected values to aid debugging.

___
### Implementation Requirements

  **1. Placement**
   - Assertions must be placed inside the RTL module (`binary_to_gray`) to validate real-time behavior during simulation.

  **2. Immediate Assertions**
   - Use `assert()` inside an always block for real-time validation of Gray code conversion logic.

  **3. Failure Handling**
   - If an assertion fails, the simulation should:
   - Display debug information (`$display`).
   - Identify the incorrect transformation and indicate the expected behavior.

___
### Interface: 
  **PARAMETER**
   - `WIDTH`: Define the bit width of the input(Default: 6)

  **INPUT**
   - `binary_in[5:0]`: A 6-bit binary input value to be converted into Gray code.
  
  **OUTPUT**
   - `gray_out[5:0]`: A 6-bit Gray code output derived from the binary input.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
