Can you add assertions in the RTL design of the `static_branch_predict` module to ensure its correct functionality during simulation? The assertions should specifically validate the branch target and branch-taken signals, and they must trigger clear error messages when any violation occurs.

The assertions should cover the following conditions:

**1. Branch Target (`predict_branch_pc_o`) Validation**:
At every clock cycle, after a 10-time unit delay, the predicted branch PC (`predict_branch_pc_o`) must equal the sum of `fetch_pc_i` and the computed branch immediate (`branch_imm`). If this equality is not met, the assertion should trigger an error message displaying the expected value (`i.e.,fetch_pc_i + branch_imm`)  versus the actual  `predict_branch_pc_o` that  does not match.

**2. Branch Taken (`predict_branch_taken_o`) Validation**:
At every clock cycle, after 10-time units delay, the branch is taken signal (`predict_branch_taken_o)` must equal the result of the logical AND of `fetch_valid_i` and the logical OR of `instr_jal`, `instr_jalr`, `instr_cj`, `instr_b_taken`. If this condition is violated, the assertion should trigger an error message showing the expected outcome versus the actual `predict_branch_taken_o` does not match.

Following should be the interface of the RTL design of the Static Branch Predict module named `static_branch_predict`.
## Interface:
### **Inputs**:
- `clk (1-bit)`: Clock signal for executing the assertions.
- `fetch_rdata_i (32-bit,[31:0])`: Instruction fetched from the fetch stage.
- `fetch_pc_i (32-bit,[31:0])`: Program counter corresponding to the fetched instruction.
- `register_addr_i (32-bit,[31:0])`: Register address or value used for the immediate value for JALR instruction.
- `fetch_valid_i (1-bit)`: Indicates that the fetch stage has provided a valid instruction.

### **Outputs**:
- `predict_branch_taken_o (1-bit)`: Indicates whether the branch is predicted to be taken.
- `predict_branch_pc_o (32-bit,[31:0])`: The calculated branch target PC based on the immediate value for each branch instruction.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
