We have an 8b10b decoder module, `decoder_8b10b`, which receives a 10‐bit input (`decoder_in`) and outputs an 8‐bit decoded value (`decoder_out`) plus a 1‐bit control flag (`control_out`). The decoder logic uses a `decode_8b10b()` function, mapping certain valid 10‐bit patterns to a specific 8‐bit code (and setting the control bit to `1`). Any 10‐bit pattern not recognized results in `control_out == 0` and `decoder_out == 8’h00`.  

| **10-bit Input**      | **8-bit Output** | **Symbol** | **DEC Value** | **HEX Value** |
|-----------------------|------------------|------------|---------------|---------------|
| 001111 0100           | 000 11100        | K.28.0     | 28            | 1C            |
| 110000 1011           | 000 11100        | K.28.0     | 28            | 1C            |
| 001111 1001           | 001 11100        | K.28.1     | 60            | 3C            |
| 110000 0110           | 001 11100        | K.28.1     | 60            | 3C            |
| 001111 0101           | 010 11100        | K.28.2     | 92            | 5C            |
| 110000 1010           | 010 11100        | K.28.2     | 92            | 5C            |
| 001111 0011           | 011 11100        | K.28.3     | 124           | 7C            |
| 110000 1100           | 011 11100        | K.28.3     | 124           | 7C            |
| 001111 0010           | 100 11100        | K.28.4     | 156           | 9C            |
| 110000 1101           | 100 11100        | K.28.4     | 156           | 9C            |
| 001111 1010           | 101 11100        | K.28.5     | 188           | BC            |
| 110000 0101           | 101 11100        | K.28.5     | 188           | BC            |
| 001111 0110           | 110 11100        | K.28.6     | 220           | DC            |
| 110000 1001           | 110 11100        | K.28.6     | 220           | DC            |
| 001111 1000           | 111 11100        | K.28.7     | 252           | FC            |
| 110000 0111           | 111 11100        | K.28.7     | 252           | FC            |
| 111010 1000           | 111 10111        | K.23.7     | 247           | F7            |
| 000101 0111           | 111 10111        | K.23.7     | 247           | F7            |
| 110110 1000           | 111 11011        | K.27.7     | 251           | FB            |
| 001001 0111           | 111 11011        | K.27.7     | 251           | FB            |
| 101110 1000           | 111 11101        | K.29.7     | 253           | FD            |
| 010001 0111           | 111 11101        | K.29.7     | 253           | FD            |
| 011110 1000           | 111 11110        | K.30.7     | 254           | FE            |
| 100001 0111           | 111 11110        | K.30.7     | 254           | FE            |

To verify correct operation, we need two **Concurrent SystemVerilog assertions**:

1. **Valid Output Range for Data Characters**  
   If `control_out` is `0` (indicating a data character), then `decoder_out` must be within the valid 8-bit range (`8'h00` to `8'hFF`).  

2. **Consistency Between Input and Output**  
   If the input does not change between two consecutive clock cycles, then the output (`decoder_out` and `control_out`) must remain the same.  

These assertions ensure that the decoder behaves predictably and produces valid outputs for control characters while maintaining consistency for repeated inputs.

---

### **Inputs**:
- `clk_in`: Positive‐edge clock.  
- `reset_in`: Asynchronous reset (active high).  
- `decoder_in[9:0]`: The 10‐bit encoded input to be decoded.

### **Outputs**:
- `decoder_out[7:0]`: The decoded 8‐bit output.  
- `control_out`: Indicates if the decoded word is a recognized control code (`1`) or data (`0`).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
