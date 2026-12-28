Create SystemVerilog Assertions to verify the **functional correctness** of the `encoder_64b66b` module. The properties should ensure that:  

1. **Valid `encoder_data_in` for Control Input `8'b11111111`**: When `encoder_control_in == 8'b11111111`, the `encoder_data_in` must be one of the expected patterns:  
   - `64'h0707070707070707`  
   - `64'hFEFEFEFEFEFEFEFE`  
   - `64'h07070707070707FD`  
2. **Valid `encoder_data_in[39:0]` for Control Input `8'b00011111`**: When `encoder_control_in == 8'b00011111`, the lower 40 bits of `encoder_data_in` must match:  
   - `40'hFB07070707`  
   - `40'h9C07070707`  
3. **Valid `encoder_data_in[63:8]` for Control Input `8'b11111110`**: When `encoder_control_in == 8'b11111110`, the upper 56 bits of `encoder_data_in` must be `56'h070707070707FD`.  
4. **Valid `encoder_data_in[63:32]` and `encoder_data_in[7:0]` for Control Input `8'b11110001`**: When `encoder_control_in == 8'b11110001`, the concatenation of `encoder_data_in[63:32]` and `encoder_data_in[7:0]` must be `40'h070707079C`.  
5. **Synchronization Control Word**: When `encoder_control_in` is non-zero, `sync_ctrl_word` must always be set to `2'b10`.  
6. **No Invalid Values in `encoder_data_out`**: The `encoder_data_out` signal must never contain unknown (`x`) or high-impedance (`z`) values.  

Each assertion must provide a **detailed failure message**, including `encoder_control_in`, `encoder_data_in`, `sync_ctrl_word`, and `encoder_data_out` where applicable, for debugging purposes.

---

### RTL Specification  

#### Module Name: `encoder_64b66b` 

The `encoder_64b66b` is a digital circuit that converts a 64-bit data word and an 8-bit control word into a 66-bit encoded output. The sync word (2 bits) indicates whether the encoded data is purely data or contains control characters. The encoder must support three modes of operation:

1. **Data-Only Mode**:  
   - If all control input bits (`encoder_control_in`) are `0`, the input data (`encoder_data_in`) is passed unchanged, and the sync word is set to `2'b01`.

2. **Control-Only Mode**:  
   - If all control input bits (`encoder_control_in`) are `1`, the encoded data includes encoded control characters corresponding to the input control values, and the sync word is set to `2'b10`.

3. **Mixed Mode**:  
   - If some bits of the control input are `1` and others are `0`, the data input and control characters are combined. The data bytes pass unchanged for control bits set to `0`, while the control characters are encoded for control bits set to `1`. The sync word is set to `2'b10`.

---

### **Encoding Rules**

**1. Sync Word**:
   - Set to `2'b01` if all control bits are `0` (data-only mode).
   - Set to `2'b10` if any control bit is `1` (control-only or mixed mode).

**2. Control Character Encoding**:
   - Control characters in 64-bit input are encoded into respective 7-bit control codes according to the table:

#### **Valid Control Characters in Input and Their Encoding Values**

| **Control Character**  | **Value** | **Encoded Control Code** | 
|------------------------|-----------|--------------------------|
| `/I/` (Idle)           | `0x07`    | `7'h00`                  |
| `/S/` (Start of Frame) | `0xfb`    | `4'b0000`                |
| `/T/` (End of Frame)   | `0xfd`    | `4'b0000`                |
| `/E/` (Error)          | `0xfe`    | `7'h1e`                  |
| `/Q/` (Ordered Set)    | `0x9c`    | `4'b1111`                |

---

#### **Valid Control Input Combinations Encoding with Type Field Lookup Table**

