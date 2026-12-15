
The `iir_filter` module is a sequential module implementing an IIR filter with 16-bit signed arithmetic. It maintains historical input and output values to compute the next filter output. However, the module contains several lint issues that may impact synthesis or simulation. 

---
Perform a **LINT code review** on the `iir_filter` module, addressing the following issues:

- **Unused parameter**  
- **Width mismatch**  
- **Latch inference**  
- **Undriven signal**  
- **Combinational logic in sequential block**  
- **Uninitialized register**  

---
Only provide the **Lint-clean RTL code** in the response.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
