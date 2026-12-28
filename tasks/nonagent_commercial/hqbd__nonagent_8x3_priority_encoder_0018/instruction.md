Modify the SystemVerilog testbench named `cascaded_encoder_tb` to validate the results for the `cascaded_encoder` module. The testbench should use the stimulus provided and check for the output representing the position of the highest-priority active input. The encoder should follow the priority order from the highest bit (bit 7) to the lowest bit (bit 0).

**Specifications for module cascaded_encoder:**

The module `cascaded_encoder` consists of another module named `priority_encoder` to support encoding of a parameterized input, allowing it to handle an input of a given width `N` and produce the corresponding output with a width `M = log2(N)`. Using this parameterized `priority_encoder`, the module `cascaded_encoder` handles large input sizes by dividing the input into smaller segments (upper (left) and lower (right) halves). The Most Significant Bit (MSB) of the input has the highest priority and the Least Significant Bit (LSB) of the input has the lowest priority.

#### **`priority_encoder` Module**
- **Inputs**: `input_signal [N-1:0]` - `N`-bit wide input signal to be encoded. The priority of the inputs decreases from bit N-1 to bit 0.

- **Outputs**: `out [M-1:0]` - `M` bit-wide output vector that represents the index of the highest-priority active input.

- **Behavior**:
  - Parameterized with `N` (input width) and `M`=`log2(N)`(output width).
  - Outputs the index of the first active input or defaults to `0` if no inputs are active. The priority encoder should output the binary index of the highest active input line. For example, for N=8, if input_signal[7] is high, the output `out` should be 3'b111 (where M = 3) regardless of the state of the lower-priority bits. If none of the input lines are active (in all zeros), the output should default to 3'b000.

#### **`cascaded_encoder` Module**
- **Inputs**: `input_signal [N-1:0]` - `N`-bit wide input signal to be encoded

- **Outputs**: 
    - `out [M-1:0]` - `M` bit wide output vector that represents the index of the highest-priority active input
    - `out_upper_half [M-2:0]` - `M-1` bit-wide output vector that represents the index of the highest-priority active input of the most significant half of data
    - `out_lower_half [M-2:0]` - `M-1` bit-wide output vector that represents the index of the highest-priority active input of the least significant half of data
    
- **Behavior**:
  - Processes two halves of `input_signal` using two instances of the parameterized `priority_encoder`.
  - Determines which half contains the first active input.
  - Produces 2 separate outputs representing the index of the highest priority bit in the two halves of input (for debug purposes)
  - Combines the outputs of the two `priority_encoder` instances to produce the final result or defaults to `0` if no inputs are active. Outputs are updated combinational.

**Additional Details:**

Ensure that the output is updated combinationally whenever there is a change in the input.

---

### Testbench Requirements:

1. #### Device Under Test (DUT)

   - **Module Instance**: The `cascaded_encoder` module is already instantiated as `dut`, with all input and output signals connected for testing.

2. #### Existing Input Generation
   - All input bits set to 0.
   - Single bit set at different positions.
   - Random input patterns
   - All bits set 

3. #### Validation
   - **Reference implementation:** 
      - The reference implementation must calculate the expected priority encoding by iterating through the input bits and returning the highest-priority active bit index.
      - Compare the actual output (`out`) with the expected highest-priority bit index.
      - Validate that `out_upper_half` and `out_lower_half` reflect the correct indices for each half.

    - **Validate for different scenarios (based on the existing input generation)**
      - Ensure out = {1'b1, `out_upper_half`} when `input_signal` has active bits only in the upper half.
      - Ensure out = {1'b0, `out_lower_half`} when only the lower half has active bits.
      - Ensure the outputs update combinationally without delay.
      - Ensure out = 0 when no input bits are set.

## Deliverables
Provide a **complete SystemVerilog testbench** that effectively uses the given stimulus and verifies the `cascaded_encoder` to ensure the correctness of the encoder logic on existing different input scenarios and validating the outputs (`out`, `out_upper_half`, and `out_lower_half`).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
