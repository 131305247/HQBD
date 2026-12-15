Can you add SystemVerilog assertions to verify the behavior and correctness of the `nbit_swizzling_top` module. The assertions will ensure functional accuracy, detect errors, and confirm adherence to the expected design specifications.
## Specifications
### Interface:
**Parameters:**

- `DATA_WIDTH`: Width of input data. Default is 16.
- `CRC_WIDTH`:  Width of CRC output. (Default: DATA_WIDTH/2).
- `POLY`: CRC polynomial. (Default: 8'b11100110).
- `CODE_WIDTH (DATA_WIDTH + $clog2(DATA_WIDTH + 1))` : Width of Hamming-encoded data.

**Inputs:**

- `clk(1-bit)`:  Clock signal (active on the rising edge).
- `rst(1-bit)`:  Active-high reset signal.
- `data_in([DATA_WIDTH-1:0])`:  Input data.
- `sel [1:0]`: Selection signal for swizzling.
- `received ([CODE_WIDTH-1:0])`: Received ECC data.

**Outputs:**

- `data_out([DATA_WIDTH:0])`: Swizzled data with appended parity.
- `encoded([CODE_WIDTH-1:0])`:  Hamming-encoded data.
- `crc_out([CRC_WIDTH-1:0]`):  CRC output.
- `error_detected (1-bit)`:  Indicates ECC error detection.
- `error_corrected (1-bit)`:  Indicates if an error was corrected.
- `ecc_data_out([DATA_WIDTH-1:0])`: ECC-corrected output.

## Module Overview

The `nbit_swizzling_top` module integrates three key components:

- **n-bit Swizzling (`nbit_swizzling`):** Rearranges input data based on a 2-bit selection signal (`sel`).
- **ECC Generator (`one_bit_ecc`):** Implements Hamming encoding for error detection and correction.
- **CRC Generator (`crc_generator`):** Computes CRC for error detection using a given polynomial (`POLY`).

## Behavioral Specifications

**1. Swizzling Logic (nbit_swizzling)**

- Rearranges bits based on `sel`:
    - `2'b00`: Reverse the entire data.
    - `2'b01`: Reverse two halves separately.
    - `2'b10`: Reverse four quarters separately.
    - `2'b11`: Reverse eight segments separately.
- Appends a parity_bit (^data_in).

**2. ECC (`one_bit_ecc`)**

- Encodes input data into an extended Hamming code (`encoded`).
- Receives potentially corrupted data (`received`) and calculates syndrome bits.
- Detects single-bit errors and corrects them.
- Produces error flags (`error_detected` and `error_corrected`).
- Outputs the corrected data (`ecc_data_out`).

**3. CRC Computation(`crc_generator`)**

- Computes CRC using the given polynomial (`POLY`).
- Updates CRC sequentially with each input bit.
- Outputs the CRC checksum (`crc_out`).

## Assertion Requirements
**1. ECC Error Correction Assertion:**

- Ensures that when an error is detected (`error_detected == 1`), it is subsequently corrected (`error_corrected == 1`).

**2. ECC Data Correctness Assertion:**

- Ensures that when no errors are present (`encoded == received`), the data output remains unchanged (`data_out == ecc_data_out`).

**3. ECC Error Detection and Correction Check:**

- Ensures that when no errors exist (`encoded == received`), `error_detected` and `error_corrected` is set 0.

**4. Full reverse swizzling logic verification:**

- When `sel == 2'b00`, the entire bit sequence must be reversed, and the parity_bit must be appended at the `data_out([DATA_WIDTH])`.

**5. Swap halves swizzling logic verification:**

- When `sel == 2'b01`, the two halves of `data_in` must be reversed separately, and the parity_bit must be appended at the `data_out([DATA_WIDTH])`.

**6. Swap quarters swizzling logic verification:**

- When `sel == 2'b10`, the four quarters of `data_in` must be reversed separately, and the parity_bit must be appended at the `data_out([DATA_WIDTH])`.

**7. Swap eights swizzling logic verification:**

- When `sel == 2'b11`, the eight segments of `data_in` must be reversed separately, and the parity_bit must be appended at the `data_out([DATA_WIDTH])`.

**8. CRC Reset Check:**

- Ensures that when `rst` = 1, `crc_out` is set to 0.

**9. Data Width Consistency Check:**

- Ensures `data_in` and `crc_out` maintain their expected bit widths.
---
Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.





## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
