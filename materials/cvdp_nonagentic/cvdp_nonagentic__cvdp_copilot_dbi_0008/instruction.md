Modify the module `dbi_enc` to incorporate enable pin for enabling and disabling data bus inversion operation. 


### Additional Requirements
- **Inputs:**
  - `dbi_enable`: Input signal indicating when to enable and disable 'data bus inversion' operation.

### Expected Behavior

1. when `dbi_enable` pin is high, the module should operate normally if `dbi_enable` is low then the module passes the input without any operation after a clock cycle and the `dbi_cntrl[4:0]` output signal will be 00000.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
