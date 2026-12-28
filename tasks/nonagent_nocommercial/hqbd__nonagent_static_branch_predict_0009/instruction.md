Modify the RTL module `static_branch_predict` to implement static branch prediction using the Value Range Propagation algorithm for the RISC-V branch and jump instructions. This prediction mechanism evaluates the likelihood of taking branch or jump instructions, specifically distinguishing between backward and forward branching. The design should handle the RISC-V branch and jump instructions, assuming all compressed instructions are provided in uncompressed form.

## Design Specification:
The `static_branch_predict` module implements Value Range Propagation to improve static branch prediction accuracy by evaluating the direction of the branch offset:

- Backward branches (negative offset encoded as part of the instruction, MSB of the offset is 1): These are more likely to be taken and are assigned a higher probability of 90%.
- Forward branches (positive offset encoded as part of the instruction, MSB of the offset is 0): These are less likely to be taken and are assigned a probability of 50%.
- Jump instructions are always predicted as taken and are assigned a probability of 100%.

### Prediction Mechanism
- The prediction threshold is set at 50%.
- Predicted Taken: If the branch probability exceeds 50%, the branch is predicted to be taken.
- Predicted Not Taken: If the branch probability is 50% or less, the branch is predicted to be not taken.

### Instruction Type Detection
The module supports the detection of uncompressed branch and jump instructions using the following opcodes:

`OPCODE_BRANCH` (7’h63): Detects branch instructions.
`OPCODE_JAL` (7’h6F) and `OPCODE_JALR` (7’h67): Detect jump instructions (JAL and JALR).

### Immediate Extraction
- The module extracts and sign-extends immediate values to 32-bit to calculate target addresses for branch and jump instructions:
  - `imm_jal_type` , `imm_jalr_type` and `imm_cj_type`: Used for jump instructions.
  - `imm_b_type` and `imm_cb_type`: Used for branch instructions.

## Key Considerations:
The modified design should follow combinational logic. The input ports should not be modified. The additional output ports required for realizing this mechanism are:

### Outputs
- `predict_confidence_o`(8-bit, [7:0]): Outputs the confidence level (probability) associated with the prediction.
- `predict_exception_o`(1-bit): Detects and flags fetch address misalignment.
- `predict_branch_type_o`(3-bit, [2:0]): Identifies the type of branch or jump instruction.
- `predict_branch_offset_o`(32-bit, [31:0]): Outputs the calculated branch offset.

The design assumes all compressed instructions are provided in their uncompressed form, removing the need for an internal decompressor.

## Algorithm :
Static Branch Prediction Algorithm:
### For Branch Instructions:
#### Immediate Extraction:
  - Extract the immediate value (`imm_b_type`) from the branch instruction fields.
#### Sign Extension:
  - Sign extend the immediate value to 32 bits.

#### Prediction Logic:

- If the MSB of the immediate (`imm_b_type[31]`) is 1 (negative offset), assign a probability of 90% to predict the branch as taken (backward branch).
- If the MSB of the immediate is 0 (positive offset), assign a probability of 50% to predict the branch as not taken (forward branch).

#### Target Address Calculation:
  - Add the sign-extended immediate to the program counter (`fetch_pc_i`) to calculate the predicted target address.

### For Jump Instructions:
####  Immediate Extraction:
  - Extract the immediate values:

- For JAL instructions:` imm_jal_type` is derived from the instruction fields.
- For JALR instructions: `imm_jalr_type` is computed as the immediate from the instruction fields added to the base address in register_addr_i.
#### Sign Extension:
Sign extend the immediate values to 32 bits.

#### Prediction Logic:
- Assign a probability of 100%, predicting the jump instruction as taken.

#### Target Address Calculation:
- Add the sign-extended immediate to the program counter (`fetch_pc_i`) to calculate the predicted target address.

### For Compressed Branch and Jump Instructions (CJ and CB Types):
####  Immediate Extraction:
Extract immediate values (`imm_cj_type` for CJ instructions and `imm_cb_type` for CB instructions) from their specific compressed fields.
#### Sign Extension:
Sign extend the immediate values to 32 bits.

#### Prediction Logic:

- For compressed backward branches (`imm_cb_type[31] == 1`), assign a probability of 90%.
- For compressed forward branches (`imm_cb_type[31] == 0`), assign a probability of 50%.
 
#### Target Address Calculation:
Add the sign-extended immediate to the program counter (`fetch_pc_i`) to calculate the predicted target address.

