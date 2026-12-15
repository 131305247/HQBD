We need to enhance two RTL modules present in **`/code/src/core/execution_unit.sv`** and **`/code/src/core/memory_access_unit.sv`**—with SystemVerilog Assertions (SVA) that verify the hand-off protocol at their shared boundary. The goal is to catch functional violations in the **EXU→MACCU** and **MACCU←EXU** interface during simulation.

---

## 1. In `execution_unit.sv` (covering **EXU → MACCU**)

Insert the following assertions after the existing logic, under a section marked `//==========================================================`:

1. **HOLD-ON-STALL**

   * **When** `i_maccu_stall == 1`
   * **Then** EXU must:

     * Drive `o_maccu_bubble == 1`
     * Keep all MACCU-bound outputs stable:

       ```
       { o_maccu_pc,
         o_maccu_instr,
         o_maccu_is_riuj,
         o_maccu_rdt_addr,
         o_maccu_rdt_data,
         o_maccu_rdt_not_x0,
         o_maccu_is_macc_op,
         o_maccu_macc_cmd,
         o_maccu_macc_addr,
         o_maccu_macc_size,
         o_maccu_macc_data }
       ```
2. **VALID-PACKET**

   * **When** `o_maccu_bubble == 0`
   * **Then** at least one “result” path must be active:

     ```
     is_exu_result_wb || is_exu_result_mem
     ```

---

## 2. In `memory_access_unit.sv` (covering **MACCU ← EXU**)

Add these assertions after the packet‐buffering and request logic, under `// Assertions that cover the MACCU ⇐ EXU interface`:

1. **FREEZE-INTERNAL**

   * **When** `stall == 1`  (i.e. `i_wbu_stall || i_dmem_stall`)
   * **Then** all internal registers must hold their previous value:

     ```
     { maccu_pc_rg,
       maccu_instr_rg,
       rdt_addr_rg,
       rdt_data_rg,
       rdt_not_x0_rg,
       is_macc_rg,
       is_load_rg,
       is_dwback_rg,
       macc_addr_rg }
     ```
2. **BUBBLE-NO-REQUEST**

   * **When** `i_exu_bubble == 1`
   * **Then** MACCU must not issue any memory request:

     ```
     o_dmem_req == 0
     ```
3. **REQ-CONSISTENCY**

   * **When** `is_macc == 1`
   * **Then** in the same cycle:

     * `o_dmem_req == 1`
     * `o_dmem_wen == is_store`
     * Exactly one of `{ o_dmem_wen, is_load }` is true

---

**Your Task**

* Update **`execution_unit.sv`** and **`memory_access_unit.sv`** by inserting the SVA properties and `assert` statements as described.
* Group them in clearly commented “Assertions” sections.
* Use meaningful names (e.g. `ASSERT_EXU_HOLD`, `ASSERT_MACCU_IGNORE`, etc.) and include `$error()` messages that mention which protocol rule was violated.
* The assertions should fire if the respective hand-off protocol is broken during simulation.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
