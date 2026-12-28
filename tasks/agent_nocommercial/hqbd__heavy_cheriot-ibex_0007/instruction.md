In a configuration using RV32E, certain load instructions targeting destination registers appear to execute without triggering any exceptions, even when the destination register should be invalid under the ISA constraints. This suggests that the instruction may be incorrectly accepted during decoding.

For example, an instruction that attempts to load into register `x13` under RV32E executes without error. No illegal instruction trap is observed, even though `x13` is typically outside the valid register range for this configuration.

## Expected Behavior

Instructions using invalid destination registers in RV32E should not be allowed to execute and must raise an illegal instruction exception.

## Steps to Reproduce the Issue

1. Use a core configuration with RV32E enabled.
2. Execute a load instruction targeting a higher-numbered destination register (e.g., `x13`).
3. Observe that no exception is raised and the instruction proceeds as if valid.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
