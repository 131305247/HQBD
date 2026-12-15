We have a `cdc_pulse_synchronizer` module designed to synchronize a single‐cycle pulse (`src_pulse`) from a source clock domain (`src_clock`) to a destination clock domain (`des_clock`). The module includes a reset (`rst_in`) that asynchronously initializes internal flip‐flops. To ensure robust pulse synchronization, below two checks are required. Hence, Add two immediate SystemVerilog assertions inside the `cdc_pulse_synchronizer` module:

1. **Reset‐based assertion**: If `rst_in` is high on a rising edge of `src_clock`, then `src_pulse` must be `0`. If it is `1`, display an error message indicating that `src_pulse` is incorrectly asserted during reset.  
2. **Single‐cycle pulse assertion**: Verify that `src_pulse` never stays high across two consecutive rising edges of `src_clock`. If `src_pulse` is still high on the next clock cycle, display an error message indicating an invalid multi‐cycle pulse.  

---

### **Inputs**:
- `src_clock (1-bit)`: Rising edge triggered source clock domain.  
- `des_clock (1-bit)`: Rising edge triggered destination clock domain.  
- `rst_in (1-bit)`: Asynchronous reset input (active high).  
- `src_pulse (1-bit)`: A single‐cycle pulse in the source domain.  

### **Output**:
- `des_pulse (1-bit)`: The synchronized pulse output in the destination domain.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
