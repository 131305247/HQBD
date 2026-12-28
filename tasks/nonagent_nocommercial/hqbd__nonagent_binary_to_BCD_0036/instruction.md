The `binary_to_bcd` module is designed to convert an 8-bit binary input into a 12-bit BCD (Binary-Coded Decimal) output using the Double Dabble algorithm. The module processes the binary input bit by bit, shifting and adjusting BCD digits to ensure correct decimal representation.

Perform a LINT code review on the `binary_to_bcd` module, addressing the following issues:

  - Width Mismatch
    Identify and correct instances where signal assignments or operations involve mismatched bit-widths.
  - Unused Signals
    Identify and remove any signals that are declared but never used in the design

Provide clean RTL without Lint errors in the response.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
