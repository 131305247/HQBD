Implement a **SystemVerilog test-bench named `writeback_unit_checker_tb.sv`** in the `verif` directory that both *stimulates* the **Write-Back Unit** (`writeback_unit`) and *checks* it for three hidden corner-case bugs.

---

## Test-bench specification

### 1.  DUT instantiation

* Instantiate `writeback_unit` as **`dut`** and connect every port.
* Generate a 100 MHz free-running clock `clk` (10 ns period).
* Assert asynchronous active-low reset `aresetn` for the first 5 clock cycles, then release it.

### 2.  Stimulus plan

Create three independent scenarios and execute them twice with different data to prove repeatability.

* **Scenario S0 – Direct write-back**

  * Drive `i_maccu_is_dwback = 1` for one cycle with a unique PC and data.
  * Expect the RF to write two cycles later.

* **Scenario S1 – Stalled load**

  * Assert `i_maccu_is_macc = 1` and `i_maccu_is_load = 1`.
  * Hold `i_dmem_ack = 0` for ≥ 3 cycles to force an internal memory stall.
  * While stalled, present a *second* MACCU packet (different PC) to verify back-pressure.
  * Finally, pulse `i_dmem_ack = 1` for one cycle to complete the load.

* **Scenario S2 – External stall**

  * Pulse `i_stall = 1` for exactly one cycle while presenting a fresh MACCU packet.

### 3.  Checker logic

Declare three one-shot flags (initialised to 0):

* `pc_changed_during_stall`   – set when `o_pc` changes while an **internal memory stall** is active (`i_maccu_is_macc & i_maccu_is_load & !i_dmem_ack`).
* `copybuf_changed_during_stall` – set when any of `o_rdt_addr`, `o_rdt_data`, or `o_rdt_not_x0` change during the same stall window.
* `rfwrite_during_stall` – set when `o_rf_wren` is asserted during **either** an internal memory stall **or** an external stall driven by `i_stall`.

Implement SystemVerilog assertions for each rule; in the assertion *else* clause, display `$error` and set the corresponding flag.

### 4.  End-of-test summary

After all scenarios have run:

* If **any** flag is set:

  * List every violation that occurred.
  * Print: `[TB] RESULT: **FAIL**`.
* Otherwise print: `[TB] Simulation is complete – no functional violations were observed.  RESULT: **PASS**`.

Use `$display` for normal log messages and `$finish` to terminate the simulation.

---

### Deliverable

A single file **`/code/verif/writeback_unit_checker_tb.sv`** that:

* Generates the three stimulus scenarios above.
* Instantiates the DUT.
* Implements the three assertions and result summary exactly as specified.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
