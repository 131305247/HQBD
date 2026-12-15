The verification team has identified that our `friscv_apb_interconnect.sv` module fails several fundamental APB protocol scenarios during simulation. While the testbench (`tb_friscv_apb_interconnect.sv`) toggles master and slave interface signals correctly, the interconnect outputs and state handling after reset, handshaking, and idle state do not match the specification, causing functional protocol violations and incorrect default states.

When running `tb_friscv_apb_interconnect.sv` (at `/code/test/verif/tb_friscv_apb_interconnect.sv`) with the current buggy RTL `friscv_apb_interconnect.sv` located at `/code/rtl/`, the following incorrect behaviors are observed:

**1. Asynchronous and Synchronous Reset Fails to Clear State**

**Expected** :

- After keeping reset (Asynchronous Reset(`aresetn`) asserted LOW and then asserted HIGH and also for Synchronous Reset(`srst`) asserted HIGH and then asserted LOW) , all outputs (to slaves and the master) are set to 0.
   - `slv_rdata = 0`
   - `slv_ready = 0`
   - `mst0_en = 0`, `mst0_wr = 0`, `mst0_addr = 0`, `mst0_wdata = 0`, `mst0_strb = 0`
   -  `mst1_en = 0`, `mst1_wr = 0`, `mst1_addr = 0`, `mst1_wdata = 0`, `mst1_strb = 0`
   -  `mst2_en = 0`, `mst2_wr = 0`, `mst2_addr = 0`, `mst2_wdata = 0`, `mst2_strb = 0`

**Observed** :

-  All signals are stuck at all-ones:
   - `slv_rdata = 4294967295 (all 1's)`
   - `slv_ready = 1`
   - `mst0_en = 1`, `mst0_wr = 1`, `mst0_addr = 65535`, `mst0_wdata = 4294967295`, `mst0_strb = 15` (all 1's)
   - `mst1_en = 1`, `mst1_wr = 1`, `mst1_addr = 65535`, `mst1_wdata = 4294967295`, `mst1_strb = 15` (all 1's)
   - `mst2_en = 1`, `mst2_wr = 1`, `mst2_addr = 65535`, `mst2_wdata = 4294967295`, `mst2_strb = 15` (all 1's)

**2. APB Slave Handshake and Data Path Are Broken**
**Expected** :
- Proper mapping of address:
   -  `mst0_addr = 7 when slv_addr = 7 (for SLV0)`
   - `mst1_addr = 3 when slv_addr = 11 (for SLV1)` 
   - `mst2_addr = 4 when slv_addr = 12 (for SLV2)`

- Correct handshakes: `mst_en = 1`, `mst_wr = 1` during the handshake, then cleared after ready.
- `slv_rdata` reflects `mst0_rdata` , `mst1_rdata` , `mst2_rdata`.
- `slv_ready = 1` only for a single handshake when ready is asserted by slave.

**Observed**:
- `mst0_addr, mst1_addr, mst2_addr = 65535 (all 1's)`
- `mst_en = 1, mst_wr = 1 throughout (not pulsed)`
- `mst0_wdata,mst1_wdata,mst2_wdata = 0xFFFFFFFF (all 1's)`
- `mst0_strb,mst1_strb,mst2_strb = 0xF (all 1's)`
- `slv_rdata = 0xFFFFFFFF`
- `slv_ready = 1 throughout (not handshake)`

**3. Idle State Does Not Clear Outputs**:
**Expected**:
- All outputs cleared to all-zeros.

**Observed** :
- All outputs remain stuck at all-ones.

**Your task**:

- Locate the buggy RTL at `/code/rtl/friscv_apb_interconnect.sv`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `friscv_apb_interconnect.sv` in `/code/rtl`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
