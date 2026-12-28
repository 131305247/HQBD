I have all modules associated with the **Salsa20** block implementation located in the directory `/code/designs/salsa20/src/salsa20.v`. The modules of interest for are the following:

**1. salsa20\_qr**
**2. salsa20\_core**
**3. salsa20**

The top-level module is `salsa20`, which instantiates the core cipher logic in `salsa20_core`, and this in turn instantiates multiple instances of the combinational quarter-round logic defined in `salsa20_qr`.

---

### Objective:

Kindly analyze the RTL source code for the above modules, understand the signal connectivity and control flow within the Salsa20 cipher architecture, and develop a **SystemVerilog testbench** named `tb_salsa20` in `salsa20_tb.v` targeting the `salsa20` top-level module.

The testbench must be created in the following location: `/code/verif/`

---

### Requirements for `salsa20_tb.v`:

1. **Testbench Type**:

   * The testbench must be written in Verilog.
   * The focus is entirely on **stimulus generation**.

2. **Stimulus Coverage**:

   * Generate a wide variety of write transactions to the control interface of the Salsa20 cipher.
   * Include at least **100 distinct test cases** that write to different address-mapped registers such as key, IV, data input, control signals (`INIT`, `NEXT`), and configuration parameters like key length and round count.

3. **Code Coverage Target**:

   * The testbench should be designed such that **80% or higher RTL code coverage** (statement, branch, and toggle) is achievable when run through a code coverage-enabled simulator.

4. **Finish Behavior**:
  
   * At the end of all tests, call `$finish`.
---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
