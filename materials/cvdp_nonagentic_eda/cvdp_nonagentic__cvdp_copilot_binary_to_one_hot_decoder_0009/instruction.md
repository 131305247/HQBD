Create a **SystemVerilog testbench checker** with detailed stimulus to test using checker and to validate the `binary_to_one_hot_decoder` module by applying exhaustive test scenarios and verifying the correctness of its **one-hot encoded** output. The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Checker generation** of the one-hot output.
---
## **Instantiation**
Name the instance of the RTL as `dut`.

## **RTL Inputs - Outputs and Functional behaviour**

### **Inputs:**  
- **`binary_in` (BINARY_WIDTH bits)**  
  - Represents an unsigned binary number in the range `[0, 2^BINARY_WIDTH - 1]`.  
  - Example: For `BINARY_WIDTH = 5`, valid inputs range from `5'b00000` to `5'b11111`.  

### **Outputs:**  
- **`one_hot_out` (OUTPUT_WIDTH bits)**  
  - A one-hot representation where the bit at index `binary_in` is set (`1`), while all others remain `0`.  
  - Example: If `binary_in = 5'd3`, the expected output is:  
    ```verilog
    one_hot_out = 32'b00000000000000000000000000001000;
    ```
    (assuming `OUTPUT_WIDTH >= 4`).  
  - If `binary_in` is **out of range** (`binary_in >= OUTPUT_WIDTH`), then `one_hot_out` should be all `0`s.  

---

## Stimulus and checker generation

### **1. Functional Verification**  
- Iterate through **all valid `binary_in` values** and check that `one_hot_out` has exactly **one bit set** at the correct position.  

### **2. Edge Case Testing**  
- **Lower boundary:** `binary_in = 0` → Expect `one_hot_out = 1 at index 0`.  
- **Upper boundary:** `binary_in = 2^BINARY_WIDTH - 1` → Expect `one_hot_out = 1 at index (2^BINARY_WIDTH - 1)`.  

## Simulation
- Apply the test cases sequentially.
- Log errors if any discrepancies are found between dut outputs and the model using `$error`.

## Deliverables
Provide the complete SystemVerilog testbench code with:
1. dut instantiation.
2. Implement a behavioral model to replicate the expected functionality.
3. Test scenarios validating the dut against the expected behavior.
4. Compare the outputs from the DUT with the model using checkers.
5. Log messages indicating for error status for each test case.
---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
