The verification team has determined that the current implementation of the `friscv_decoder.sv` module fails several essential RISC-V instruction decoding scenarios as exercised by the common testbench (`tb_friscv_decoder.sv`).

When running `tb_friscv_decoder.sv` (at `/code/test/verif/tb_friscv_decoder.sv`) with the current buggy RTL `friscv_decoder.sv` located at `/code/rtl/`, the following major decoding failures are observed:

**1. Instruction Type Recognition Flags Are Never Asserted**:
**Expected**:
- Correct type flag is asserted for each instruction, e.g., `lui = 1` for LUI, `auipc = 1` for AUIPC, etc.
- Only one type flag active per instruction.
- For invalid opcodes, `dec_error = 1`.

**Observed**:
- For all instructions (LUI, AUIPC, JAL, JALR, Branch, Arithmetic, etc.), the decoder outputs:
   - `lui = 0`, `auipc = 0`, `jal = 0`, `jalr = 0`, `branching = 0`, `processing = 0`.
   - `dec_error = 0` even on invalid instructions.

**2. Immediate Field Extraction Is Incorrect for LUI, AUIPC** :
**Expected**:
 - LUI, AUIPC: imm20 = instruction[31:12]
 
**Observed**:
- LUI: imm20 = instruction[31:14] (incorrect field)
- AUIPC: imm20 = instruction[31:15] (incorrect field)

**3. Processing Signal Never Asserted HIGH for Load, Store, Arithmetic Instructions**:
**Expected**:
- processing = 1 for LOAD, STORE, ADDI, ADD.

**Observed**:
processing = 0 for LOAD, STORE, ADDI, ADD.

**4. Default/Invalid Case Never Sets dec_error**:
**Expected**:
For opcode = 0x7F (invalid) , `dec_error = 1`

**Observed**:
For opcode = 0x7F (invalid) , `dec_error = 0`

**Your task**:
- Locate the buggy RTL at `/code/rtl/friscv_decoder.sv`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `friscv_decoder.sv` in `/code/rtl`.
- Run the existing TB (`tb_friscv_decoder.sv`) and confirm that all tests pass, producing exactly the “Bug-Free RTL behavior” described for each test in the expected results.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
