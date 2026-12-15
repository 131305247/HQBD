The design is a **five-stage, fully synchronous RV32I core**.  The execute-stage ALU has been *intentionally corrupted* in several independent places, and five dedicated Cocotb tests now fail.
Your objective is to locate and correct the underlying RTL defects so that the entire test suite passes.

---

### RTL Structure (`/code/rtl/`)

The top module is defined within `rv32i_core.v` file.

---

### Focus Module – Arithmetic Logic Unit

The module performs all integer operations, drives branch-/jump-PC selection, generates write-back data for `rd`, and handles stall/flush / clock-enable handshakes.

---

## Test-Suite Overview (**all five currently FAIL**)

| Test                       | Intent                                  | Pass criteria                                                                                                           |
|----------------------------|-----------------------------------------|-------------------------------------------------------------------------------------------------------------------------|
| **1 `test_add_sub_arith`** | Randomised ADD/SUB sweep                | `o_y` must match a software reference model for every operand pair                                                      |
| **2 `test_ce_hold`**       | Clock-enable isolation                  | With `i_ce = 0`, **no** output (incl. `o_y`, `o_rd_valid`, …) may change                                                |
| **3 `test_stall_hold`**    | Upstream back-pressure (`i_stall = 1`)  | All ALU outputs must remain steady until the stall de-asserts                                                           |
| **4 `test_force_stall`**   | Forced-stall path (`i_force_stall = 1`) | Same expectation as Test 3                                                                                              |
| **5 `flush_clock_enable`** | Flush pulse behaviour                   | During an active flush, `o_ce` must drop LOW for ≥ 1 cycle, then return HIGH once flush clears and no stall is asserted |


Each test drives only architecturally visible inputs and checks only architecturally visible outputs.

---

## Observed Failures

* **ADD/SUB mismatch** – example: `0x2B74B995 + 0xD6847A53` produced `0x81F933E8`, expected `0x01F933E8`.
* **Clock-enable isolation violated** – `o_y` toggles while `i_ce = 0`.
* **Stall behaviour incorrect** – outputs change during both `i_stall` and `i_force_stall`.
* **Flush handshake incorrect** – `o_ce` stays HIGH through a flush pulse.

---

## Bug Summary (Observed behaviour)

1. **Arithmetic result errors** – ADD and SUB sometimes return incorrect sums/differences.
2. **Clock-enable disregard** – Outputs update even when `i_ce` is LOW.
3. **Stall hold failures** – Outputs do not freeze when either stall input is asserted.
4. **Flush gating failure** – `o_ce` does not drop during an active flush pulse.

---

## Fix Requirements (behavioural goals)

* **Arithmetic correctness** – ADD and SUB must be accurate for every 32-bit operand combination.
* **Clock-enable compliance** – With `i_ce` de-asserted, no state within the ALU may advance, and no outputs may change.
* **Stall compliance** – When **either** stall line (`i_stall` **or** `i_force_stall`) is HIGH, all ALU outputs must hold their last value until both are LOW.
* **Flush handshake** – While `i_flush` is asserted, `o_ce` must remain LOW for at least one full cycle and return HIGH on the first cycle after flush de-asserts (provided no stall).

Do **not** change module interfaces or introduce timing-critical loops.  The repaired **`/code/rtl/rv32i_alu.v`** must synthesise cleanly on a typical FPGA tool-flow and make all five tests pass.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
