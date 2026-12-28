The current serial_line_code_converter module is the foundation for a versatile serial line encoding converter. It encapsulates the logic for handling multiple encoder schemes based on a mode selector. This module is designed to accommodate various encoding methods, providing flexibility in adapting to different serial input signal requirements.

## Modification Requirements
Modify the RTL design by incorporating an enable signal to control the module's functionality, expanding error detection mechanisms, and improving diagnostic output through a 16-bit diagnostic bus. When the enable signal is active, the module should dynamically select the encoding scheme based on the mode selector, provide real-time status updates through the diagnostic bus, and trigger error detection mechanisms, including an error_flag and an incrementing error_counter, in case of invalid serial inputs The updated module must meet the following requirements:

## Interface Specification

### Module Name
The module must be named `serial_line_code_converter`.

### Parameters
- **CLK_DIV**: Specifies the clock division factor for generating a clock pulse used in timing-specific encodings. The default value is 16, and it must be a positive integer greater than or equal to 2
### Inputs
- **clk**: System clock signal. The design operates synchronously with the rising edge of `clk`.
- **reset_n**: Active-low asynchronous reset signal. When asserted low, it resets all internal states and outputs.
- **serial_in**: Input signal carrying the serial data stream to be encoded according to the selected mode.
- **enable**: Enable signal to activate or deactivate the module's functionality; when low, the module outputs are disabled.
- **[2:0] mode**: A 3-bit input that determines the encoding mode. Possible values:
  - `000`: NRZ (Non-Return-to-Zero).
  - `001`: RZ (Return-to-Zero).
  - `010`: Differential Encoding.
  - `011`: Inverted NRZ.
  - `100`: NRZ with Alternating Bit Inversion.
  - `101`: Parity Bit Output (Odd Parity).
  - `110`: Scrambled NRZ.
  - `111`: Edge-Triggered NRZ.

### Outputs
- **serial_out**: Encoded output signal. The encoding applied to `serial_in` is determined by the value of the `mode` input. The output updates on every clock cycle based on the selected encoding method.
- **error_flag**: Flag output indicating the presence of an error, set when `serial_in` is invalid (`1'bx` or `1'bz`).
- **diagnostic_bus ([15:0])**: Diagnostic output bus providing real-time status and debug information:
  - **[15:13]**: Current encoding mode. Indicates the selected encoding mode is applied to the `serial_in` signal.
  - **[12]**: Error flag. Signals whether an error (`1'bx` or `1'bz`) has been detected.
  - **[11:4]**: Error counter. An 8-bit counter that tracks the total number of errors detected in `serial_in`.
  - **[3]**: Clock divider pulse. It indicates the current state of the clock pulse.
  - **[2]**: Encoded output. Reflects the current output of the selected encoding scheme.
  - **[1]**: NRZ with Alternating Bit Inversion output. Shows the output of the NRZ encoding with alternating bit inversion.
  - **[0]**: Parity bit output. Displays the computed odd parity bit for the input signal.

## Behavioral Definitions 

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
- **[15:13]**: Current encoding mode. Represents the 3-bit `mode` selector.
- **[12]**: Error flag. Indicates if an error (`1'bx` or `1'bz`) has been detected during operation.
- **[11:4]**: Error counter. An 8-bit counter that tracks the total number of invalid `serial_in` values encountered.
- **[3]**: Clock pulse status. Shows the state of the clk_pulse.
- **[2]**: Encoded output. Displays the real-time value of the encoded output.
- **[1]**: Alternating bit inversion output. Shows the output of the NRZ with alternating bit inversion.
- **[0]**: Parity bit output. Displays the computed odd parity bit.

## Timing and Synchronization
- All operations are synchronized with the rising edge of `clk`, ensuring consistent timing for data processing.
- The asynchronous reset initializes all states and outputs to their default values when asserted low (`0`).
- The clock pulse is generated by dividing the clock using a counter, resetting after `CLK_DIV - 1`.

## Constraints and Edge Cases
- The clock divider parameter (`CLK_DIV`) must be greater than 1 to ensure a valid clock pulse is generated.
- Only 3-bit mode values (`000` to `111`) are valid; any invalid mode defaults the `serial_out` to `0`.
- The module only processes data when `enable` is high; otherwise, the outputs are forced to `0`.
- Reset behavior ensures all internal states and outputs are immediately re-initialized upon the assertion of `reset_n`.
- Invalid `serial_in` values (`1'bx` or `1'bz`) are flagged as errors, incrementing the `error_counter` for diagnostics.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
