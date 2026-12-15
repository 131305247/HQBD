Can you generate SystemVerilog assertions to validate the behavior and specifications of the Serial-In Parallel-Out (sipo_top) shift register that integrates a `serial_in_parallel_out_8bit`, `onebit_ecc` and CRC Generator(`crc_generator`) . The module details and design requirements for assertion development are outlined below.

## **Specifications**
### Interface:
**Parameter:**
- `DATA_WIDTH`: Width of the data (default: 16).  
- `SHIFT_DIRECTION`: Shift direction (`1` = left, `0` = right).  
- `CODE_WIDTH`: `DATA_WIDTH + $clog2(DATA_WIDTH + 1)`.  
- `CRC_WIDTH`: Width of the CRC (`DATA_WIDTH/2`).  
- `POLY`: Polynomial used for CRC computation. Default is 8'b10101010

### **Inputs**
- `clk` (1-bit): Clock signal that runs at a 50:50 duty cycle. The positive edge of the clk controls the design.  
- `reset_n` (1-bit): Active LOW asynchronous reset.  
- `serial_in` (1-bit): Serial input data.  
- `shift_en` (1-bit): Shift enable signal.  
- `received ([CODE_WIDTH-1:0])`: Received encoded data.  
- `received_crc ([CRC_WIDTH-1:0])`: Received CRC value.

### **Outputs**
- `done` (1-bit): Shift completion signal.  
- `data_out ([DATA_WIDTH-1:0])`: ECC-corrected data output.  
- `encoded ([CODE_WIDTH-1:0])`: ECC-encoded data.  
- `error_detected` (1-bit): Error detection flag.  
- `error_corrected` (1-bit): Error correction flag.  
- `crc_out ([CRC_WIDTH-1:0])`: Generated CRC output.  
- `crc_error` (1-bit): CRC error detected flag.

## **Behavioral Requirements**
### **1. Serial-In Parallel-Out (`serial_in_parallel_out_8bit`)**
- Shifts data when `shift_en` is HIGH.  
- Asserts `done` when `DATA_WIDTH` bits are received.  
- Shifts **left** if `SHIFT_DIRECTION = 1`, **right** if `SHIFT_DIRECTION = 0`.  

### **2. One-Bit ECC(`onebit_ecc`)**
- Calculate parity bits during encoding and insert them into the appropriate positions.
- Extract and output the corrected data.
- Detects single-bit errors (`error_detected`).  
- Corrects single-bit errors (`error_corrected`).  

### **3. CRC Generator(`crc_generator`)**
- Computes CRC using the given polynomial (`POLY`).
- Updates CRC sequentially with each input bit.
- Outputs the CRC checksum (crc_out).

## **Assertion Requirements**
To validate the design, implement the following SystemVerilog **assertions**:

1. **ECC Error Correction Validity:**  
   - Ensure that if an error is detected, it gets corrected (`error_corrected=1`).

2. **ECC Data Integrity  Check:**  
   - Validate that `data_out` correctly reconstructs the original data_in when there is no error.

3. **ECC Error-Free Behavior Check:**  
   - Ensure that if `received` matches `encoded`, `error_detected` and `error_corrected` remain 0.

4. **Left Shift Verification:**  
   - Ensure that when shifting is enabled and `SHIFT_DIRECTION=1`, the serial input correctly propagates into `parallel_out.

5. **Reset Behavior Verification:**  
   - Ensure that when `reset_n=0`, `parallel_out`, `shift_count`, and `done` reset to 0.
  
6. **CRC Match Check:**  
   - Ensure that if `crc_out` matches `received_crc`, `crc_error` is 0.

7. **CRC Mismatch Detection:**  
   - Verify that when `crc_out` mismatches `received_crc`, `crc_error` is set to 1.

---
Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.






## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
