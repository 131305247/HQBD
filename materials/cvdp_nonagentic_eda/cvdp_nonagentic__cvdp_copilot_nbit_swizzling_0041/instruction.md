Modify the SystemVerilog testbench `nbit_swizzling_tb` to integrate the functionality of the checker to test the `nbit_swizzling` module. The testbench provided in the context already has stimulus generator for various test cases. The purpose of the testbench checker is to verify the functionality of the `nbit_swizzling` to ensure proper handling of data swizzling scenarios and confirm that the computed results match the expected outputs as per the design specification.

## Design Specifications

The behavior of a `nbit_swizzling` operation based on different selection (`sel`) mode
- **2'b00:** Reverses the `data_in`.
- **2'b01:** Divides `data_in` into two halves and reverses each halves.
- **2'b10:** Divides `data_in` into four equal quarters and reverses each quarter.
- **2'b11:** Divides `data_in` into eight equal segments and reverses each segment.

## Testbench Requirements
**Parameter:**

- `DATA_WIDTH`: Defines the bit-width of the input and output data. The default value is 16.

 **Inputs:**
- `data_in([DATA_WIDTH-1:0])`: The input data that must be swizzled.
- `sel([1:0])`: A 2-bit selection signal that determines the swizzling mode.

 **Outputs:**
- `data_out([DATA_WIDTH-1:0])`: The output data after the swizzling operation.
- `expected_data_out([DATA_WIDTH-1:0])`:  used for the verification to compare the `data_in`.

**Edge Cases:**
- The `DATA_WIDTH` must be greater than or equal to 16 and multiples of 8.
- The design must follow combinational logic.

**Example:**

`DATA_WIDTH` = 16
- **Input:** `data_in([DATA_WIDTH-1:0]) = 16'h2a5c`, `sel([1:0]) = 2'b00`
- **Expected Output:** `data_out([DATA_WIDTH-1:0]) = 16'h3a54`.


## Checker Requirements:
The testbench should include a checker to validate the `nbit_swizzling` module by implementing the following:
- DUT instantiation as `uut`.
- **Calculate_expected_data_out task:**
    - Compute the `expected_data_out` based on `sel`:
       - If `sel = 2'b00`, reverse all bits of `data_in`.
       - If `sel = 2'b01`, divide the `data_in` into two halves and reverse each half.
       - If `sel = 2'b10`, divide the `data_in` into four quarters and reverse each quarter.
       - If `sel = 2'b11`, divide the `data_in` into eight segments and reverse each.
- **Assertions and Verification:**
    - **Assert:** `data_out === expected data_out`.
    - Log results(pass/fail) for each test vector with a detailed message.
- Ensure that the checker operates on all the stimulus-generated test cases.

## Deliverables
Provide a modified SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `nbit_swizzling` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
