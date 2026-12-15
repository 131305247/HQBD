For each numbered requirement below, write the actual SystemVerilog `property` and `assert property` statements, inserting them into the indicated RTL module. Include a meaningful `$error(...)` message for each check. Each item should result in a concrete SV assertion block placed in its respective module file. Assume reset is active‐low (`reset_`) and disable each assertion while `reset_` is low.

All of the RTL sources live under `/code/vmodel/`. In particular, you will find:

* `ifetch.v` at `/code/vmodel/ifetch.v`
* `idecode.v` at `/code/vmodel/idecode.v`
* `register_file.v` at `/code/vmodel/register_file.v`
* `execute.v` at `/code/vmodel/execute.v`
* `noobs_cpu.v` at `/code/vmodel/noobs_cpu.v`

---

## Submodule: **ifetch.v**

1. **Fetched‐instruction must never be X**
   • Whenever the fetch stage is enabled (`ifetch_en == 1`) on a rising clock, the fetched instruction bus (`inst_i` or `i_data`) must contain a defined (non‐`X`) value. It is illegal for `ifetch_en` to be high while `inst_i` is unknown.
   • Insert this assertion in the `ifetch.v` module, monitoring `ifetch_en` and `inst_i` on each rising `clk`.

---

## Submodule: **idecode.v**

2. **Opcode bits \[7:5] must never be X when decode is enabled**
   • Whenever the decode stage is enabled (`idecode_en == 1`) on a rising clock, the opcode portion of the incoming byte (`inst_i[7:5]`) must be fully resolved (not `X`). It is illegal for the top‐three bits of `inst_i` to be unknown while `idecode_en` is high.
   • Insert this assertion in the `idecode.v` module, watching `idecode_en` and `inst_i` on each rising `clk`.

---

## Submodule: **register\_file.v**

3. **Illegal write‐select index**
   • Whenever a register write is commanded (`wr_en == 1`) on a rising clock, the write‐select index (`wr_sel`) must be between 0 and 3. It is illegal for `wr_sel` to be greater than 3 when `wr_en` is high.

4. **No X data written into a register**
   • Whenever `wr_en == 1` on a rising clock, the write‐data bus (`wr_data`) must not be unknown (`X`). It is illegal to drive an `X` into the register file.

5. **No simultaneous read/write to the same register on port0**
   • On each rising clock, it must never happen that `wr_en == 1`, `rd_en_0 == 1`, and `rd_sel_0 == wr_sel` all at once. That is, you cannot read and write the same register from port0 in the same cycle.

6. **No simultaneous read/write to the same register on port1**
   • On each rising clock, it must never happen that `wr_en == 1`, `rd_en_1 == 1`, and `rd_sel_1 == wr_sel` all at once. That is, you cannot read and write the same register from port1 in the same cycle.
   • Insert all four of these assertions in the `register_file.v` module, monitoring `wr_en`, `wr_sel`, `wr_data`, `rd_en_0`, `rd_sel_0`, `rd_en_1`, and `rd_sel_1` on each rising `clk`.

---

## Submodule: **execute.v**

7. **Operand0 must not be X during ADD or SUB**
   • Whenever the execute‐enable signal is high (`execute_en == 1`) and the controller indicates an ADD or SUB operation (`exec_ctrl == ALU_OPERATION_ADD` or `exec_ctrl == ALU_OPERATION_SUB`), the first operand bus (`src0_data`) must not be unknown (`X`).

8. **Operand1 must not be X during ADD or SUB**
   • Whenever `execute_en == 1` and `exec_ctrl` indicates ADD or SUB, the second operand bus (`src1_data`) must not be unknown (`X`).

9. **Illegal exec\_ctrl value**
   • Whenever `execute_en == 1` on a rising clock, the control code (`exec_ctrl`) must be one of the allowed operation codes (`EXEC_NOP`, `ALU_OPERATION_ADD`, `ALU_OPERATION_SUB`, `ALU_OPERATION_AND`, `ALU_OPERATION_OR`, `ALU_OPERATION_XOR`, `MEM_OPERATION_RD`, `MEM_OPERATION_WR`, `CPU_OPERATION_JMP`, `CPU_OPERATION_CALL`, or `CPU_OPERATION_RET`). It is illegal for `exec_ctrl` to take any other value when `execute_en` is asserted.

10. **Branch target alignment**
    • Whenever a jump is requested (`execute_en == 1` and `exec_ctrl == CPU_OPERATION_JMP`), the destination address bus (`dst_addr`) must be aligned to an even address (i.e., `dst_addr[0] == 0`). It is illegal for the LSB of `dst_addr` to be 1 when issuing a JMP.

11. **Memory read without global enable**
    • Whenever the memory‐read signal is asserted (`d_mem_rd == 1`) on a rising clock, the global memory‐enable (`d_mem_en`) must also be high. It is illegal for `d_mem_rd == 1` while `d_mem_en == 0`.

12. **Memory write without global enable**
    • Whenever the memory‐write signal is asserted (`d_mem_wr == 1`) on a rising clock, the global memory‐enable (`d_mem_en`) must also be high. It is illegal for `d_mem_wr == 1` while `d_mem_en == 0`.
    • Insert all six of these assertions in the `execute.v` module, monitoring `execute_en`, `exec_ctrl`, `src0_data`, `src1_data`, `dst_addr`, `d_mem_rd`, `d_mem_wr`, and `d_mem_en` on each rising `clk`.

---

## Submodule: **noobs\_cpu.v (top‐level integration)**

13. **No simultaneous memory‐enable/read/write conflict**
    • Whenever `m_en == 1` on a rising clock, it must not be the case that both `m_rd == 1` and `m_wr == 1` at the same time. In other words, you cannot perform a read and a write in the same cycle under the same memory‐enable.

14. **Memory read without enable**
    • Whenever `m_rd == 1` on a rising clock, `m_en` must also be high. It is illegal for `m_rd == 1` while `m_en == 0`.

15. **Memory write without enable**
    • Whenever `m_wr == 1` on a rising clock, `m_en` must also be high. It is illegal for `m_wr == 1` while `m_en == 0`.
    • Insert all three of these assertions in the `noobs_cpu.v` module, monitoring `m_en`, `m_rd`, and `m_wr` on each rising `clk`.

---

### Final Instruction

Insert each assertion into its corresponding RTL file (ifetch.v, idecode.v, register\_file.v, execute.v, or noobs\_cpu.v) immediately inside the `always @(posedge clk)` region, *after* the `if (!reset_)` branch and guarded by `disable iff (!reset_)`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
