Ibex's machine-mode trap control and status register (CSR) interface is incomplete relative to the RISC-V privileged specification. In the buggy baseline, the standard `mscratch` CSR is missing, the architectural `mtvec` value is not exposed as a normal machine trap-vector register that software can read back, and the full exception state is not available through the standard trap CSRs because there is no `mtval` register for the trap-specific value.

Ibex should expose the standard machine trap CSR set needed for spec-compliant trap handling: `mtvec` must read back the configured trap-vector value, `mscratch` must behave as a normal read/write scratch CSR, and when an exception is recorded the trap state visible to software must include the saved exception PC in `mepc`, the trap cause in `mcause`, and the trap-specific value in `mtval`. This affects the trap-handling CSR logic whenever software accesses machine trap CSRs or the core saves exception state for a trap handler.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
