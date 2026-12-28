Modify the `sipo_top` module to incorporate the crc generation(`crc_generator`). The RTL module must also be modified based on the following requirements.

The design `sipo_top` consists of 3 modules:
- `serial_in_parallel_out_8bit ` is responsible for converts serial input to parallel output.
- `onebit_ecc` generates hamming code, and performs the correction of one bit data.
- `crc_generator ` which is responsible for the generation of `crc_out`.

## RTL Module Requirements:
**Parameter:**
- **`CRC_WIDTH:`** (`DATA_WIDTH`)/2.
- **`POLY:`**  Default vale is 8'b10101010.

1. **Sipo_top:**
- The sub-modules namely serial in parallel out(`serial_in_parallel_out_8bit `), `onebit_ecc` and CRC generation(`crc_generator`) are utilized in this top module.
- `serial_in_parallel_out_8bit ` handles serial-to-parallel data conversion with a configurable shift direction.
- `onebit_ecc` generates hamming code, and performs the correction of one bit data.
- `crc_generator `  which is responsible for the generation of crc_output.
- Add the input signal `received_crc` received crc
- Add the output signal `crc_out` output of CRC generation(`crc_generator `), `crc_error` compares the received_crc and crc_out.

2.**Serial in Parallel out(`serial_in_parallel_out_8bit `):**

**Behaviour:**
- Continuously shifts data when `shift_en` is active, based on the `SHIFT_DIRECTION`.
- Generates a `done` signal when the shift operation is complete.

3.**One bit ECC(`onebit_ecc`):**

**Behaviour:**
- Computes parity bits based on input data.
- Calculates a syndrome for error detection.
- Corrects single-bit errors in the received encoded data.

4. **CRC generator(`crc_generator `):**

**Inputs:**

- **data_in([`DATA_WIDTH`-1:0]):** The output data of SIPO block for which the CRC is calculated.
- **clk(1-bit):** Clock signal that runs at a 50:50 duty cycle.
- **rst(1-bit):** Active LOW synchronous reset. When HIGH, crc_out will be zero.

**Outputs:**
- **crc_out([`CRC_WIDTH`-1:0]):** CRC output for input data.

**Behaviour:**
- To compute the CRC for data_in using a given polynomial (POLY).

**Example:**

- `DATA_WIDTH` = 16
- `POLY = 8'b10101010 (0xAA)`
- `data_in`(output of SIPO block) = 16'h5123

**Table 1:** Iteration, Input, and CRC Register Before Update

| Iteration | data_in[i] | crc_reg (Before) |
|-----------|------------|------------------|
| 0         | 0          | 00000000         |
| 1         | 0          | 00000000         |
| 2         | 0          | 00000000         |
| 3         | 0          | 00000000         |
| 4         | 0          | 00000000         |
| 5         | 0          | 00000000         |
| 6         | 1          | 00000000         |
| 7         | 0          | 10101010         |
| 8         | 1          | 11111100         |
| 9         | 0          | 11111000         |
| 10        | 0          | 01010010         |
| 11        | 1          | 10100100         |
| 12        | 0          | 01001000         |
| 13        | 1          | 10010000         |
| 14        | 0          | 00100000         |
| 15        | 1          | 01000000         |

**Table 2:** XOR Operation, Update Logic, and CRC Register After Update

| Iteration | MSB XOR data_in[i] | Update                               | crc_reg (After) |
|-----------|--------------------|--------------------------------------|------------------|
| 0         | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 00000000         |
| 1         | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 00000000         |
| 2         | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 00000000         |
| 3         | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 00000000         |
| 4         | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 00000000         |
| 5         | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 00000000         |
| 6         | 0 ^ 1 = 1          | crc_reg = (crc_reg << 1) ^ POLY     | 10101010         |
| 7         | 1 ^ 0 = 1          | crc_reg = (crc_reg << 1) ^ POLY     | 11111100         |
| 8         | 1 ^ 1 = 0          | crc_reg = crc_reg << 1              | 11111000         |
| 9         | 1 ^ 0 = 1          | crc_reg = (crc_reg << 1) ^ POLY     | 01010010         |
| 10        | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 10100100         |
| 11        | 1 ^ 1 = 0          | crc_reg = crc_reg << 1              | 01001000         |
| 12        | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 10010000         |
| 13        | 1 ^ 1 = 0          | crc_reg = crc_reg << 1              | 00100000         |
| 14        | 0 ^ 0 = 0          | crc_reg = crc_reg << 1              | 01000000         |
| 15        | 0 ^ 1 = 1          | crc_reg = (crc_reg << 1) ^ POLY     | 01000010         |


After processing all 16 bits of `data_in`, the value of `crc_out` = 8'b01000010 = 0x42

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
  { "name": "crc_out[CRC_WIDTH-1:0]",  "wave": "x.=..................==..............==...x", "data": ["0","48","0","42","0"] },
{ "name": "received_crc[CRC_WIDTH-1:0]",  "wave": "x.=..................=...............=....x", "data": ["0","48","42"] },  
  {"name": "crc_error", "wave": "0.....................H..............lH..."},  
  { "name": "DATA_WIDTH", "wave": "x.=.......................................x", "data": ["16"] },
   { "name": "SHIFT_DIRECTION", "wave": "x.=.......................................x", "data": ["1"] },
  { "name": "CRC_WIDTH", "wave": "x.=.......................................x", "data": ["8"] },
  { "name": "POLY", "wave": "x.=.......................................x", "data": ["8'b10101010"] },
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
