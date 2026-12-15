When Ibex takes an exception while the core is already in Debug Mode, the exception-handling path still overwrites machine Control and Status Registers (CSRs) that record trap state. As a result, `mepc`, `mcause`, `mtval`, and `mstatus` can be modified even though the core is already in Debug Mode. The affected functionality is the Debug Mode exception/CSR handling logic. The correct behavior is that an exception taken in Debug Mode must leave those CSRs unchanged; in particular, it must not clear the interrupt-enable state in `mstatus` or replace the existing trap information in `mepc`, `mcause`, and `mtval`. This is triggered whenever an exception is taken after `debug_mode` is already active.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
