Complete the given partial parameterized System Verilog module `gray_to_binary` to implement the Gray to Binary Converter that translates a binary-reflected Gray code input into its equivalent binary output. It must present debugging capabilities and output validity checks, making it robust for various applications. The design uses combinational logic and is fully parameterized for bit-width (`WIDTH`) and debug functionality (`DEBUG_MODE`).

### Design Specification
## 
**Parameters**
  - `WIDTH`:
    - Specifies the number of bits in the Gray code and binary output.
    - Allows the module to handle Gray codes of varying sizes. Default = 4
  - `DEBUG_MODE`:
    - Enables or disables debug-specific computations. (values allowed `0` and `1`)
      - `DEBUG_MODE = 1`: Activates diagnostic outputs, including debug masks.
      - `DEBUG_MODE = 0`: Streamlines the design by bypassing debug-specific logic.

### Functionality
## 
  1. **Inputs and Outputs:**
     - Gray Input (`gray_in`): Binary-reflected Gray code input.
     - Binary Output (`binary_out`): Equivalent binary representation of the input Gray code.
     - Debug Mask (`debug_mask`): Provides diagnostic information when debug mode is enabled.
     - Parity (`parity`): Indicates the even parity of the binary output (0 = even, 1 = odd).
     - Valid (`valid`): Indicates when the computation of the binary output is complete and valid.

  2. **Processing Stages:**
     - Stage 1: Intermediate Binary Computation:
       - Processes the input Gray code to compute the intermediate binary result.
     - Stage 2: Debugging and Masking:
       - Applies diagnostic masking if debug mode is enabled.
     - Stage 3: Final Outputs:
       - Computes the final binary output, parity, and validity signals.
 
### Algorithm
##
1. **Intermediate Binary Computation:**

    - Start with the most significant bit (MSB) of the binary output, directly derived from the MSB of the Gray code input.
    - For each subsequent bit, calculate the binary output by performing a cascading XOR operation between the previous binary bit and the current Gray code bit.
2. **Debugging and Masking:**
    - If debugging is enabled (`DEBUG_MODE = 1`):
      - Apply masking to the `binary_out` for diagnostic purposes.
      - Generate a debug mask by inverting the  `binary_out`.
    - If debugging is disabled (`DEBUG_MODE = 0`):
      - Pass the `binary_out`  directly to the next stage without modifications.
      - Set the debug mask to zero.
3. **Final Outputs:**
    - Assign the computed binary result as the final binary output.
    - Compute the parity of the binary output by determining whether the number of 1's is even or odd.
    - Assert the validity signal to indicate that the computation is complete.

### Key Features
##
1. **Parameterized Design:**
    - The module supports configurable bit-width (`WIDTH`) for Gray codes of various sizes.
    - Debugging behavior can be enabled or disabled using the `DEBUG_MODE` parameter.
2. **Combinational Logic:**
    - Ensures immediate computation of the binary output upon changes in the Gray code input.
3. **Debugging Support:**
    - When enabled, provides diagnostic outputs (`debug_mask`) by inverting the final binary output (`binary_out`)
4. **Parity Checking:**
    - Enhances reliability by including even parity computation for the binary output.
5. **Validity Signal:**
    - Indicates when the computation is complete, ensuring accurate synchronization with downstream modules.

### Example Computation
##
- `WIDTH` = 4
- `DEBUG_MODE` = 1
- Gray Input: `gray_in` = 0100
 
**Step-by-Step Calculation:**

  1. MSB Assignment:
   - `binary_out[3]` = `gray_in[3]` = 0
   
  2. Cascade XOR Operations:
   - `binary_out[2]` = `binary_out[3]`  XOR `gray_in[2]` = 1
   - `binary_out[1]` = `binary_out[2]` XOR `gray_in[1]` = 1
   - `binary_out[0]` = `binary_out[1]` XOR `gray_in[0]` = 1

**Final Output:**
   - Binary Output: `binary_out` = 0111
   - Debug Mask: `debug_mask` = ~binary_out = 1000
   - Parity:  parity = `^binary_out` = 0 `XOR` 1 `XOR` 1 `XOR` 1 = 1
   - valid: `valid` = 1

## Partial SystemVerilog Code

```systemverilog
module gray_to_binary #(
    parameter WIDTH      = 4,  // Specify the width of the Gray code input
    parameter DEBUG_MODE = 0   // Debug mode: 0 = Disabled, 1 = Enabled
) (
    input  logic [WIDTH-1:0] gray_in,     
    output logic [WIDTH-1:0] binary_out, 
    output logic [WIDTH-1:0] debug_mask,  
    output logic             parity,   
    output logic             valid       


  logic [WIDTH-1:0] intermediate_stage_1; 
  logic [WIDTH-1:0] intermediate_stage_2;  
  logic [WIDTH-1:0] masked_output;
  logic [WIDTH-1:0] final_binary;  
  logic             valid_stage_1;  
  logic             valid_stage_2;  


  always @* begin
  
    intermediate_stage_1[WIDTH-1] = gray_in[WIDTH-1];
    for (int i = WIDTH - 2; i >= 0; i--) begin
      intermediate_stage_1[i] = intermediate_stage_1[i+1] ^ gray_in[i];
    end
    valid_stage_1 = 1'b1;  

    // Insert code here for gray to binary conversion

  end

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
