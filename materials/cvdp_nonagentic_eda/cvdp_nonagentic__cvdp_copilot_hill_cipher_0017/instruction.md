Modify the SystemVerilog Testbench for the `hill_cipher` module to verify the functionality of the **hill_cipher** design specification.

---

## Design Specification

The **hill_cipher** module implements the Hill cipher encryption algorithm. It encrypts a 3-letter plaintext by using a 3×3 key matrix. Both the plaintext letters and key elements are represented as 5-bit values (ranging from 0 to 25). All arithmetic operations are performed with modulo 26 to ensure that the results correspond to valid letters.

### I/O Signals

- **Inputs**  
  - `clk` (1-bit): Clock signal for synchronous operation.  
  - `reset` (1-bit): Asynchronous reset signal to initialize the design.  
  - `start` (1-bit): Signal to trigger the encryption process.  
  - `plaintext` (15-bit): Three concatenated 5-bit values representing the plaintext letters.  
  - `key` (45-bit): Nine concatenated 5-bit values representing the 3×3 key matrix.

- **Outputs**  
  - `ciphertext` (15-bit): Three concatenated 5-bit values representing the encrypted text.  
  - `done` (1-bit): Indicates that the encryption process is complete.

### Summary of Operations

1. **Input Extraction**  
   - The testbench divides the 15-bit `plaintext` into three separate 5-bit segments.
   - Similarly, it divides the 45-bit `key` into nine separate 5-bit elements, forming a 3×3 matrix.

2. **Matrix Multiplication and Modular Reduction**  
   - The module processes each row of the key matrix by multiplying the corresponding key elements with the plaintext segments and then adding those results together.
   - The total from each row is then reduced to ensure it is within the range of 0 to 25.  
   - Finally, the three resulting values (one per row) are combined to form the final 15-bit `ciphertext`.

3. **Output Generation**  
   - Once the encryption process is complete, the module asserts the `done` signal and outputs the computed ciphertext.

---

## Requirements

### Testbench Components

1. **Input Stimuli**  
   - Provide both directed (fixed) and randomized test vectors for the `plaintext` and `key` inputs.

2. **Output Monitoring**  
   - Capture and log the DUT’s `ciphertext` and `done` signals for each test case.

3. **Reference Model / Scoreboard**  
   - Implement a reference function in the testbench that follows the same logical steps as the DUT:
     - Extract the three 5-bit segments from the plaintext.
     - Extract the nine 5-bit key elements and arrange them as a 3×3 matrix.
     - For each row of the key matrix, multiply the key elements with the corresponding plaintext segments, add the results, and then reduce the sum to fall within the range 0–25.
     - Combine the three final values to form the expected 15-bit ciphertext.
  
4. **Comparison and Logging**  
   - For every test vector, compare the expected ciphertext (from the reference model) with the actual ciphertext output by the DUT.
   - Print detailed information for each test, including:
     - The applied `plaintext` and `key` values.
     - The expected ciphertext.
     - The actual ciphertext.
     - A pass/fail status.

### Validation Logic

- **Test Execution**  
  - Use both directed and random test vectors to thoroughly validate the module.
  
- **Pass/Fail Reporting**  
  - Maintain a count of passing and failing tests.
  - End the simulation with an exit code of **0** if all tests pass, or with a nonzero exit code if any test fails.

### Edge Cases

- **Zero Inputs**: Verify that the module correctly processes inputs when both `plaintext` and `key` are zero.
- **Maximum Values**: Validate operation when maximum valid values are applied.
- **Random Patterns**: Ensure robust operation over a wide range of random test vectors.

---

## Test Strategy

- **Directed Tests**  
  - Use specific test vectors to validate expected behavior.
- **Random Tests**  
  - Generate random inputs to explore various scenarios.
- **Comparison**  
  - For each test vector, compute the expected output using the reference model and compare it with the DUT’s output.
- **Logging**  
  - Print both the expected and actual ciphertext values for every test case.

---

## Expected Output

- **For Each Test Case**:  
  - A log message displaying:
    - The input `plaintext` and `key`
    - The expected ciphertext computed by the reference model
    - The actual ciphertext from the DUT
    - A pass or fail status

- **Final Summary**:  
  - A summary of the total number of tests passed and failed.
  - The simulation should exit with code **0** if all tests pass, or a nonzero code if any test fails.

---

## Deliverables

Provide a complete SystemVerilog testbench `hill_cipher_tb.sv` that meets the requirements above to verify the **hill_cipher** module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
