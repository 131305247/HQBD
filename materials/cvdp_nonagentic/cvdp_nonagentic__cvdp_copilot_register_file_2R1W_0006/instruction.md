Modify the `cvdp_copilot_register_file_2R1W` SystemVerilog module to add a **Built-In Self-Test (BIST)** feature, enhancing fault detection within the register file. The BIST feature should allow the module to perform automatic testing during test mode to verify the integrity of the stored data.

### BIST Specifications

1. **BIST Control Signals:**
   - **test_mode**: Activates the BIST when asserted high.
   - **bist_done**: Indicates the completion of the BIST sequence.
   - **bist_fail**: Flags any mismatches or failures detected during the BIST.

2. **BIST Process:**
   - The BIST should execute the following phases:
     - **Write Phase**: Writes a known pattern to each register location.
     - **Read Phase**: Reads and verifies the data against the expected pattern.
   - The BIST sequence should halt at the **DONE** state if all registers pass, otherwise setting `bist_fail` if any data mismatch is detected.

### Updated Module Specifications

- The module retains dual-read, single-write functionality with parameterizable `DATA_WIDTH` and `DEPTH` settings.
- **Inputs:**
  - `clk`, `resetn`, `test_mode`, `din`, `wad1`, `wen1`, `rad1`, `rad2`, `ren1`, `ren2`.
- **Outputs:**
  - `dout1`, `dout2`, `collision`, `bist_done`, `bist_fail`.

### Constraints & Edge Cases

1. **BIST Activation:** Normal operations should be disabled when `test_mode` is asserted.
2. **Sequential Phases:** Ensure that the BIST completes all steps for thorough validation before signaling `bist_done`.

**Example Timing Diagram**:

```json
{ "signal": [
  { "name": "clk",           "wave": "p................." },
  { "name": "test_mode",     "wave": "0.1...............", "data": ["", "Activate"] },
  { "name": "bist_state",    "wave": "x.3.3.3.3.3.3.3.3.3", "data": ["", "WRITE", "WRITE", "WRITE", "READ", "READ", "READ", "READ", "DONE"] },
  { "name": "bist_addr",     "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["", "0", "1", "2", "0", "1", "2", "3", ""] },
  { "name": "bist_pattern",  "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["", "0", "1", "2", "0", "1", "2", "3", ""] },
  { "name": "rf_mem[bist_addr]", "wave": "x.x.x.x.x.x.x.x.x", "data": ["", "Write 0", "Write 1", "Write 2", "Read 0", "Read 1", "Read 2", "Read 3", ""] },
  { "name": "read_data_reg", "wave": "x.x.x.x.=.=.=.=.=.x", "data": ["", "", "", "", "X", "0", "1", "2", ""] },
  { "name": "expected_pattern_reg", "wave": "x.x.x.x.=.=.=.=.x", "data": ["", "", "", "", "X", "0", "1", "2", ""] },
  { "name": "Comparison",    "wave": "x.x.x.x.x.0.0.0.0.x", "data": ["", "", "", "", "", "Pass", "Pass", "Pass", ""] },
  { "name": "bist_compare_fail", "wave": "0................." },
  { "name": "bist_done",     "wave": "0...............1." },
  { "name": "bist_fail",     "wave": "0...............0." }
]}
```

Design and incorporate the BIST logic to ensure the register file’s self-testing capability while maintaining standard operations outside of `test_mode`.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
