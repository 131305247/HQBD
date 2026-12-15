Modify the `sipo_top` module to incorporate the Serial in Parallel out( `serial_in_parallel_out_8bit`) and one bit ECC(`onebit_ecc`) correction and detection. The RTL module must also be modified based on the following requirements.

The design `sipo_top` consists of 2 modules:
- `serial_in_parallel_out_8bit` is responsible for converting serial input to parallel output.
- `onebit_ecc` is responsible for detecting and correcting single bit error.

## RTL Module Requirements:
**Parameter:**
- **`DATA_WIDTH:`** Width of the data to be shifted and processed. Default value is 16.
- **`SHIFT_DIRECTION:`** Determines the shift direction (1 for left, 0 for right). Default value is 1.
- **`CODE_WIDTH:`**  `DATA_WIDTH` + $clog2(`DATA_WIDTH` + 1). Encoded width of data including parity bits for error correction.

1. **Sipo_top:**

- The sub-modules namely serial in parallel out(`sipo`)  and `onebit_ecc` are utilized in this top module.
-  `serial_in_parallel_out_8bit` handles serial-to-parallel data conversion with a configurable shift direction.
- `onebit_ecc` generates hamming code, and performs the correction of one bit data.
- Add the input signal `clk(1-bit)` Clock signal that runs at a 50:50 duty cycle. Positive edge of the `clk` controls the design.
- Add the input signal `rst(1-bit)` Active HIGH synchronous reset. When HIGH, `data_out` will be zero.
- Add the input signals `serial_in` input for the SIPO block, `shift_en` enables shifting in the `sipo` and `received` to inject an ECC error or send a calculated ECC value for the serial data.
- Add the output signals `done` to indicate completion of data shifting for `serial_in_parallel_out_8bit`, `data_out` to notify the corrected data output from the ECC block(`onebit_ecc`), `encoded` for representing the encoded data output from ECC block(`onebit_ecc`), `error_detected`  to indicate if an error was detected in the received data and `error_corrected` indicates if an error was corrected.

2. **Serial in Parallel out(`serial_in_parallel_out_8bit`):**

**Parameter:**
- **`WIDTH:`** Width of the data to be shifted and processed. Default value is 64.

**Inputs:**
- **`clk(1-bit):`** Clock signal that runs at a 50:50 duty cycle. Positive edge of the `clk` controls the design.
- **`rst(1-bit):`** Active HIGH synchronous reset. When HIGH, `parallel_out` will be zero.
- **`sin(1- bit):`** Serial input for the SIPO block.
- **`shift_en:`** Enables shifting in the SIPO block.

**Outputs:**
- **`done:`** Indicates completion of data shifting.
- **parallel_out([`DATA_WIDTH`-1:0]):** Parallel output from the SIPO block.

**Behaviour:** 
- Continuously shifts data when `shift_en` is active, based on the `SHIFT_DIRECTION`.
- Generates a `done` signal when the shift operation is complete.

3. **One bit ECC(`onebit_ecc`)**

**Parameter:**
- **`CODE_WIDTH:`** `DATA_WIDTH` + $clog2(`DATA_WIDTH` + 1).  Encoded width of data including parity bits for error correction.

**Inputs:**
- **data_in([`DATA_WIDTH`-1:0]:** Input data(`parallel_out`) from the `sipo`.
- **received([`CODE_WIDTH`-1:0]):** Received encoded data.

**Outputs:**
- **data_out([`DATA_WIDTH`-1:0]):** Corrected data output from the ECC block.
- **encoded([`CODE_WIDTH`-1:0]):** Encoded data output from ECC.
- **`error_detected:`** Indicates if an error was detected in the received data.
- **`error_corrected:`** Indicates if an error was corrected.

**Behaviour:**
- Computes parity bits based on input data.
- Calculates a syndrome for error detection.
- Corrects single-bit errors in the `received` encoded data.

**Example:**

`DATA_WIDTH` = 16

```
{"signal": [
  {"name": "clk", "wave": "P.........................................."},
  {"name": "reset_n", "wave": "..nh......................................."},
  {"name": "serial_in", "wave": "0..HlHl......Hl.........HlHl..Hl.HL.H.."},
  {"name": "shift_en", "wave": "0..H...............l...H..............l...."},
  {"name": "done", "wave": "0.................Hl.................Hl...."},
  { "name": "parallel_out[DATA_WIDTH-1:0]",  "wave": "x.=...............=..................=....x", "data": ["0","a020","5123"] },
  { "name": "data_out[DATA_WIDTH-1:0]",  "wave": "x=...................=..................=.x", "data": ["0","a020","5123"] },
  { "name": "encoded[CODE_WIDTH-1:0]",  "wave": "x.................=..................=....x", "data": ["140288","0a121f"] },
  { "name": "received[CODE_WIDTH-1:0]",  "wave": "x...................=..................=..x", "data": ["1402a8","0a121f"] },
  {"name": "error_corrected", "wave": "0...................H..................l..."},
  {"name": "error_detected", "wave": "0...................H..................l..."},
  { "name": "DATA_WIDTH", "wave": "x.=.......................................x", "data": ["16"] },
   { "name": "SHIFT_DIRECTION", "wave": "x.=.......................................x", "data": ["1"] },
   { "name": "CODE_WIDTH", "wave": "x.=.......................................x", "data": ["21"] }
],
  "head": {
    "text": "Module:: SIPO,all ports are represented in hex format,DATA_WIDTH = 16"
  }
}
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
