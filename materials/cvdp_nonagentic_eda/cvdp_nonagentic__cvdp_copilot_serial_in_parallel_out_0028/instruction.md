Modify the SystemVerilog testbench `sipo_top_tb` to integrate the functionality of the checker to test the `sipo_top` module. The testbench provided in the context already has  stimulus generator for various test cases. The purpose of the testbench checker is to verify the functionality of the `sipo_top` to ensure proper handling of data transmission, correct error detection and error correction to confirm that the computed results match the expected outputs as per the design specification.

## Design Specification
The `sipo_top` module functions as a Serial-In Parallel-Out (SIPO) shift register with Error Correction Code (ECC) support. It performs the following operations:
- **SIPO(shift register):**
    - Continuously shifts data when `shift_en` is active, based on the `SHIFT_DIRECTION`.
    - `SHIFT_DIRECTION` = 1 (Left shift).
    - `SHIFT_DIRECTION` = 0 (Right shift).
    - Generates a `done` signal when the shift operation is complete.
- **One bit ECC:**
    - Computes parity bits for ECC based on input data.
    - Calculates the syndrome to detect errors in `received` encoded data.
    - Corrects single-bit errors in the `received` encoded data.

## Testbench Requirements

**Parameter:**
- `DATA_WIDTH:` Width of the data to be shifted and processed. The default value is 16.
- `SHIFT_DIRECTION:` Determines the shift direction (1 for left, 0 for right). The default value is 1.
- `CODE_WIDTH:` `DATA_WIDTH` + $clog2(`DATA_WIDTH` + 1). Encoded width of data including parity bits for error correction.

**Inputs:**
- `clk(1-bit):` Clock signal that runs at a 50:50 duty cycle. Positive edge of the `clk` controls the design.
- `reset_n(1-bit):` Active HIGH synchronous reset. When HIGH, parallel_out will be zero.
- `sin(1- bit):` Serial input for the SIPO block.
- `shift_en:` Enables shifting in the SIPO block.
- `received([CODE_WIDTH-1:0]):` Received encoded data.

**Outputs:**
- `data_out([DATA_WIDTH-1:0]):` Corrected data output from the ECC block.
- `encoded([CODE_WIDTH-1:0]):` Encoded data output from ECC.
- `error_detected:` Indicates if an error was detected in the received data.
- `error_corrected:` Indicates if an error was corrected.

**Internal signals for Verification**
- `sin ([DATA_WIDTH-1:0]):` To randomize the `DATA_WIDTH` input.
- `expected_parallel_out([DATA_WIDTH-1:0]):` Stores expected output when `SHIFT_DIRECTION` = 0.
- `expected_parallel_out_1([DATA_WIDTH-1:0]):` Stores expected output when `SHIFT_DIRECTION` = 1.
- `expected_data_out([DATA_WIDTH-1:0]): ` Stores expected ECC corrected data for validation.
- `random_bit_position([31:0]):` Randomly selects a bit position for error injection to the `received` encoded data.
- `expected_corrected_ecc([CODE_WIDTH-1:0]):` ECC word after correction.
- `expected_error_detected:` Flag to indicate if an error was found.
- `expected_error_position:` Position of the detected error.

## Checker Requirements
- DUT instantiation as `uut`
- **Calculate_expected_out Task:**
    - Compute the following based on `SHIFT_DIRECTION`
       - `expected_parallel_out` for `SHIFT_DIRECTION` = 0
       - `expected_parallel_out_1` for `SHIFT_DIRECTION` = 1
- **Correct_ecc Task:**
    - Compute the expected ECC behavior:
        - `expected_data_out`, `expected_corrected_ecc`, `expected_error_detected`, `expected_error_position`, and `expected_error_position`, based on `received` input.
- **Shift_serial_data_no_error Task:**
    - Verify correctness without errors:
        - When `SHIFT_DIRECTION` = 0 and `done` is HIGH:
            - **Assert:** `sin` matches `expected_parallel_out`.
        - When `SHIFT_DIRECTION` = 1 and `done` is HIGH:
            - **Assert:** `sin` matches `expected_parallel_out`.
        - **Assert:** `expected_parallel_out == expected_data_out` (ECC corrected)
        - **Assert:** `encoded == received` (No error detection/correction should occur)
            - `assert(error_detected == 0)`
            - `assert(error_corrected == 0)`
    - Log results (pass/fail) for each test vector.
- **Shift_serial_data Task:**
    - Verify correctness with errors (controlled single-bit error injection)
        - Introduce controlled single-bit errors in `received` encoded data.
        - When `SHIFT_DIRECTION` = 0 and `done` is HIGH:
            - **Assert:** `sin` matches `expected_parallel_out`.
        - When `SHIFT_DIRECTION` = 1 and `done` is HIGH:
            - **Assert:** `sin` matches `expected_parallel_out`.
        - **Assert:** `expected_parallel_out == expected_data_out` (ECC corrected)
        - **Assert:** `encoded != received` (Indicates ECC correction)
            - assert(`error_detected` = 1) (Error detected).
            - assert(`error_corrected` = 1) (Single-bit error corrected).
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
