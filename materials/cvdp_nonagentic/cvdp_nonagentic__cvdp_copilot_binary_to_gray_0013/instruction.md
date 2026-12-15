The `binary_to_gray` module is designed to convert an N-bit binary input into its N-bit Gray code equivalent using combinational logic. The module applies the XOR transformation to generate the Gray code output, ensuring that only one bit changes between consecutive values.

Perform a LINT code review on the `binary_to_gray` module, addressing the following issues to provide clean synthesizable RTL code.

  - Multi-Driven Signal Issues.
    Identify and resolve any signals driven from multiple sources, which can lead to unpredictable behavior.
  - Unused Signal.
    Identify and remove signals that are declared but never used in the design.
  - Incorrect Procedural Assignment.
    Avoid using procedural and continuous assignments for the same signal.
  - Mismatched Signal Types
    Ensure that signal types are correctly defined to match their usage in the design.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
