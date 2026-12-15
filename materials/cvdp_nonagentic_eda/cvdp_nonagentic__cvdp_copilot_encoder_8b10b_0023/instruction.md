We have an 8b10b encoder module intended for control-symbol encoding only. The encoder converts an 8‑bit input into a 10‑bit encoded output and tracks running disparity. Internally, it registers the 8‑bit input and the control flag. When the control flag is asserted HIGH, the encoder uses a lookup table to map the 8‑bit value to a 10‑bit control code. Only 12 valid control codes are supported (8'h1C, 8'h3C, 8'h5C, 8'h7C, 8'h9C, 8'hBC, 8'hDC, 8'hFC, 8'hF7, 8'hFB, 8'hFD, and 8'hFE). If an unrecognized control code is detected while the control flag is high, the design defaults to a zero codeword. The encoding behavior is as follows:

- In **data mode** (when no `control_in` is indicated), the encoder output is zero.
- In **control mode** (when `control_in` is indicated, i.e. when the registered control input, `s_ctrl_reg`, is 1), the encoder uses a lookup based on the 8‑bit registered input (`s_in_8b_reg`) to produce a corresponding 10‑bit control code. If `s_in_8b_reg` does not match any recognized control code, the design will produce a zero codeword. 

**Requirement**:  
Add an immediate assertion to this RTL code to verify that the design supports only valid control encoding. The recognized codes are:  
- 8'h1C, 8'h3C, 8'h5C, 8'h7C, 8'h9C, 8'hBC, 8'hDC, 8'hFC, 8'hF7, 8'hFB, 8'hFD, and 8'hFE.

**Interface**:

- **Inputs**:
  - `clk_in` (1-bit): Clock signal (active on the rising edge).
  - `reset_in` (1-bit): Asynchronous reset (active high).
  - `encoder_in` (8-bit): Data input for encoding.
  - `control_in` (1-bit): Control input; when high, the encoder should use a control code.
  
- **Outputs**:
  - `disparity_out` (1-bit): Running disparity output (1 indicates positive, 0 indicates negative).
  - `encoder_out` (10-bit): 10-bit encoded output, which is a concatenation of a 2-bit sync_word and a 64-bit encoded_data.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
