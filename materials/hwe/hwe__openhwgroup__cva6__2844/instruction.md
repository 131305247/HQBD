## Description
CVA6 reports illegal-instruction exceptions from its CVXIF custom-instruction interface through the `x_exception_o` record produced by `cvxif_fu`. When the RISC-V hypervisor extension (RVH) is enabled, the illegal-instruction path does not fully initialize the hypervisor-specific fields of that record. Trap handling can then consume undefined metadata, and `mtinst` (the machine-trap transformed-instruction CSR) may capture arbitrary values instead of deterministic exception state.

## Expected Behavior
For a CVXIF-generated illegal-instruction exception, the exception record must be fully defined before trap CSRs consume it. The cause must remain illegal instruction, the rejected instruction value in `tval` must stay correct when that field is enabled, hypervisor-only payload fields that have no meaningful value on this path must be zero, and the guest-virtual-address flag must match the current virtualization state rather than an undefined or stale value.

## Actual Behavior
With RVH enabled, the illegal-instruction path can leave hypervisor-specific metadata in `x_exception_o` undriven. This makes transformed-instruction metadata non-deterministic and can corrupt `mtinst`; other hypervisor exception fields may also depend on arbitrary logic state.

## Affected Function
The CVXIF exception-generation logic in `cvxif_fu`, specifically the illegal-instruction exception record emitted on `x_exception_o`.

## Trigger Condition
The bug is triggered when the CVXIF functional unit rejects an instruction and raises an illegal-instruction exception while CVA6 is built with the hypervisor extension enabled.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
