The verification team is validating an enhanced version of the `schoolMIPS` CPU core, which includes per-register activity tracking logic implemented directly within the `sm_cpu.v` module. This enhancement adds instrumentation for:

- Counting the number of write operations to each general-purpose register
- Counting the number of read operations from each register
- Capturing the most recent value written to a register
- Flagging whether each register has ever been written to or read from

This tracking data is exposed through a debug interface controlled by a register address input and accessible at the top level of the design.

The CPU executes instructions from a ROM (`sm_rom.v`) that repeatedly performs register operations such as move, immediate addition, and unconditional branching. The expectation is that one general-purpose register, used as a loop counter, is updated continuously by immediate addition instructions. Other registers are either used as operands or remain untouched depending on the instruction stream.

Despite correct ROM contents and instruction fetch behavior, the internal register state reported through the debug interface does not reflect expected execution. Key issues include:

- The program counter after reset is either uninitialized or stuck at an unexpected value, leading to invalid instruction sequencing.
- The loop counter register does not show any increase in write count, nor does its value change as expected.
- A register that is never targeted by any instruction holds a non-zero value and indicates it has been written, which suggests a decoding or gating error in the write enable logic.
- Registers actively used as inputs for instructions show valid read counts, but no corresponding write activity.
- The debug outputs for last-written values remain zero across all registers, even for those known to be actively updated during execution.

You’ll find:

- The top-level RTL in `/code/rtl/sm_top.v`
- Supporting modules (e.g., `sm_cpu.v`, `sm_rom.v`, `sm_register.v`, and `sm_hex_display.v`) in the same directory

Your task is to identify and correct any design flaws within the `sm_cpu.v` register update and tracking logic. Focus areas include:

- Ensuring that control signals such as register write enable are correctly derived and gated
- Validating that register address decoding for write and read ports is implemented correctly
- Preventing updates to reserved or fixed-purpose registers such as the first general-purpose register
- Confirming that counters and flags associated with register activity are properly synchronized and updated
- Ensuring the debug outputs reflect true internal activity without leaking uninitialized or stale values

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
