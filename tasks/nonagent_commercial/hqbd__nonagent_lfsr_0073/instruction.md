Can you add immediate assertions in the RTL design of the `lfsr_16bit` module to ensure its correct functionality during simulation? The assertions should validate the correct operation of the LFSR (Linear Feedback Shift Register), ensuring that:
  - The weight input remains within the valid range (`0 to 15`).
  - The `lfsr_out` output is not stuck at all 0s (`16'h0000`), which would indicate a failure in the shifting process.

___
### Key Assertions
**1. Valid weight Input Range**
  - Condition:
    - The weight signal should always remain within the 4-bit valid range (`0000 to 1111`).
    - If weight is less than `0000` or greater than `1111`, an error message should be displayed.

  - Failure Handling:
    - If weight is out of range, an error message should be printed to indicate whether the value exceeded the limit or dropped below the minimum range.

##
**2. LFSR Should Not Be Stuck at 16'h0000**
  - Condition:
    - After reset is deasserted (`reset = 0`), `lfsr_out` should not remain at `16'h0000` indefinitely.
    - This ensures that the LFSR is not stuck in a non-random state and continues to shift correctly.

  - Failure Handling:
    - If `lfsr_out` remains at `16'h0000`, an error message should be displayed to indicate that the LFSR is not shifting properly.
___
### Implementation Requirements
**1. Placement**
  - The assertions must be inside the RTL module (`lfsr_16bit`) to validate real-time behavior during simulation.

**2. Immediate Assertions**
  - Uses `assert()` inside an `always` block to catch errors during execution.

**3. Failure Handling**
  - If an assertion fails, the simulation should:
    - Display debugging information (`$display`).
    - Indicate the incorrect behavior.
    - Help identify issues related to invalid weight values or LFSR getting stuck.

##
### Interface
**PARAMETER**
  - `WIDTH`: Defines the bit width of the LFSR (`Default: 16`).

**INPUTS**
  - `clock`: System clock input that synchronizes state transitions, ensuring the LFSR shifts on every rising edge..
  - `reset`: An active-high signal that initializes `lfsr_out` with `lfsr_seed`, ensuring a known starting state before normal operation..
  - `lfsr_seed [15:0]`: Initial seed value for the LFSR.
  - `sel`: Select signal for `NAND` or `NOR` operation (`0: NOR`, `1: NAND`).
  - `dir`: Direction control (`0: LSB to MSB`, `1: MSB to LSB`).
  - `weight [3:0]`: Controls the weight applied to feedback logic.

**OUTPUT**
  - `lfsr_new [15:0]`: Updated LFSR value after each shift cycle.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
