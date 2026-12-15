Create an SVA Assertion for Counter Overflow Reset in `ahb_clock_counter`

## Description
We need a **SystemVerilog Assertion (SVA)** to validate the behavior of the `COUNTER` in the `ahb_clock_counter` module. Specifically, the assertion should ensure that when the counter reaches the `max_count` value, it resets to `0` on the next clock cycle if the `enable` signal is active.

## Assertion Details
The assertion should follow these conditions:
- It should trigger on the rising edge of `HCLK`.
- It must be disabled when `HRESETn` is de-asserted.
- The `COUNTER` should reset to `0` once it reaches the value of `max_count` and `enable` is active.

## Expected Behavior
If the property fails, the assertion should report the current values of `COUNTER` and `max_count` to help debug the issue.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
