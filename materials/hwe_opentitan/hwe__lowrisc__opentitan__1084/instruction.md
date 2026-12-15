## Description
OpenTitan's RISC-V Debug Module (`rv_dm`) integrates the imported `pulp_riscv_dbg` debug ROM. When an external debugger single-steps code or runs other debugger-injected instructions through that ROM, re-entering debug mode after a debug exception can return with corrupted CPU register state.

## Affected Function
The affected logic is the `pulp_riscv_dbg` debug ROM re-entry path used by `rv_dm` during abstract-command and program-buffer execution in OpenTitan's two-scratch-register configuration.

## Expected Behavior
Single-step debugging must not change architectural registers except for the effect of the instruction being stepped. When the debug ROM regains control after debugger-injected code re-enters debug mode, it must restore the values previously saved in the RISC-V debug scratch CSRs: `s0/fp/x8` from `dscratch0`, and `a0/x10` from `dscratch1` in OpenTitan's configuration.

## Actual Behavior
If a debug exception or breakpoint occurs while the CPU core is already in debug mode, the ROM can return control to the debugger with corrupted register state. The user-visible symptom is that single-stepping an unrelated instruction, such as a `nop`, can unexpectedly clear or otherwise alter `s0/fp/x8`; in the same re-entry path, `a0/x10` can also come back with an internal temporary value instead of the value saved on debug entry.

## Trigger Condition
This happens when the CPU core is already in debug mode and the imported debug ROM executes an abstract-command or program-buffer sequence that re-enters debug mode through its exception or breakpoint path, which is the mechanism exercised by GDB/OpenOCD single-step flows.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
