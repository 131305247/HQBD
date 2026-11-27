## Description
CVA6 writes incorrect values to the trap value CSR (`mtval`/`stval`, collectively `*tval`) for several synchronous exceptions. `*tval` is the exception-specific value that trap handlers read when diagnosing a fault.

## Expected Behavior
For an instruction-address-misaligned exception raised by a taken branch or jump, `*tval` must contain the misaligned target address. For an `ecall` exception, `*tval` must be zero. For an `ebreak` exception, `*tval` must contain the address of the faulting instruction (the program counter of the `ebreak`), not the instruction encoding.

## Actual Behavior
When a taken branch or jump resolves to a misaligned target, CVA6 writes the branch/jump instruction address into `*tval` instead of the misaligned target address. When decoding `ecall` or `ebreak`, CVA6 writes the instruction bits into `*tval`, so trap handlers observe an opcode value where the architecture expects zero for `ecall` or the faulting instruction address for `ebreak`.

## Affected Functionality
The bug affects trap-value (`*tval`) generation for exceptions produced by the control-flow path and by decoding `ecall`/`ebreak`.

## Trigger Condition
The problem appears when a taken branch or jump targets a misaligned instruction address, or when software executes `ecall` or `ebreak` and then inspects `mtval`/`stval` in the resulting trap handler.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
