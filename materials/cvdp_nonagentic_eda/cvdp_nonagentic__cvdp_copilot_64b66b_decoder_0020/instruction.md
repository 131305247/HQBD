Create SystemVerilog Assertions to verify the **functional correctness** of the `decoder_64b66b` module. The properties should ensure that:  

1. **Valid Sync Header**: The `sync_header` must be either `2'b01` or `2'b10` when `decoder_data_valid_in` is HIGH.  

2. **Type Field Validity**: When the `sync_header` is `2'b10`, the `type_field` must be valid (i.e., match one of the predefined values).  

3. **Control Output for Non-Data Sync**: The `decoder_control_out` must be `8'b0` when the `sync_header` is not `2'b10`.  

4. **Control Output for Data Sync**: The `decoder_control_out` must be a **non-zero value** when the `sync_header` is `2'b10`.  

5. **Type Field Stability**: The `type_field` must remain stable during valid sync (`sync_header == 2'b10`).  

Each assertion must provide a **detailed failure message**, including the `sync_header`, `type_field`, and `decoder_control_out` where applicable, for debugging purposes.  

---

### RTL Specification  

#### Module Name: `decoder_64b66b`  

1. The module processes the 66-bit input data (`decoder_data_in`) based on the sync header and type field:
   - The sync header (`sync_header`) is the first 2 bits of the input:
     - `2'b01`: Data-only mode.
     - `2'b10`: Control-only or mixed mode.
   - The type field (`type_field`) is the next 8 bits of the input, which determines the control output and how the data is decoded.

2. The module checks for:
   - **Synchronization errors**: Invalid sync headers (neither `2'b01` nor `2'b10`).
   - **Type field errors**: Invalid type fields (not in the predefined list of valid type fields).

3. The outputs include:
   - Decoded 64-bit data (`decoder_data_out`).
   - Decoded 8-bit control (`decoder_control_out`).
   - Error flags (`sync_error` and `decoder_error_out`).

4. Latency:
   - The module has a **1-cycle latency** for decoding and error checking.

5. Control Characters:
   - The module uses specific control characters to represent special signals in the decoded data. These control characters are defined as follows:

     | **Control Character** | **Value** |
     |-----------------------|-----------|
     | `/I/` (Idle)          | `0x07`    |
     | `/S/` (Start of Frame)| `0xFB`    |
     | `/T/` (End of Frame)  | `0xFD`    |
     | `/E/` (Error)         | `0xFE`    |
     | `/Q/` (Ordered Set)   | `0x9C`    |

   - These control characters are inserted into the decoded data output based on the type field and sync header.

6. Decoder Table:
   - The module uses a predefined mapping between the type field and the control output/decoded data output. The table below defines the behavior for each type of field:

     | **Type Field** | **decoder_control_out**  | **decoder_data_out**              |
     |----------------|--------------------------|-----------------------------------|
     | `0x1E`         | `8'b11111111`            | `{E7, E6, E5, E4, E3, E2, E1, E0}`|
     | `0x33`         | `8'b00011111`            | `{D6, D5, D4, S4, I3, I2, I1, I0}`|
     | `0x78`         | `8'b00000001`            | `{D6, D5, D4, D3, D2, D1, D0, S0}`|
     | `0x87`         | `8'b11111110`            | `{I7, I6, I5, I4, I3, I2, I1, T0}`|
     | `0x99`         | `8'b11111110`            | `{I7, I6, I5, I4, I3, I2, T1, D0}`|
     | `0xAA`         | `8'b11111100`            | `{I7, I6, I5, I4, I3, T2, D1, D0}`|
     | `0xB4`         | `8'b11111000`            | `{I7, I6, I5, I4, T3, D2, D1, D0}`|
     | `0xCC`         | `8'b11110000`            | `{I7, I6, I5, T4, D3, D2, D1, D0}`|
     | `0xD2`         | `8'b11100000`            | `{I7, I6, T5, D4, D3, D2, D1, D0}`|
     | `0xE1`         | `8'b11000000`            | `{I7, T6, D5, D4, D3, D2, D1, D0}`|
     | `0xFF`         | `8'b10000000`            | `{T7, D6, D5, D4, D3, D2, D1, D0}`|
     | `0x2D`         | `8'b00011111`            | `{D6, D5, D4, Q4, I3, I2, I1, I0}`|
     | `0x4B`         | `8'b11110001`            | `{I7, I6, I5, I4, D2, D1, D0, Q0}`|
     | `0x55`         | `8'b00010001`            | `{D6, D5, D4, Q4, D2, D1, D0, Q0}`|
     | `0x66`         | `8'b00010001`            | `{D6, D5, D4, S4, D2, D1, D0, Q0}`|

   - **Explanation**:
     - `Dx`: Represents data bits from the input.
     - `Ix`: Represents idle control characters (`/I/`).
     - `Sx`: Represents start-of-frame control characters (`/S/`).
     - `Tx`: Represents end-of-frame control characters (`/T/`).
     - `Ex`: Represents error control characters (`/E/`).
     - `Qx`: Represents ordered-set control characters (`/Q/`).

#### IO Ports  

| Port Name                    | Direction| Size       | Description                                        |
|------------------------------|----------|------------|----------------------------------------------------|
| `clk_in`                     | Input    | 1 bit      | Positive Edge triggered Clock signal               |
| `rst_in`                     | Input    | 1 bit      | Asynchronous Active-high reset                     |
| `decoder_data_valid_in`      | Input    | 1 bit      | Input data valid signal                            |
| `decoder_data_in[65:0]`      | Input    | 66 bits    | 66-bit encoded input                               |
| `decoder_data_out[63:0]`     | Output   | 64 bits    | Decoded 64-bit data output                         |
| `decoder_control_out[7:0]`   | Output   | 8 bits     | Decoded 8-bit control output                       |
| `sync_error`                 | Output   | 1 bit      | Sync error flag                                    |
| `decoder_error_out`          | Output   | 1 bit      | Type field error flag                              |

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
