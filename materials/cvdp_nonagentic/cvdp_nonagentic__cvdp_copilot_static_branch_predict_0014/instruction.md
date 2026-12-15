Complete the given partial SystemVerilog code for a `static_branch_predict` module that predicts the behavior of branch instructions in a processor pipeline through value range propagation. The static branch predictor module analyzes incoming instructions and generates predictions on whether a branch will be taken or not. It calculates the predicted target address for branch instructions based on the instruction's opcode and immediate fields. The module supports various branch instruction formats such as JAL, JALR, B-type, CJ, and CB, and outputs the prediction results, including the branch taken flag and the predicted branch target address.

## Design Specification:
The `static_branch_predict` module predicts branch behavior in a processor pipeline using combinational logic. It identifies the type of branch instruction, calculates the immediate values for each branch type, and predicts whether the branch will be taken. The module supports multiple branch instruction types, including JAL, JALR, B-type, CJ, and CB.

### Instruction Decoding: 
The module decodes the fetched instruction (`fetch_rdata_i`) to identify the instruction type and calculate the appropriate immediate value. For this purpose, the `fetch_rdata_i` is internally assigned to a 32-bit register called `instr`. It handles JAL, JALR, B-type, CJ, and CB instructions. The register address required for `jalr` instruction (`reg_addr_i`) is internally assigned to a 32-bit register called `reg_addr`.

Here the type of branch instruction is determined

- JAL: Check if the instruction's opcode (instr[6:0]) is 7'h6F for JAL.
- JALR: Check if the instruction's opcode (instr[6:0]) is 7'h67 for JALR.
- B-type Branch: The instruction is of type B if instr[6:0] == 7'h63.
- CJ (Compressed Jump) and CB (Compressed Branch): For compressed instructions, check the appropriate bits in the instruction to determine whether the instruction is a CJ or CB type.

 - JAL: The instruction's immediate value is calculated as a 20-bit sign-extended immediate (`imm_jal_type`).
            
 - JALR: The instruction's immediate value is calculated by adding the register address (`reg_addr`) to a 12-bit sign-extended immediate (`imm_jalr_type`).
 - B-type: The immediate value is constructed by sign-extending certain bits in the instruction and adjusting them according to the RISC-V B-type format (`imm_b_type`).
 - CJ: For compressed jump instructions, the immediate value is derived from the instruction’s fields with proper sign extension (`imm_cj_type`).
 - CB: For compressed branch instructions, the immediate value is derived similarly to CJ instructions but with a different format (`imm_cb_type`).


### Branch Prediction Logic: 

The module predicts whether a branch will be taken or not. The prediction is made based on the branch type and its immediate value. The specific logic includes:

- JAL and JALR: These branches are always predicted to be taken by assigning a `predict_confidence_o` value greater than 50.
- B-type: The prediction for B-type branches depends on the sign of the immediate value (`imm_b_type[31]`). If the sign bit is set, the branch is predicted to be taken by assigning a `predict_confidence_o` value greater than 50.
- CJ and CB: For compressed jump (CJ) and compressed branch (CB) instructions, predictions are made using the same principle as B-type branches based on their respective immediate values (`imm_cj_type` and `imm_cb_type`).

### Branch Target Calculation: 

The predicted target address for a branch instruction is computed by adding the appropriate immediate value (calculated for each branch type) to the current program counter (`fetch_pc_i`). This provides the predicted address for the processor to fetch from in case the branch is taken.

### Branch Type and Exception Detection: 

The module also determines the type of the branch instruction (`predict_branch_type_o`) based on the decoded opcode and flags any misalignment or exceptions (`predict_exception_o`). It ensures that only properly aligned branch addresses are predicted.

### Confidence Level Calculation: 

The confidence level of the branch prediction is also calculated based on the immediate values and branch types.

 - B-type and CB-type: If the immediate sign bit is set, the confidence level is set to 90.
 - JAL , JALR , CJ Types: The confidence level is set to 100.

## Instructions for Completing the Code:
### Offset Calculation:

The module  calculates the offset values for different branch types using bit slicing and sign extension.
 - JAL: 32-bit immediate (`imm_jal_type`) is created by extending selected bits  of 20-bit immediate value and combining them as follows : 
                          `imm_jal_type = { {12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0 }`

 - JALR: 12-bit immediate (`imm_jalr_type`) is sign extended and added to the `reg_addr`  as follows :
                          `imm_jalr_type = {{20{instr[31]}}, instr[31:20]} + reg_addr`

 - B-type: The 32-bit immediate (`imm_b_type`) is constructed using the specific bit fields as follows : 
                         `imm_b_type =  { {19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0 }`

 - CJ and CB: For compressed instructions, the 32-bit  immediate values (`imm_cj_type` for CJ type instruction and `imm_cb_type` for CB type instruction) are calculated by manipulating the instruction’s fields as follows :
                       ` imm_cj_type = { {20{instr[12]}}, instr[12], instr[8], instr[10:9], instr[6], instr[7], instr[2], instr[11], instr[5:3], 1'b0 }`
                       `imm_cb_type = { {23{instr[12]}}, instr[12], instr[6:5], instr[2], instr[11:10], instr[4:3], 1'b0}`

### Branch Prediction Decision:

Set the `predict_branch_taken_o` flag to 1 if the `predict_confidence_o` flag for a given valid instruction is greater than 50.
 
### Branch Target Address:

The target address for any branch instruction should be calculated by adding the appropriate offset value to the current `fetch_pc_i`.

### Confidence Level:

- Set `predict_confidence_o` to 90 for B-type and CB-type branches with a set immediate sign bit, and 50 if not.
- For other branches (JAL, JALR, CJ), set `predict_confidence_o` to 100.
- If the instruction is not valid (`fetch_valid_i` == 0), set the confidence to 0.

### Exception Detection:
Implement the exception detection logic by checking if the PC address (`fetch_pc_i`) is properly aligned (`predict_exception_o`).


## Partial System Verilog Code
 
```  verilog
module static_branch_predict(
  // Instruction from fetch stage
  input  logic [31:0] fetch_rdata_i,
  input  logic [31:0] fetch_pc_i,
  input  logic [31:0] register_addr_i,
  input  logic        fetch_valid_i,

  // Prediction for supplied instruction
  output logic        predict_branch_taken_o,
  output logic [31:0] predict_branch_pc_o,

  // Additional outputs
  output logic [7:0]  predict_confidence_o,   // Confidence level in prediction
  output logic        predict_exception_o,    // Exception/misalignment detection
  output logic [2:0]  predict_branch_type_o,  // Type of branch
  output logic [31:0] predict_branch_offset_o // Calculated branch offset
);

  logic [31:0] reg_addr;
  logic [31:0] imm_jal_type;
  logic [31:0] imm_jalr_type;
  logic [31:0] imm_b_type;
  logic [31:0] imm_cj_type;
  logic [31:0] imm_cb_type;
  logic [31:0] instr;

  logic instr_jal;
  logic instr_jalr;
  logic instr_b;
  logic instr_cj;
  logic instr_cb;

  logic instr_b_taken;
 
  // Insert the code for branch prediction and branch target calculation 
    
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
