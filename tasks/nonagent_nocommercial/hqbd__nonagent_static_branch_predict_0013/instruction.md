Complete the given partial SystemVerilog code for a `static_branch_predict` module that predicts the behavior of branch instructions in a processor pipeline. The static branch predictor module analyzes incoming instructions and generates predictions on whether a branch will be taken or not. It calculates the predicted target address for branch instructions based on the instruction's opcode and immediate fields. The module supports various branch instruction formats such as JAL, JALR, B-type, CJ, and CB, and outputs the prediction results, including the branch taken flag and the predicted branch target address.

## Design Specification :
The `static_branch_predict` module predicts branch behavior in a processor pipeline using combinational logic. It identifies the type of branch instruction, calculates the immediate values for each branch type, and predicts whether the branch will be taken or not. The module supports multiple branch instruction types, including JAL, JALR, B-type, CJ, and CB.

- **Instruction Decoding:** The module decodes the fetched instruction (`fetch_rdata_i`) to identify the type of instruction and to calculate the appropriate immediate value. It handles JAL, JALR, B-type, CJ, and CB instructions.

- **Branch Prediction**: The module predicts whether the branch will be taken based on the instruction type and its immediate value. For JAL and JALR instructions, the branch is always predicted to be taken. For B-type branches, the prediction is based on the immediate value’s sign bit.

- **Branch Target Calculation**: The predicted branch target address is calculated by adding the computed immediate value to the current Program Counter (`fetch_pc_i`), which provides the next instruction address for the processor to fetch from in case the branch is taken.

## Instructions for Completing the Code:
### Immediate Calculation:

The module already includes the assignments for calculating the immediate values (`imm_jal_type`, `imm_jalr_type`, `imm_b_type`, `imm_cj_type`, `imm_cb_type`). 
 - For JAL instructions, the 20-bit immediate value is calculated using bit slicing and sign extension.
 - For JALR, the immediate value is calculated by adding the register address (`reg_addr`) to the 12-bit immediate.
 - For B-type, the immediate is constructed by sign-extending the bits and adjusting the instruction format as per the RISC-V specification.
 - For CJ and CB compressed instructions, the immediate values are extracted using the respective instruction format and sign extension.

### Branch Type Decoding:
Here the type of branch instruction is determined
- JAL: Check if the instruction's opcode (instr[6:0]) is 7'h6F for JAL.
- JALR: Check if the instruction's opcode (instr[6:0]) is 7'h67 for JALR.
- B-type Branch: The instruction is of type B if instr[6:0] == 7'h63. 
- CJ (Compressed Jump) and CB (Compressed Branch): For compressed instructions, check the appropriate bits in the instruction to determine whether the instruction is a CJ or CB type.

### Branch Immediate Selection:
Inside the always @(*) block, the immediate value (branch_imm) is selected based on the decoded instruction type:
- The default value for `branch_imm` is set to `imm_b_type`, which is used if no other branch type is detected.
- For JAL, JALR, B-type, CJ, and CB instructions, assign the appropriate calculated immediate (`imm_jal_type`, `imm_jalr_type`, `imm_b_type`, `imm_cj_type`, `imm_cb_type`) to the branch_imm signal.
- When the instruction decoded is none of the above `branch_imm = branch_imm + 0`; 

### Branch Taken Decision:
- The condition `instr_b_taken` is used to predict whether a B-type branch or CB-type branch is taken based on the sign bit of the immediate value (`imm_b_type[31]` or `imm_cb_type[31]`).
- For B-type branches, check if the immediate sign bit is set (indicating the branch will be taken).
- For CB-type branches, similar logic should apply to the compressed branch's immediate value.


### Branch Prediction:
The output `predict_branch_taken_o` is set to high if:
- If the  instruction is JAL, JALR, or CJ.
- If the instruction is a B-type branch (B or CB)

### Branch Target Address Calculation:
The predicted target address `predict_branch_pc_o` is calculated by adding the branch_imm to the current `fetch_pc_i`.


### Partial System Verilog Code :

```verilog
 module static_branch_predict (
  
  // Instruction from fetch stage
  input  logic [31:0] fetch_rdata_i,
  input  logic [31:0] fetch_pc_i,
  input  logic [31:0] register_addr_i,
  input  logic        fetch_valid_i,

  // Prediction for supplied instruction
  output logic        predict_branch_taken_o,
  output logic [31:0] predict_branch_pc_o
);
  logic [31:0] reg_addr;
  logic [31:0] imm_jal_type;
  logic [31:0] imm_jalr_type;
  logic [31:0] imm_b_type;
  logic [31:0] imm_cj_type;
  logic [31:0] imm_cb_type;

  logic [31:0] branch_imm;

  logic [31:0] instr;

  logic instr_jal;
  logic instr_jalr;
  logic instr_b;
  logic instr_cj;
  logic instr_cb;

  logic instr_b_taken;
  
  assign instr = fetch_rdata_i;
  assign reg_addr = register_addr_i;

 // Insert the code for branch address calculation and branch prediction

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
