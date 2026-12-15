Improve the given System Verilog module named `bcd_to_excess_3`. It must incorporate additional functionalities, including parity calculation, error detection for invalid inputs, and detailed error reporting.

## Design Specification

**Module Name**:  
`bcd_to_excess_3`
### Inputs
- **`clk`**: Clock signal for synchronous operation.
- **`rst`**: Reset signal for synchronous reset (active high).
- **`enable`**: Enable the signal to control the module operation.
- **`bcd [3:0]`**: 4-bit Binary-Coded Decimal input.

### Outputs
- **`excess3 [3:0]`**: 4-bit Excess-3 code output.
- **`error`**: Error flag indicating invalid BCD input.
- **`parity`**: The parity bit is calculated as the XOR of all bits in the BCD input.
- **`error_code [1:0]`**: Error code indicating the nature of the error:
  - `00`: No error (valid input).
  - `01`: Input is out of BCD range (invalid input).

---

## Behavioral Description

1. The module operates synchronously on the rising edge of the `clk` signal.
2. When the `rst` signal is high, the module resets all outputs to their default states:
   - `excess3` = `4'b0000`
   - `error` = `1'b0`
   - `parity` = `1'b0`
   - `error_code` = `2'b00`
3. If `enable` is asserted:
   - The module checks the validity of the `bcd` input.
   - If valid (0–9), the module computes the Excess-3 equivalent and sets the `parity` bit.
   - If invalid, the module:
     - Sets `excess3` to `4'b0000`.
     - Asserts the `error` flag.
     - Sets the `error_code` to `2'b01`.

---

## Edge Cases

- **Invalid Input**: If the `bcd` input is any binary value representing `10` to `15`, the module should set `excess3` to `0` and assert `error`.
- **Valid Range Handling**: For BCD inputs within the valid range (`0` to `9`), the `error` flag should be cleared (`0`), and `excess3` should provide the correct Excess-3 code.
-  Ensure the module behaves correctly when `enable` is de-asserted.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
