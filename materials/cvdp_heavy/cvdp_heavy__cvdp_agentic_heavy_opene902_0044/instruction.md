I’m working in the `code/E902_RTL_FACTORY/gen_rtl/clic/rtl/` directory on the interrupt arbiter portion of our CLIC design. The top‐level module `cr_clic_arb.v` already instantiates a submodule `cr_clic_arb_kernel`, but that RTL is not yet written. Your task is to implement `cr_clic_arb_kernel.v` (and its helper `cr_clic_ff1_onehot.v`) from scratch, purely from the spec below—no other design docs will be provided.

**System Context**

* **Location:** `code/E902_RTL_FACTORY/gen_rtl/clic/rtl/`
* **Top Module:** `cr_clic_arb.v` (this wires up `cr_clic_arb_kernel`)
* **Goal:** Build a parameterized priority arbiter that picks one interrupt out of N based on per-interrupt priorities.

**1) cr_clic_arb_kernel.v**

* **Parameters:**

  * `**PRIO_WIDTH**` (Integer, default: 6): Number of bits in each per-interrupt priority field.
  * `**INT_NUM**` (Integer, default: 32): Total number of interrupt inputs.
  * `**PRIO_EXP_NUM**` (Integer, derived = **1 << PRIO_WIDTH**): Depth of per-interrupt level vectors.

* **IO Ports:**
  **Input:**

  * `prio_in_vec` (**PRIO_WIDTH** * **INT_NUM-1:0**) : Packed concatenation of `INT_NUM` individual priority values, each `PRIO_WIDTH` bits wide.

  **Output:**

  * `sel_out_onehot` (**INT_NUM-1:0**): One-hot vector indicating the winning interrupt index (exactly one bit set).

* **Functionality:**

  1. **Priority expansion:**

     * Split `prio_in_vec` into an array of INT_NUM fields.
     * For each field, generate a one-hot level vector of width `PRIO_EXP_NUM` by shifting a '1' left by its priority value.
  2. **Level reduction (first pass):**

     * Reorient the 2D level array so bits at each level across interrupts align.
     * Perform OR operation on each level to detect which priorities are present, producing `prio_out`.
     * Use `cr_clic_ff1_onehot` to scan `prio_out` (MSB→LSB) and generate a one-hot `high_prio_onehot` marking the highest priority level.
  3. **Interrupt masking + selection (second pass):**

     * Perform AND operation on each interrupt’s level vector with `high_prio_onehot` to flag interrupts at top priority.
     * Collapse these flags into `int_hit_prio` and run `cr_clic_ff1_onehot` again to pick the lowest-index active interrupt.
     * Drive the result on `sel_out_onehot`.

**2) cr_clic_ff1_onehot.v**

* **Parameters:**

  * `WIDTH` (Integer, default: 32): Width of the input/output buses.

* **IO Ports:**
  **Input:**

  * `data_in` (**WIDTH-1:0**): Binary vector to scan for the first '1' from MSB down.

  **Output:**

  * `ff1_out_onehot` (**WIDTH-1:0**): One-hot vector with a '1' at the position of the first high bit in `data_in`.

* **Functionality:**

  * Internally create an auxiliary (**WIDTH+1**)-bit shift-OR chain propagating from MSB to LSB.
  * Perform XOR on shifted vs. unshifted slices to emit a one-hot marking the first '1'.

**Additional Requirement** :
Create a Verilog Testbench that comprehensively tests the `cr_clic_arb_kernel.v` module with 18 test cases. The DUT code coverage that has to be achieved by TB is at least 90%.
 
**Deliverables:**

* `cr_clic_arb_kernel.v` under `code/E902_RTL_FACTORY/gen_rtl/clic/rtl/`
* `cr_clic_ff1_onehot.v` under `code/E902_RTL_FACTORY/gen_rtl/clic/rtl/`
* `tb_cr_clic_arb_kernel.v` under `code/smart_run/logical/verif`

Each module must be fully parameterized, synthesizable, use generate loops, and include inline comments explaining each major block.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
