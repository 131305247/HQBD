Create SystemVerilog Assertions to verify the **functional correctness** of the `dot_product` module. The properties should ensure that:  

1. **Start Signal Restrictions**: The `start_in` signal should not be asserted HIGH during the `COMPUTE`, `OUTPUT`, or `ERROR` states.  
2. **Single Cycle Start Pulse**: The `start_in` signal must be asserted for only **one clock cycle** at the start of computation.  
3. **Valid Dot Product Length**: When transitioning from `IDLE` to `COMPUTE` state (`start_in` asserted HIGH), `dot_length_in` must be nonzero.  
4. **Error Flag Stability**: The `dot_product_error_out` signal should not be HIGH **if both `vector_a_valid_in` and `vector_b_valid_in` remain stable** throughout the `COMPUTE` state.  

Each assertion must provide a **detailed failure message**, including `state`, `start_in`, `dot_length_in`, and `dot_product_error_out` where applicable, for debugging purposes.

---

### RTL Specification  

#### Module Name: `dot_product` 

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
 
#### IO Ports  

| Port Name              | Direction| Size       | Description                                        |
|------------------------|----------|------------|----------------------------------------------------|
| `clk_in`               | Input    | 1 bit      | Positive Edge triggered Clock signal               |
| `reset_in`             | Input    | 1 bit      | Asynchronous Active-high reset                     |
| `start_in`             | Input    | 1 bit      | Start computation signal                           |
| `dot_length_in[7:0]`   | Input    | 8 bits     | Length of the dot product vectors                  |
| `vector_a_in[31:0]`    | Input    | 32 bits    | Input vector A (32-bit)                            |
| `vector_a_valid_in`    | Input    | 1 bit      | Valid signal for vector A                          |
| `vector_b_in[31:0]`    | Input    | 32 bits    | Input vector B (32-bit)                            |
| `vector_b_valid_in`    | Input    | 1 bit      | Valid signal for vector B                          |
| `a_complex_in`         | Input    | 1 bit      | Is vector A complex? (1 = complex, 0 = real)       |
| `b_complex_in`         | Input    | 1 bit      | Is vector B complex? (1 = complex, 0 = real)       |
| `dot_product_out[31:0]`| Output   | 32 bits    | Output dot product result (32-bit)                 |
| `dot_product_error_out`| Output   | 1 bit      | Error signal for invalid input conditions          |
| `dot_product_valid_out`| Output   | 1 bit      | Valid signal for dot product output                |

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