| **Data Input [63:0]**            | **Control Input [7:0]**| **Output [65:64]**| **Output [63:56]**| **Output [55:0]**                       |
|----------------------------------|------------------------|-------------------|-------------------|-----------------------------------------|
| `I7, I6, I5, I4, I3, I2, I1, I0` | `8'b11111111`          | `2'b10`           | `0x1e`            | `C7, C6, C5, C4, C3, C2, C1, C0`        |
| `E7, E6, E5, E4, E3, E2, E1, E0` | `8'b11111111`          | `2'b10`           | `0x1e`            | `C7, C6, C5, C4, C3, C2, C1, C0`        |
| `D7, D6, D5, S4, I3, I2, I1, I0` | `8'b00011111`          | `2'b10`           | `0x33`            | `D7, D6, D5, 4'b0000, C3, C2, C1, C0`   |
| `D7, D6, D5, D4, D3, D2, D1, S0` | `8'b00000001`          | `2'b10`           | `0x78`            | `D7, D6, D5, D4, D3, D2, D1, D0`        |
| `I7, I6, I5, I4, I3, I2, I1, T0` | `8'b11111110`          | `2'b10`           | `0x87`            | `C7, C6, C5, C4, C3, C2, C1, 7'b0000000`|
| `I7, I6, I5, I4, I3, I2, T1, D0` | `8'b11111110`          | `2'b10`           | `0x99`            | `C7, C6, C5, C4, C3, C2, 6'b000000, D0` |
| `I7, I6, I5, I4, I3, T2, D1, D0` | `8'b11111100`          | `2'b10`           | `0xaa`            | `C7, C6, C5, C4, C3, 5'b00000, D1, D0`  |
| `I7, I6, I5, I4, T3, D2, D1, D0` | `8'b11111000`          | `2'b10`           | `0xb4`            | `C7, C6, C5, C4, 4'b0000, D2, D1, D0`   |
| `I7, I6, I5, T4, D3, D2, D1, D0` | `8'b11110000`          | `2'b10`           | `0xcc`            | `C7, C6, C5, 3'b000, D3, D2, D1, D0`    |
| `I7, I6, T5, D4, D3, D2, D1, D0` | `8'b11100000`          | `2'b10`           | `0xd2`            | `C7, C6, 2'b00, D4, D3, D2, D1, D0`     |
| `I7, T6, D5, D4, D3, D2, D1, D0` | `8'b11000000`          | `2'b10`           | `0xe1`            | `C7, 1'b0, D5, D4, D3, D2, D1, D0`      |
| `T7, D6, D5, D4, D3, D2, D1, D0` | `8'b10000000`          | `2'b10`           | `0xff`            | `D6, D5, D4, D3, D2, D1, D0`            |
| `D7, D6, D5, Q4, I3, I2, I1, I0` | `8'b00011111`          | `2'b10`           | `0x2d`            | `D7, D6, D5, 4'b1111, C3, C2, C1, C0`   |
| `I7, I6, I5, I4, D3, D2, D1, Q0` | `8'b11110001`          | `2'b10`           | `0x4b`            | `C7, C6, C5, C4, D3, D2, D1, 4'b1111`   |
| `D7, D6, D5, Q4, D3, D2, D1, Q0` | `8'b00010001`          | `2'b10`           | `0x55`            | `D7, D6, D5, 8'b11111111, D3, D2, D1`   |
| `D7, D6, D5, S4, D3, D2, D1, Q0` | `8'b00010001`          | `2'b10`           | `0x66`            | `D7, D6, D5, 8'b00001111, D3, D2, D1`   |

---

**3. Mixed Mode Encoding**:
   - For data bytes (control bit = `0`), pass the corresponding byte from `encoder_data_in`.
   - For control bytes (control bit = `1`), replace the corresponding byte with its 7-bit control code.


### Inputs:

- `clk_in`: Rising-edge triggered clock signal.
- `rst_in`: 1-bit asynchronous reset, active HIGH.
- `encoder_data_in[63:0]`: 64-bit input data word.
- `encoder_control_in[7:0]`: 8-bit control word, where each bit indicates whether the corresponding data byte is control (`1`) or data (`0`).


### Outputs:

- `encoder_data_out[65:0]`: 66-bit encoded output consisting of:
  - 2-bit sync word.
  - 8-bit Type Filed in case of control/mixed case.
  - 56-bit encoded data word, including data bytes and/or control characters. In the case of data-only mode, there is no type field. Complete 64 bits are data.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
