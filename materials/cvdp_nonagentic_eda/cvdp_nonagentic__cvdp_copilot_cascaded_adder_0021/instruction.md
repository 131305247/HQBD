Create a **SystemVerilog testbench** for the `cascaded_adder` module. This testbench is designed to validate the functionality of cascading adders that compute the sum of multiple input data streams.

## Cascaded Adder Overview:
This module named `cascaded_adder` performs the summation of multiple input data elements, synchronized to the clock, and supports asynchronous reset functionality. The input data is received as a flattened 1D vector, and the output provides the cumulative sum of all the input elements.

## Parameters:
 - **`IN_DATA_WIDTH` (default = 16):** Specifies the bit-width of each individual input data element.
 - **`IN_DATA_NS` (default = 4):** Defines the number of input data elements to be summed.

## Input Ports:
- `clk`: Clock signal. The design registers are triggered on its positive edge.
- `rst_n`: An active-low asynchronous reset signal. When low, the module is held in a reset state, and both `o_valid` and `o_data` are driven low.
- `i_valid`: An active-high input signal that indicates the availability of valid data for processing. It is assumed to be synchronous to the positive edge of `clk` signal.
- `i_data` [`IN_DATA_WIDTH` * `IN_DATA_NS` - 1 : 0]: Input data provided as a flattened 1D vector. This vector contains `IN_DATA_NS` elements, each `IN_DATA_WIDTH` bits wide. It is assumed to be synchronous to the positive edge of `clk` signal.

## Output Ports:
- `o_valid`: Active-high signal indicating that the output sum has been computed and is ready to be read. It is driven on the rising edge of the `clk`
- `o_data` [(`IN_DATA_WIDTH` + $clog2(`IN_DATA_NS`)) - 1 : 0]: Output data representing the cumulative sum of all input elements. The output width is designed to accommodate the full sum **without overflow**. It is driven on the rising edge of the `clk`

## Functional Description:

### Input Data Structure:
- The input data is a flattened 1D vector `i_data` with a total width of `IN_DATA_WIDTH` * `IN_DATA_NS`. 
- For instance, with `IN_DATA_NS` = 4 and `IN_DATA_WIDTH` = 16, the 64-bit wide `i_data` contains four 16-bit elements.
- The input data is latched when i_valid is asserted, synchronized to the positive edge of the clock.

### Cascaded Addition Process:
- The summation is performed on the registered data in a cascaded manner using combinational logic, where each element is progressively added in sequence to the accumulated total.
- Each stage adds the next element in the sequence to the cumulative result of the previous stages, ultimately producing the final sum.
- The design includes an output register that latches the cumulative result at the positive edge of the clock.

---
```mermaid
graph LR;
    A1((0)) --> B1(('+'))
    A2((1)) --> B1
    B1 --> B2(('+'))
    A3((2)) --> B2
    B2 --> B3
    A4((3)) --> B3(('+'))
    B3 --> Result[Result]
```
----

### Latency:
The module introduces a total latency of two clock cycles. One cycle is added for registering the input data, and another for registering the output sum.

## Requirements

### 1. Testbench Components
- **Parameters**:
  - `IN_DATA_WIDTH`: Specifies the width of each individual data input.
  - `IN_DATA_NS`: Number of separate data inputs to be summed.
- **Local Parameters**:
  - `INPUT_WIDTH`: Total width of the combined input data.
  - `OUTPUT_WIDTH`: Width of the output data, accounting for the possible overflow from the sum.
- **Signals**:
  - `clk`: Clock signal with a 100 MHz frequency.
  - `rst_n`: Active-low reset signal.
  - `i_valid`: Input valid signal.
  - `i_data`: Flattened array containing all input data streams.
  - `o_valid`: Output valid signal.
  - `o_data`: Output data containing the computed sum.

### 2. Device Under Test (DUT)
- Instantiate the **Cascaded Adder** with specified parameters for data width and number of inputs.

### 3. Simulation and Validation
- **Clock Generation**:
  - Generate a continuous clock with a period of 10 ns.
- **Reset Logic**:
  - Initially hold the DUT in reset and release after 15 ns.
- **Input Generation and Expectation Calculation**:
  - Use tasks to generate random inputs (`generate_input`) and compute the expected sum (`calculate_expected_output`).
- **Output Verification**:
  - Compare the DUT's output with the expected result using another task (`check_output`). Log the result or raise an error if the output is incorrect.

### 4. Test Procedures
- **Task `run_test`**:
  - Run multiple test iterations (e.g., 10 tests).
  - For each test, generate input data, calculate the expected output, drive the inputs, and verify the output when `o_valid` is asserted.

### 5. Detailed Test Scenarios
- **Random Input Generation**:
  - Generate test vectors with random values within the specified range of `IN_DATA_WIDTH`.
- **Expected Sum Calculation**:
  - Sum the inputs in the order they are concatenated and handle any potential overflow.
- **Output Check**:
  - Ensure the output accurately reflects the sum of the inputs, considering the propagation delay of the adder.

### 6. Simulation Control
- Begin the simulation with initialization and reset.
- Execute the test procedure, which includes the generation, driving, and checking of inputs and outputs.
- Display messages indicating test pass or fail status.
- Terminate the simulation with `$finish` after all tests.

## Expected Output
The testbench should:
1. Apply generated inputs to the DUT and verify the outputs against expected sums.
2. Log detailed information about each test case, including input values and comparison results.
3. Complete the simulation successfully with an indication of pass/fail for each test case.

## Deliverables
Provide a **complete SystemVerilog testbench** that rigorously tests the `cascaded_adder` module across a variety of input conditions to ensure its correct functionality.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