### For Invalid or Unrecognized Instructions:

#### Invalid Instruction Detection:
- If the `fetch_valid_i` signal is 0, mark the instruction as invalid.
- Set the branch probability to 0%, predicting the instruction as not taken.

#### Target Address Calculation:
- Use the program counter (`fetch_pc_i`) plus the calculated offset (`branch_imm`) as the predicted target address.

## Additional Features:
### Confidence Level Calculation:
- The probability value assigned during prediction is output as the confidence level (`predict_confidence_o`).

### Misalignment Detection:
Detect exceptions by checking the alignment of the program counter (`fetch_pc_i[1:0] != 2'b00`).Misalignment results in `predict_exception_o` being set to 1.

### Branch Type Identification:
Assign specific branch types (`predict_branch_type_o`) based on the opcode and instruction format.

- Examples:
JAL: 3'b001
JALR: 3'b010
Branch: 3'b011
Compressed Jump: 3'b100
Compressed Branch: 3'b101

### Example Calculation: Static Branch Prediction
### Given Data:
`fetch_rdata_i` = 32'h8C218363 (a BEQ instruction with a negative offset).
`fetch_pc_i` = 32'h00001000.

### Step-by-Step Calculation:
### 1.Immediate Extraction:
Extract `imm_b_type` using the formula for branch instructions:
`imm_b_type` ={{19{fetch_rdata_i[31]}},fetch_rdata_i[31],fetch_rdata_i[7],fetch_rdata_i[30:25],fetch_rdata_i[11:8],1' b0}

From `fetch_rdata_i` = 32'h8C218363:
`fetch_rdata_i[31]` = 1
`fetch_rdata_i[7]` = 0
`fetch_rdata_i[30:25]` = 110000
`fetch_rdata_i[11:8]` = 1000

`imm_b_type`={{19{1}},1,0,110000,1000,1′ b0}
Result (binary):
                          `imm_b_type` =11111111111111111110000011000110
Convert to hexadecimal: 
                           `imm_b_type`=32' hFFFFF0C6
### 2. Prediction Logic:
Check the MSB of imm_b_type:
           `imm_b_type[31] = 1` (negative offset), indicating a backward branch.
Assign a probability of:
          90%, which exceeds the 50% threshold.
Therefore:
          `predict_branch_taken_o` = 1 (branch is predicted to be taken).
### 3. Target Address Calculation:
Calculate the target address using the formula:

`predict_branch_pc_o` = `fetch_pc_i` + `imm_b_type`
Substitute the values:
`predict_branch_pc_o` = 32′h00001000 + 32' hFFFFF0C6

Perform the addition:
               32′h00001000 + 32' hFFFFF0C6 = 32′h000000C6

### Final Results:
- `predict_branch_taken_o` = 1 (branch predicted to be taken).
- `predict_branch_pc_o` = 32'h000000C6 (target address).
- `predict_confidence_o`  = 8'd90 (confidence level).
- `predict_exception_o`   = 1'b0 (No exception)
- `predict_branch_type_o` = 3'b011
- `predict_branch_offset_o` = 32'hfffff0c6

## Example Waveform :
```wavedrom
{
  "signal": [
    {"name": "fetch_pc_i", "wave": "0..1..4..4..4..", "data": ["00001000", "00002000", "00001000"]},
    {"name": "fetch_rdata_i", "wave": "0..1..4..4..4..", "data": ["8C218363", "6C2183E3", "00000001"]},
    {"name": "fetch_valid_i", "wave": "0..1...........", "data": ["1", "1", "1", "1"]},
    {"name": "register_addr_i", "wave": "0..............", "data": ["0000000"]},
    {"name": "predict_branch_pc_o", "wave": "0..1..4..4..4..", "data": ["00001484", "00001EC6", "000007FC"]},
    {"name": "predict_branch_taken_o", "wave": "0.....1..0.....", "data": ["1","0","0"]},
    {"name": "predict_confidence_o", "wave": "0.....3..4..5..", "data": ["90","50","0"]},
    {"name": "predict_exception_o", "wave": "0..............", "data": []},
    {"name": "predict_branch_type_o", "wave": "0.....3.....4..", "data": ["011","000"]},
    {"name": "predict_branch_offset_o", "wave": "0.....3..4..5..", "data": ["fffff0c6","00000ec6","00000000"]}
  ]
}
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
