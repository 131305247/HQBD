Can you generate SystemVerilog assertions to validate the behavior and specifications of the `serial_line_code_converter` module based on the design specifications provided? Please ensure that your assertions include clear error messages for simulation failures and follow industry standards for concise, effective verification.

## Interface

### Parameters
- **`CLK_DIV`**: Specifies the clock divider for generating clk_pulse. The default value is 16. It must be a positive integer greater than or equal to 2.

### Inputs
- **`clk`**: System clock signal. The design operates synchronously with the rising edge of `clk`.
- **`reset_n`**: Active-low asynchronous reset signal. When asserted low, it resets all internal states and outputs.
- **`serial_in`**: Input signal carrying the serial data stream to be encoded according to the selected mode.
- **`mode [2:0] `**: A 3-bit input that determines the encoding mode. Possible values:
  - `000`: NRZ (Non-Return-to-Zero).
  - `001`: RZ (Return-to-Zero).
  - `010`: Differential Encoding.
  - `011`: Inverted NRZ.
  - `100`: NRZ with Alternating Bit Inversion.
  - `101`: Parity Bit Output (Odd Parity).
  - `110`: Scrambled NRZ.
  - `111`: Edge-Triggered NRZ.

### Outputs
- **`serial_out`**: Encoded output signal. The encoding applied to `serial_in` is determined by the value of the `mode` input. The output updates on every clock cycle based on the selected encoding method.

## Design Specifications

The module implements several encoding schemes and uses internal signals and registers to capture previous input values, generate a clock pulse via a divider, and compute various encoded outputs:

### Clock Divider and Sampling Pulse:

- A counter increments on each clock cycle and resets when it reaches CLK_DIV - 1.
- A sampling pulse is generated high for one clock cycle when the counter resets; this pulse is used for the Return-to-Zero mode.

### Edge Detection and Input History:

- The module captures previous values of serial_in in registers (prev_value and prev_serial_in) to facilitate edge detection and differential encoding.

### Encoding Implementations
1. **NRZ (Non-Return-to-Zero)**: Direct pass-through of `serial_in`.
2. **RZ (Return-to-Zero)**: Outputs high only during the first half of the clock cycle when `serial_in` is high.
3. **Differential Encoding**: Outputs the XOR of the current and previous serial input.
4. **Inverted NRZ**: Outputs the inverted value of `serial_in`.
5. **NRZ with Alternating Bit Inversion**: Inverts every alternate bit of `serial_in`.
6. **Parity Bit Output (Odd Parity)**: Generates an odd parity bit based on the serial input.
7. **Scrambled NRZ**: XORs `serial_in` with the least significant bit of the clock counter for scrambling.
8. **Edge-Triggered NRZ**: Detects rising edges of `serial_in` and outputs accordingly.

## Assertion Requirements

Develop a set of SystemVerilog assertions to validate the following behaviors: All assertions are evaluated on the rising edge of clk and assertions are disabled when reset_n is low.

#### NRZ Mode (3'b000):
- **Condition**: Mode is `3'b000`.
- **Expected Behavior**: `serial_out` must equal the current sampled value of `serial_in`.

#### Return-to-Zero (RZ) Mode (3'b001):
- **Condition**: Mode is `3'b001`.
- **Expected Behavior**: `serial_out` must equal the logical AND of `serial_in` and `clk_pulse`.

#### Differential Encoding Mode (3'b010):
- **Condition**: Mode is `3'b010`.
- **Expected Behavior**: `serial_out` must be the XOR of the current `serial_in` and its previous state.

#### Inverted NRZ Mode (3'b011):
- **Condition**: Mode is `3'b011`.
- **Expected Behavior**: `serial_out` must equal the inverted `serial_in`.

#### Alternating Inversion Mode (3'b100):
- **Condition**: Mode is `3'b100`.
- **Expected Behavior**: `serial_out` must alternate between `serial_in` and its inverted value on successive clock cycles.

#### Parity Mode (3'b101):
- **Condition**: Mode is `3'b101`.
- **Expected Behavior**: `serial_out` should equal the XOR of `serial_in` and the accumulated parity bit.

#### Scrambled NRZ Mode (3'b110):
- **Condition**: Mode is `3'b110`.
- **Expected Behavior**: `serial_out` must equal the XOR of `serial_in` and the least-significant bit of the clock divider counter.

#### Edge-Triggered NRZ Mode (3'b111):
- **Condition**: Mode is `3'b111`.
- **Expected Behavior**: `serial_out` must be high only when a rising edge is detected on `serial_in`.

Can you add SystemVerilog assertions to this RTL design to validate all of the specified behaviors and ensure that each encoding mode operates according to the detailed specifications? Please include descriptive error messages for any simulation failures and follow industry standards for concise, effective verification.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
