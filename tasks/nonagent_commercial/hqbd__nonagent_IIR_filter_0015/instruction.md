
Can you add assertions in the RTL design of the  `iir_filter` module based on the following requirements:  

---

### **Assertion Requirements:**  
1. **Reset Check**  
   - Ensure all filter state variables (`x_prev1` to `x_prev6`, `y_prev1` to `y_prev6`, and `y`) **reset to zero** when `rst` is asserted.  
   - If any register does not reset properly, an **error message should be displayed**.  

2. **Input Stability Check**  
   - Verify that **`x_prev1` always captures `x` correctly** on every clock cycle.  
   - If `x_prev1` does not match the previous value of `x,` the assertion should trigger a warning.  

3. **Shift Register Integrity**  
   - Ensure that **input samples correctly shift across registers (`x_prev6` to `x_prev1`)**.  
   - If the shift order is incorrect, an **error message should be displayed**.  

4. **Output Range Check**  
   - Ensure the filter **output `y` remains within the valid signed 16-bit range** (`-32768` to `32767`).  
   - If `y` exceeds this range, a **warning message should be triggered** to indicate possible overflow.  

### **Interface:**  
#### **Inputs:**  
- `clk (1-bit)`: The **positive-edged clock signal** driving the module.  
- `rst (1-bit)`: The **active-high synchronous reset signal**, which resets the filter state.  
- `x (16-bit, signed [15:0])`: A **signed 16-bit input sample** representing the current input to the IIR filter.  

#### **Outputs:**  
- `y (16-bit, signed [15:0])`: A **signed 16-bit output sample** representing the current filtered value.  

---



## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
