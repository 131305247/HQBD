Modify the `dot_product` module to efficiently handle both **complex** and **real** dot product computations. The module should accurately support **real-only**, **complex-only**, and **mixed modes**, ensuring error detection, registered inputs, and robust output handling.

---

### **Design Specification**

The `dot_product` module computes the dot product of two input vectors (A and B) with configurable lengths and complexities (real or complex). The module supports three modes of operation: real-only, complex-only, and mixed (one real and one complex). The output format is dynamically adjusted based on the input configuration, providing either a 32-bit real result or concatenated real and imaginary components.

#### **Modes of Operation**:
1. **Real-Only Mode**:  
   - Both vectors are real. The dot product is calculated as the summation of element-wise multiplication:  
     `Dot Product = SUM(A × B)`.

2. **Complex-Only Mode**:  
   - Both vectors are complex, represented as `{Imaginary[31:16], Real[15:0]}`.  
   - Dot product is computed as:  
     - Real part: `SUM (A_re × B_re - A_im × B_im)`  
     - Imaginary part: `SUM (A_re × B_im + A_im × B_re)`  

3. **Mixed Mode**:  
   - One vector is complex, and the other is real. The dot product is computed as:  
     - Real part: `SUM (A_re × B_re)`  
     - Imaginary part: `SUM (A_im × B_re)` (or vice versa depending on input).

---

### **Inputs**:
- `clk_in`: 1-bit Clock signal triggering operations on the rising edge.
- `reset_in`: 1-bit Asynchronous reset signal, active HIGH.
- `start_in`: 1-bit Start computation signal, Active HIGH for one clock cycle.
- `dot_length_in[7:0]`: 8-bit input specifying the length of the vectors (up to 256 elements).
- `vector_a_in[31:0]`: 32-bit input vector A, represented as `{Imaginary[31:16], Real[15:0]}`.
- `vector_a_valid_in`: 1-bit Valid signal for vector A, active HIGH.
- `vector_b_in[31:0]`: 32-bit input vector B, represented as `{Imaginary[31:16], Real[15:0]}`.
- `vector_b_valid_in`: 1-bit Valid signal for vector B, active HIGH.
- `a_complex_in`: 1-bit Input. Indicates if vector A is complex (`1` for complex, `0` for real).
- `b_complex_in`: 1-bit Input. Indicates if vector B is complex (`1` for complex, `0` for real).

---

### **Outputs**:
- `dot_product_out[31:0]`: 32-bit output containing the dot product result.  
   - For real-only mode: Real result in 32 bits.  
   - For complex modes: Concatenated `{Imaginary[31:16], Real[15:0]}`.
- `dot_product_valid_out`: 1-bit Valid signal for `dot_product_out`, active HIGH when computation is complete.
- `dot_product_error_out`: 1-bit Error signal, active HIGH if valid signals drop mid-computation.

---

### **Functionality**

1. **Modes of Operation**:
   - **Real-Only Mode**:  
     Multiply and accumulate scalar values from `vector_a_in` and `vector_b_in` into the accumulator `acc`.
   - **Complex-Only Mode**:  
     Extract real and imaginary parts from both vectors:  
     - `A_re`, `A_im` from `vector_a_in`,  
     - `B_re`, `B_im` from `vector_b_in`.  
     Compute and accumulate real (`acc_re`) and imaginary (`acc_im`) parts separately.
   - **Mixed Mode**:  
     Extract the relevant real and imaginary components and compute results based on configuration (`a_complex_in` and `b_complex_in`).

2. **Error Handling**:
   - Detect dropped valid signals during computation.
   - Assert `dot_product_error_out` HIGH in case of errors, such as mismatched valid signals.

3. **Registered Inputs**:
   - All inputs are registered to ensure proper synchronization and avoid metastability.

4. **Output Format**:
   - For real-only mode: Return the result from the accumulator `acc` (32-bit).  
   - For complex modes: Concatenate `acc_re` and `acc_im` into `{acc_im[15:0], acc_re[15:0]}`.

5. **State Machine**:
   - **IDLE**: Wait for the `start_in` signal and initialize internal registers.  
   - **COMPUTE**: Perform the dot product computations based on the mode of operation.  
   - **OUTPUT**: Output the result and assert the valid signal.  
   - **ERROR**: Assert the error signal and reset computation.
   
6. **Latency**:
   - Output Latency is three clock cycles.
---

### **Example Operations**

**Example 1: Real-Only Mode**  
- **Input**:  
  - `a_complex_in = 0`, `b_complex_in = 0`  
  - `vector_a_in = 32'h00000005`  
  - `vector_b_in = 32'h00000004`  
  - `dot_length_in = 8'h04`  
- **Operation**: Compute: `5×4 + 5×4 + 5×4 + 5×4 = 80`  
- **Output**:  
  - `dot_product_out = 32'h00000050`  
  - `dot_product_valid_out = 1`  

**Example 2: Complex-Only Mode**  
- **Input**:  
  - `a_complex_in = 1`, `b_complex_in = 1`  
  - `vector_a_in = 32'h00030002` (`A_im = 3, A_re = 2`)  
  - `vector_b_in = 32'h00050004` (`B_im = 5, B_re = 4`)  
  - `dot_length_in = 8'h01`  
- **Operation**: Compute:  
  - Real: `2×4 - 3×5 = -7`  
  - Imaginary: `2×5 + 3×4 = 22`  
- **Output**:  
  - `dot_product_out = 32'h001400F9` (`{Imaginary = 0x14, Real = 0xF9}`)  
  - `dot_product_valid_out = 1`  

**Example 3: Mixed Mode**  
- **Input**:  
  - `a_complex_in = 1`, `b_complex_in = 0`  
  - `vector_a_in = 32'h00030002` (`A_im = 3, A_re = 2`)  
  - `vector_b_in = 32'h00000006` (`B_re = 6`)  
  - `dot_length_in = 8'h01`  
- **Operation**: Compute:  
  - Real: `2×6 = 12`  
  - Imaginary: `3×6 = 18`  
- **Output**:  
  - `dot_product_out = 32'h0012000C` (`{Imaginary = 0x12, Real = 0x0C}`)  
  - `dot_product_valid_out = 1`  

**Example 4: Error Case**  
- **Input**: Valid signal made Active LOW mid-computation.  
- **Output**:  
  - `dot_product_error_out = 1`  
  - `dot_product_out = 32'h00000000`  
  - `dot_product_valid_out = 0`  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
