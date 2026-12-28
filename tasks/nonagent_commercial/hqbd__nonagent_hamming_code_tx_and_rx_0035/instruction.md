Modify the given testbench, `testbench_for_tx`, for validating the output of a SystemVerilog design `hamming_code_tx_for_4bit` that is responsible for encoding a 4-bit input, designated as `data_in`, into an 8-bit output, identified as `data_out`, utilizing Hamming code methodologies aimed at error detection and correction. The Hamming code mechanism produces parity bits that, when combined with the original data, facilitate the identification and rectification of single-bit errors. The testbench already contains the logic for stimulus generation and it should be modified to add the checker logic that validates the output from this stimulus.

## **Design specification**

The design is a transmitter module that encodes 4-bit input data (`data_in`) into an 8-bit output (`data_out`) with 3 parity bits and an extra redundant bit added to pad the output 8 bits. 

The parity bits are calculated using XOR operations to ensure "even parity," which guarantees that the number of 1s in specified bit groups is even. They are placed at bit positions corresponding to powers of 2 in the output structure (positions 1, 2, and 4 in this 8-bit layout), allowing for targeted error detection.

### 1. Input/Output Specifications:

1. Input:
     `data_in[3:0]`: A 4-bit input signal representing the original data to be transmitted.
2. Output:
     `data_out[7:0]`: An 8-bit output signal representing the encoded data.

### 2. Behavioral Definition:

The module should encode the data based on the following steps:

1. `data_out[0]`: This bit is fixed to 0 as a redundant bit.
2. `data_out[1]`: This is a parity bit, calculated using the XOR operation to ensure even parity of the input bits (`data_in`) at positions 0, 1, and 3 of `data_in`.
3. `data_out[2]`: Another parity bit, calculated using XOR for even parity, but this time based on input bits (`data_in`) at positions 0, 2, and 3 of `data_in`.
4. `data_out[4]`: A third parity bit, also using XOR for even parity, calculated based on input bits (`data_in`) at positions 1, 2, and 3 of `data_in`.
5. `data_out[3]`, `data_out[5]`, `data_out[6]`, `data_out[7]`: These are assigned `data_in[0]`, `data_in[1]`, `data_in[2]`, `data_in[3]` respectively, preserving the order of the input data.

### 3. Timing and Synchronization:
This design is purely combinational. The output must be immediately updated with a change in the input.

## **Testbench Description**

**Inputs**

- Registers: The `data_in` is a 4-bit register that delivers binary inputs to the module.

**Outputs**

- Wire: An 8-bit wire, `data_out`, containing 4 data bits, 3 parity bits, and an additional redundant bit to ensure the output is padded to 8 bits.

---

## **Instantiation**

- Module Instance: The `hamming_code_tx_for_4bit` module is instantiated under the name **uut_transmitter**, with appropriate connections established for testing the input and output signals.

## **Input Generation and Validation**

- Input Generation: The testbench must use the given test cases that produce 4-bit binary values for `data_in` to encompass all potential cases, including edge conditions.
- **Golden Data Generation Task**:  A new task, `generate_golden_data`, should be introduced to formulate the reference data based on the current `data_in`, adhering to Hamming code principles for error detection.  
- **Stabilization Period:**  
   - Following the assignment of each `data_in` value and the generation of reference data, the testbench must pause for **10 time units** to guarantee that `data_out` stabilizes prior to the validation process.  
- **Validation Process**:
   - The testbench must verify whether the `data_out` from `uut_transmitter` aligns with the reference generated for each testcase.
   - In the event of a match, a success message should be displayed using `$display`.
   - If a discrepancy is found, an error message should be displayed through the `$error` system task, and display the mismatch along with the anticipated and received values.
   - The testbench should also track the total number of passing and failing test cases using separate counters.

- **Simulation Summary**: Upon conclusion of the test, the total number of successful and unsuccessful validations should be displayed.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
