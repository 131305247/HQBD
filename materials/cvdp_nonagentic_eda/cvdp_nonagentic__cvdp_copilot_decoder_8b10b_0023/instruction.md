Create SystemVerilog Assertions to verify the **functional correctness** of the `decoder_8b10b` module. The properties should ensure that:  

1. **Valid Output for Data Characters**: When `control_out` is LOW, the `decoder_out` must be a valid 8-bit data value (i.e., within the range `8'h00` to `8'hFF`).  

2. **Output Consistency for Repeated Inputs**: If the input (`s_in_10b_reg`) remains unchanged, the output (`decoder_out` and `control_out`) must also remain unchanged.  

3. **Valid Output Follows Valid Input**: The `decoder_valid_out` signal must be asserted in the cycle immediately following a valid input (`decoder_valid_in`).  

4. **Stable Output When No New Input**: If no new valid input is provided (`decoder_valid_in` is LOW), the `decoder_out` must remain stable.  

5. **Control Symbol Detection**: When `control_in` is HIGH and `decoder_valid_in` is HIGH, the `s_control_out` signal must be asserted.  

6. **No x or z in Outputs**: The outputs (`decoder_out`, `decoder_valid_out`, and `control_out`) must never contain unknown (`x`) or high-impedance (`z`) values.  

7. **Invalid Control Codeword Detection**: When `control_in` is HIGH and `decoder_valid_out` is HIGH, the `decoder_out` must not be `8'h00` or `8'hFF`.  

Each assertion must provide a **detailed failure message**, including the relevant signals and their values for debugging purposes.  

---

### RTL Specification  

#### Module Name: `decoder_8b10b`

The 8b10b decoder is a digital circuit that converts a 10-bit encoded word back into its corresponding 8-bit data or control symbol. This decoder identifies whether the input is a control or data symbol and ensures the correct decoding of both types. The module must maintain compatibility with control symbols while extending its functionality to decode data symbols accurately.

#### **Symbol Types**:
- **Control Symbols**: These are special synchronization and protocol management symbols. Control symbols are indicated by the `control_in` signal being HIGH.
- **Data Symbols**: These are standard 8-bit data inputs encoded as 10-bit words. Data symbols are indicated by the `control_in` signal being LOW.

#### **Data Symbol Decoding Rules**

1. **Data Symbol Decoding**:  
   - Split the 10-bit encoded input into its 6-bit and 4-bit segments.
   - Decode the 6-bit segment (`abcdei`) into 5 bits (`EDCBA`) and the 4-bit segment (`fghj`) into 3 bits (`HGF`).
   - Combine the decoded results into the final 8-bit output.
   - Set `control_out` LOW for data symbols.

3. **Validation**:  
   - Verify the 10-bit encoded input against the 8b/10b decoding rules.
   - Invalidate the output (`decoder_valid_out = 0`) for invalid inputs.


#### Decoding Tables


#### **5b/6b Decoding Table**

The MSB 6-bit of the 10-bit input is mapped back to its corresponding 5-bit (`EDCBA`).

| Encoded 6-bit (abcdei)       | Decoded 5-bit (EDCBA) |
|------------------------------|-----------------------|
| 100111, 011000               | 00000                 |
| 011101, 100010               | 00001                 |
| 101101, 010010               | 00010                 |
| 110001                       | 00011                 |
| 110101, 001010               | 00100                 |
| 101001                       | 00101                 |
| 011001                       | 00110                 |
| 111000, 000111               | 00111                 |
| 111001, 000110               | 01000                 |
| 100101                       | 01001                 |
| 010101                       | 01010                 |
| 110100                       | 01011                 |
| 001101                       | 01100                 |
| 101100                       | 01101                 |
| 011100                       | 01110                 |
| 010111, 101000               | 01111                 |
| 011011, 100100               | 10000                 |
| 100011                       | 10001                 |
| 010011                       | 10010                 |
| 110010                       | 10011                 |
| 001011                       | 10100                 |
| 101010                       | 10101                 |
| 011010                       | 10110                 |
| 111010, 000101               | 10111                 |
| 110011, 001100               | 11000                 |
| 100110                       | 11001                 |
| 010110                       | 11010                 |
| 110110, 001001               | 11011                 |
| 001110                       | 11100                 |
| 101110, 010001               | 11101                 |
| 011110, 100001               | 11110                 |
| 101011, 010100               | 11111                 |



#### **3b/4b Decoding Table**

The LSB 4-bit of the 10-bit input is mapped back to its corresponding 3-bit (`HGF`).

| Encoded 4-bit (fghj)         | Decoded 3-bit (HGF) |
|------------------------------|---------------------|
| 0100, 1011                   | 000                 |
| 1001                         | 001                 |
| 0101                         | 010                 |
| 0011, 1100                   | 011                 |
| 0010, 1101                   | 100                 |
| 1010                         | 101                 |
| 0110                         | 110                 |
| 1110, 0001                   | 111                 |
  

#### IO Ports  

| Port Name              | Direction| Size       | Description                                        |
|------------------------|----------|------------|----------------------------------------------------|
| `clk_in`               | Input    | 1 bit      | Positive Edge triggered Clock signal               |
| `reset_in`             | Input    | 1 bit      | Asynchronous Active-high reset                     |
| `control_in`           | Input    | 1 bit      | Control symbol indicator: HIGH for control words   |
| `decoder_in`           | Input    | 10 bits    | 10-bit encoded input                               |
| `decoder_valid_in`     | Input    | 1 bit      | Input valid signal, active high                    |
| `decoder_out`          | Output   | 8 bits     | 8-bit decoded output                               |
| `decoder_valid_out`    | Output   | 1 bit      | Output valid signal, active high                   |
| `control_out`          | Output   | 1 bit      | Control symbol output, active high for control words|



## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
