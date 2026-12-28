Modify the SystemVerilog testbench `sipo_top_tb` to integrate the functionality of the checker to test the `sipo_top` module. The testbench provided in the context already has stimulus generator for various test cases. The purpose of the testbench checker is to verify the functionality of the `sipo_top` to ensure proper handling of data transmission, correct error detection and error correction to confirm that the computed results match the expected outputs as per the design specification.

## Design Specification
The `sipo_top` module functions as a Serial-In Parallel-Out (SIPO) shift register, Error Correction Code (ECC) and CRC Generation support. It performs the following operations:

- **SIPO(shift register):**
    - Continuously shifts data when shift_en is active, based on the `SHIFT_DIRECTION`.
        - `SHIFT_DIRECTION` = 1 (Left shift).
        - `SHIFT_DIRECTION` = 0 (Right shift).
    - Generates a `done` signal when the shift operation is complete.
- **One bit ECC:**
    - Computes parity bits for ECC based on input data.
    - Calculates the syndrome to detect errors in received encoded data.
    - Corrects single-bit errors in the received encoded data.
- **CRC Generator(`crc_generator`):**
    - To compute the CRC for `data_in` using a given polynomial (`POLY`).
## Testbench Requirements
**Parameters:**

- `DATA_WIDTH:` The width of the data is to be shifted and processed. The default value is 16.
- `SHIFT_DIRECTION:` Determines the shift direction (1 for left, 0 for right). The default value is 1.
- `CODE_WIDTH:` `DATA_WIDTH` + $clog2(`DATA_WIDTH` + 1). Encoded width of data including parity bits for error correction.
- `CRC_WIDTH:` (`DATA_WIDTH`)/2.
- `POLY:` Default vale is 8'b10101010.

**Inputs:**

- `clk(1-bit):` Clock signal that runs at a 50:50 duty cycle. Positive edge of the `clk` controls the design.
- `reset_n(1-bit):` Active HIGH synchronous reset. When HIGH, parallel_out will be zero.
- `serial_in(1- bit):` Serial input for the SIPO block.
- `shift_en(1-bit):` Enables shifting in the SIPO block.
- `received([CODE_WIDTH-1:0]):` Received encoded data.
- `received_crc([CODE_WIDTH-1:0]):` Received the crc data.


**Outputs:**

- `data_out([DATA_WIDTH-1:0]):` Corrected data output from the ECC block.
- `encoded([CODE_WIDTH-1:0]):` Encoded data output from ECC.
- `done(1-bit):` To indicates the transaction complete.
- `error_detected(1-bit):` Indicates if an error was detected in the received data.
- `error_corrected(1-bit):` Indicates if an error was corrected.
- `crc_out([CRC_WIDTH-1:0]):` CRC output for input data.
- `crc_error(1-bit):` CRC error.

**Internal signals for Verification:**

- `sin ([DATA_WIDTH-1:0]):` To randomize the DATA_WIDTH input.
- `expected_parallel_out([DATA_WIDTH-1:0]):` Stores expected output when `SHIFT_DIRECTION` = 0.
- `expected_parallel_out_1([DATA_WIDTH-1:0]):` Stores expected output when `SHIFT_DIRECTION` = 1.
- `expected_data_out([DATA_WIDTH-1:0]):`  Stores expected ECC corrected data for validation.
- `random_bit_position([31:0]):` Randomly selects a bit position for error injection to the received encoded data.
- `expected_corrected_ecc([CODE_WIDTH-1:0]):` ECC word after correction.
- `expected_error_detected(1-bit):` Flag to indicate if an error was found.
- `expected_error_position[31:0]:` Position of the detected error.
- `expected_crc_out([CRC_WIDTH-1:0]):` Stores the expected_crc_out.
- `random_bit_position_crc[31:0]:` Randomly selects a bit position for error injection to the received_crc.

## Checker Requirements
- DUT instantiation as uut.
- **Calculate_expected_out Task:**
    - Compute the following based on `SHIFT_DIRECTION`
       - `expected_parallel_out` for `SHIFT_DIRECTION` = 0
       - `expected_parallel_out_1` for `SHIFT_DIRECTION` = 1
- **Correct_ecc Task:**
    - Compute the expected ECC behavior
        - `expected_data_out`, `expected_corrected_ecc`, `expected_error_detected`, and `expected_error_position`, based on `received `input.
- **compute_expected_crc Task:**
    - Compute the `expected_crc_out` based on  `expected_parallel_out`.
- **Shift_serial_data_no_error Task:**
    - Verify correctness without errors
    - When `SHIFT_DIRECTION` = 0 and `done` is HIGH
        - **Assert:** `sin` matches `expected_parallel_out`.
    - When `SHIFT_DIRECTION` = 1 and `done` is HIGH
        - **Assert:** `sin` matches `expected_parallel_out_1`.
    - **Assert:** `data_out` == `expected_data_out` (ECC corrected)
    - **Assert:** `encoded` == `received` (No error detection/correction should occur)
        - assert(`error_detected` == 0)
        - assert(`error_corrected` == 0)
    - If `crc_out` == `received_crc`
        - assert(`crc_error` == 0).
    - Log results (pass/fail) for each test vector.
- **Shift_serial_data Task:**
    - Verify correctness with errors (controlled single-bit error injection)
    - Introduce controlled single-bit errors in `received` encoded data in the range of 0 to (`DATA_WIDTH`)-1
    - Introduce a single bit error in the `received_crc` data in the range of 0 to (`CRC_WIDTH`)- 1
    - When `SHIFT_DIRECTION` = 0 and done is HIGH
        - **Assert:** `sin` matches `expected_parallel_out`.
    - When `SHIFT_DIRECTION` = 1 and done is HIGH
        - **Assert:** `sin` matches `expected_parallel_out_1`.
    - **Assert:** `data_out` == `expected_data_out` (ECC corrected)
    - **Assert:** `encoded` != `received` (Indicates ECC correction)
        - assert(`error_detected` = 1) (Error detected).
        - assert(`error_corrected` = 1) (Single-bit error corrected).    
    - If `crc_out` != `received_crc`
        - assert(`crc_error` == 1).
    - Log results (pass/fail) for each test vector.
- Ensure that the checker operates on all the stimulus-generated test cases.
## Deliverables
Provide a modified SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `sipo_top` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
