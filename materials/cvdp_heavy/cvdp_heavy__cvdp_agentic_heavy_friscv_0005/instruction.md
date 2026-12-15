The verification team has determined that the current implementation of the `friscv_scfifo.sv` FIFO module fails several essential FIFO functional scenarios as exercised by the SystemVerilog testbench (`tb_friscv_scfifo.sv`). The FIFO instantiates a RAM module `friscv_ram.sv` , which is also present in the same location `code/rtl` as `friscv_scfifo.sv`.

When running `tb_friscv_scfifo.sv` (at `/code/test/verif`) with the current buggy RTL (`friscv_scfifo.sv` located at `/code/rtl`), the following major FIFO failures are observed :

**1. FIFO "empty" Flag Incorrect after Reset**:
**Expected**:
- After reset is asserted LOW, the FIFO should report `empty = 1` and `full = 0`.

**Observed**:
- After reset is asserted LOW, the FIFO reports `empty = 0` and `full = 0`.

**2. Data Not Stored or Output after Push**:
**Expected**:
- After pushing a value (`data_in`), the value should be visible on `data_out` before pop.

**Observed**:
- After push, `data_out = 0` instead of the pushed value.

**3. "empty" Flag Not Set after Pop**:
**Expected**: 
- After pushing and then popping the only element, FIFO should be empty: `empty = 1`.

**Observed**:
- After pushing and then popping the only element, FIFO is not empty: `empty = 0`.

**4. Overflow: "full" Flag Not Set When FIFO Is Full**:
**Expected**:
- After filling the FIFO to maximum, `full = 1`.

**Observed**:
- After filling, `full = 0` (incorrect). Only after an extra push, `full = 1` (one cycle late).

**5. Underflow: "empty" Flag Not Set after Pop When Already Empty**:
**Expected**:
- FIFO empty flag should be HIGH, when a pop operation is attempted on a already empty FIFO.

**Observed**:
- FIFO empty flag is LOW, when a pop operation is attempted on a already empty FIFO.

**6. Flush Does Not Clear the FIFO Properly**:
**Expected**:
- After flush, `empty = 1`.

**Observed**:
- After flush, `empty = 0`.

**Your task**:

- Locate the buggy RTL at `/code/rtl/friscv_scfifo.sv`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `friscv_scfifo.sv` in `/code/rtl`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
