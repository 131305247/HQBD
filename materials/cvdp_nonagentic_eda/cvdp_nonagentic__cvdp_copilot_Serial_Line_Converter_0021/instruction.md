Modify the SystemVerilog testbench `tb_serial_line_code_converter` to integrate a checker that verifies the functionality of the `serial_line_code_converter` module. The testbench already includes a stimulus generator for various test cases. The purpose of the testbench checker is to ensure that the `serial_line_code_converter` correctly implements all eight distinct serial encoding modes and that all associated status outputs (such as the diagnostic bus and error flags) behave as specified in the design requirements.


## Design Specification

The Serial Line Code Converter module is responsible for transforming serial input data into different encoding schemes based on the selected mode. It supports various encoding techniques, including Non-Return-to-Zero (NRZ), Return-to-Zero (RZ), Differential, Inverted NRZ, Alternate Inversion, Parity-Added, Scrambled NRZ, and Edge-Triggered NRZ. The module ensures proper signal representation and error detection by monitoring the input and generating an appropriate serial output.

### 1. Clock Pulse Generation
- The module generates a clock pulse by dividing the system clock using the `CLK_DIV` parameter.
- This pulse is used for timing and certain encoding schemes like Return-to-Zero (RZ).

### 2. Previous Serial Input Tracking
- The module uses two registers, `prev_serial_in` and `prev_value`, to remember the current and previous values of `serial_in`.
- These values help detect edges or changes in the input signal for specific encoding modes.

### 3. Encoding Implementations

1. **NRZ (Non-Return-to-Zero)**:
   - Directly passes the `serial_in` value to the output.
  
2. **RZ (Return-to-Zero)**:
   - Outputs high  only during the clock pulse if `serial_in` is high.
  
3. **Differential Encoding**:
   - Outputs the XOR of the current and previous `serial_in` values.
  
4. **Inverted NRZ**:
   - Outputs the inverted value of `serial_in`.
  
5. **NRZ with Alternating Bit Inversion**:
   - Alternates between inverting and not inverting the `serial_in` value.
  
6. **Parity Bit Output (Odd Parity)**:
   - Generates a parity bit that ensures the total number of 1s in the data stream is odd.
  
7. **Scrambled NRZ**:
   - XORs `serial_in` with a bit from the clock counter to create a scrambled output.
  
8. **Edge-Triggered NRZ**:
   - Outputs high only when there is a rising edge in the `serial_in` signal.

### 4. Enable Signal
- **Enable Signal Control**:
  - When disabled, the output is set to `0` and encoding is paused.
  - When enabled , the module performs encoding based on the selected mode.

### 5. Error Detection
- The module detects invalid values (`1'bx` or `1'bz`) in `serial_in`.
- If an error is found:
  - The `error_flag` is set to `1`.
  - The `error_counter` increments to track the total number of errors.

### 6. Diagnostic Output Bus
The `diagnostic_bus` is a 16-bit output signal that provides detailed real-time status and debug information about the module's operation. Each bit or group of bits serves a specific purpose:
  - **[15:13]**: Current encoding mode. Indicates the selected encoding mode is applied to the `serial_in` signal.
  - **[12]**: Error flag. Signals whether an error (`1'bx` or `1'bz`) has been detected.
  - **[11:4]**: Error counter. An 8-bit counter that tracks the total number of errors detected in `serial_in`.
  - **[3]**: Clock divider pulse. It indicates the current state of the clock pulse.
  - **[2]**: Encoded output. Reflects the current output of the selected encoding scheme.
  - **[1]**: NRZ with Alternating Bit Inversion output. Shows the output of the NRZ encoding with alternating bit inversion.
  - **[0]**: Parity bit output. Displays the computed odd parity bit for the input signal.

## Testbench Components

### Parameters:
- **CLK_DIV**: Specifies the clock division factor for generating a clock pulse used in timing-specific encodings. The default value is 16, and it must be a positive integer greater than or equal to 2

### Inputs:
- **clk**: System clock signal. The design operates synchronously with the rising edge of `clk`.
- **reset_n**: Active-low asynchronous reset signal. When asserted low, it resets all internal states and outputs.
- **serial_in**: Input signal carrying the serial data stream to be encoded according to the selected mode.
- **enable**: Enable signal to activate or deactivate the module's functionality; when low, the module outputs are disabled.
- **mode [2:0]**: A 3-bit input that determines the encoding mode. Possible values:
  - `000`: NRZ (Non-Return-to-Zero).
  - `001`: RZ (Return-to-Zero).
  - `010`: Differential Encoding.
  - `011`: Inverted NRZ.
  - `100`: NRZ with Alternating Bit Inversion.
  - `101`: Parity Bit Output (Odd Parity).
  - `110`: Scrambled NRZ.
  - `111`: Edge-Triggered NRZ.

### Outputs:
- **serial_out**: Encoded output signal. The encoding applied to `serial_in` is determined by the value of the `mode` input. The output updates on every clock cycle based on the selected encoding method.
- **error_flag**: Flag output indicating the presence of an error, set when `serial_in` is invalid (`1'bx` or `1'bz`).
- **diagnostic_bus [15:0]**: A diagnostic bus providing debug and status information.

---
## Checker Requirements

A dedicated checker as to be implemented in the testbench to verify the correctness of the output signals from the DUT (Device Under Test). The verification process ensures that the module adheres to expected behavior by validating outputs, error conditions, and diagnostic bus values.

### 1. Output Verification

- Compares the module’s output with the expected value.
- If there is a mismatch, an error is reported along with relevant details like the test feature, iteration number, and time.
- If the output is correct, a success message is displayed.

### 2. Enable Behavior Check

- Ensures that when the module is disabled, it remains inactive.
- If the module still produces an output or raises an error, an error message is logged.
- When enabled, the module should function normally without unexpected errors.

### 3. Error Flag Handling

- Detects whether the module properly identifies invalid inputs.
- If an invalid input is given, the module should raise an error flag.
- If the input is valid, the error flag should remain inactive.
- Any incorrect behavior triggers an error log.

### 4. Diagnostic Bus Validation

- Verifies that the diagnostic bus accurately represents the module’s operating state.
- Checks whether the module’s mode, error status, and error counter are correctly reflected.
- Ensures that when the module is disabled, the diagnostic bus remains inactive.
- Any mismatch in expected and actual diagnostic values results in an error log.

### Verification and Reporting

- Each check runs automatically during the simulation.
- If all conditions match expectations, the test case passes, and a confirmation message is printed.
- If any condition fails, an error is logged, showing what was expected versus what was observed.
- The system tracks test results, helping in debugging and ensuring the module works as intended.

---

## Deliverables

1. **Complete SystemVerilog Testbench Code**
   - DUT Instantiation: Correct parameterization and signal connections.
   - Clock & Reset Logic: Proper clock generation and reset handling.
   - Encoding Mode Tests: Validation of all 8 encoding modes.
   - Enable & Error Handling Tests: Verification of module behavior.
   - Diagnostic Bus Tests: Check diagnostic signal correctness.
   - Assertions & Logging: Detailed error messages and pass/fail tracking.
   - Waveform & Log Files: VCD output for post-simulation debugging.

2. **Example Outputs**
   - For each test case, the testbench should:
     - Verify that `serial_out` behaves as expected.
     - Confirm that `error_flag` is asserted correctly for invalid input.
     - Ensure that `diagnostic_bus` correctly represents the module state.
     - Log results in a structured format.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
