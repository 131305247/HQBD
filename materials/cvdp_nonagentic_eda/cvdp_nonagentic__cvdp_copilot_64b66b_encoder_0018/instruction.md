The encoder module, `encoder_64b66b`, produces a 66‑bit output by concatenating a 2‑bit sync_word and a 64‑bit encoded_data. The encoder is intended to operate only in “data mode.” That is, the design supports only data encoding and does not support control encoding. In data mode, the control input (`encoder_control_in`) must be 8'b00000000; when it is zero, the module sets the sync_word to 2'b01 and passes the 64‑bit input data through to the output.  
 
**Requirement**:  
Add an immediate assertion to the RTL that checks, on every positive clock edge (when not in reset), that `encoder_control_in` is zero. If `encoder_control_in` is non-zero, the assertion should trigger an error message indicating that only data encoding is supported.

**Interface**:
- **Inputs**:
  - `clk_in`: Positive edge-triggered clock signal.
  - `rst_in`: Asynchronous reset (active high).
  - `encoder_data_in[63:0]`: 64‑bit data input.
  - `encoder_control_in[7:0]`: 8‑bit control input (must be 0 for valid data mode).
- **Output**:
  - `encoder_data_out[65:0]` : 66‑bit output, consisting of the sync_word([65:64] bits) and encoded_data([63:0] bits).


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
