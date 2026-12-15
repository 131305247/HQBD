Can you add immediate assertions in the `continuous_adder` RTL to ensure signals remain valid during simulation? Specifically, the assertions should check:

1. **That `sum_out` and `sum_accum` remain within 8-bit bounds**, and  
2. **That `sum_ready` is always either 0 or 1**, reflecting a proper single-bit signal.

Whenever one of these conditions is violated, the assertion should print an error message with the current simulation time and the offending signal values.

---

## **Key Assertions**

### **1. 8-bit Range Checks**
- **Condition**:  
  - `sum_out` must stay below 256 (since it is an 8-bit output).  
  - `sum_accum` must stay below 256 (since it is an 8-bit internal accumulator).
- **Assertion**:  
  - If `sum_out` or `sum_accum` exceed `255`, display an error message with the offending signal value.

### **2. Valid `sum_ready` Signal**
- **Condition**:  
  - `sum_ready` should always be exactly 0 or 1. 
- **Assertion**:  
  - Check that `(sum_ready === 1'b0) || (sum_ready === 1'b1)`. If not, display an error.

---

## **Interface**

### **Inputs**
1. `clk` : Clock signal (1-bit).  
2. `reset` : Synchronous reset (active high, 1-bit).  
3. `data_in [7:0]` : 8-bit input to be added into the accumulator.  
4. `data_valid` : Indicates when `data_in` should be accumulated.

### **Outputs**
1. `sum_out [7:0]` : 8-bit total when crossing the threshold of 100.  
2. `sum_ready` : Signals that `sum_out` is valid and `sum_accum` has reset.

---


If the assertion fails, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
