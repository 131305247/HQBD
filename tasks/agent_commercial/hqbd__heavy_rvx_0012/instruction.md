I have a RISC-V processor core implementation consisting of an **rvx_core.v RTL module**:

1. **rvx_core.v** (RTL module)

The RTL source file is located in `/code/hardware/rvx_core.v`, and the module implements the following functionality:

* Execution of all RV32I base instructions
* M-mode CSR access and register logic (`mstatus`, `mie`, `mtvec`, `mepc`, etc.)
* Exception support for ECALL, EBREAK, illegal instructions, misaligned accesses
* Interrupt handling for software, timer, external, and fast IRQs with proper prioritisation
* Program counter control logic with branching, jumping, trap entry, and return
* Memory interface using abstract read/write request/response handshake signals

---

**Required Testbench Development:**

1. **Testbench Location:**

   * Create `rvx_tb.v` in `/code/verif/rvx_tb.v`
   * The testbench must instantiate the `rvx_core` module as `dut`

2. **Testbench Requirements:**

   * Achieve at least **80%+ code and functional coverage**
   * Use well-structured `tasks` and `for` loops to organise the stimulus
   * Use `$display` to log relevant execution information (`program_counter`, `instruction`, `csr_mcause`, etc.)
   * Ensure deterministic and reproducible test sequences

3. **Key Test Cases to Implement:**

   * Execution of every RV32I instruction (arithmetic, logical, branches, jumps, loads, stores)
   * CSR access instructions (CSRRW, CSRRS, CSRRC and their immediate variants)
   * ECALL, EBREAK, and MRET trap/return sequences
   * Misaligned load, store, and instruction fetch traps
   * Illegal/unknown instruction decoding
   * Simultaneous and prioritised interrupt servicing with all IRQ types enabled
   * Trap vector jump and restore behaviour


4. **Clock Requirements:**

   * Single system clock at **50MHz**
   * All testbench operations must be synchronised to the clock
   * Simulate at least 1000+ cycles of operation across diverse scenarios

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
