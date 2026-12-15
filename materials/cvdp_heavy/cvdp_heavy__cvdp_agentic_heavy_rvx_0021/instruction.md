The verification team has identified the following functional and protocol failures in our machine timer RTL (`rvx_mtimer.v`):

1. **No timer progression or update**
   The main timer register (`mtime`) never increments, regardless of the `cr_en` enable signal. Manual writes to the timer low/high registers (`MTIMEL`, `MTIMEH`) do not affect the internal timer state.

2. **Compare and interrupt logic failures**
   The `mtimecmp` register is never updated by software writes, and the compare logic is non-functional: the interrupt output (`irq`) is either permanently low or triggers at the wrong time. The timer does not generate any interrupts when `mtime` meets or exceeds `mtimecmp`.

3. **Broken bus interface and register access**
   Handshake signals (`read_response`, `write_response`) are missing, stuck, or do not coordinate with valid bus activity. Reads from all mapped registers (`CR`, `MTIMEL`, `MTIMEH`, `MTIMECMP`) return invalid or static values unrelated to the real register state.

4. **Register update and address decode issues**
   Internal signals for register updates (`cr_update`, `mtime_l_update`, `mtimecmp_h_update`) are never asserted, and address/strobe logic is broken, blocking all register updates.

5. **Reset and initialisation problems**
   Registers such as `cr_en` do not reset to default, while others (`mtime`, `mtimecmp`) retain stale or undefined values after reset is released.

You’ll find:

* The RTL source in `/code/hardware/rvx_mtimer.v`
* Revise the RTL implementation to produce a corrected, self-contained Verilog `rvx_mtimer.v` module that fully conforms to the specification in `rvx_mtimer_spec.md` and resolves the bugs.


Your task is to identify and fix the timer, compare, interrupt, and bus interface logic to restore functional machine timer and protocol compliance for simulation and RISC-V integration.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
