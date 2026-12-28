## Description
CVA6 misclassifies certain CSR accesses when the RISC-V hypervisor extension is active. If the hart is running in virtual user mode (VU mode) and software accesses a supervisor CSR such as `sstatus`, the CSR logic reports an illegal-instruction exception.

## Expected Behavior
For a CSR access from VU mode to an implemented supervisor CSR that would be permitted for the same operation in hypervisor supervisor mode (HS mode), CVA6 must raise a Virtual Instruction exception instead of an illegal-instruction exception. A read of `sstatus` from VU mode is one concrete example and must be reported as a Virtual Instruction exception.

## Actual Behavior
The access is treated as a normal privilege violation, so the reported exception cause is illegal instruction rather than Virtual Instruction.

## Affected Function
The bug is in the CSR privilege-check and exception-cause selection logic in `core/csr_regfile.sv`.

## Trigger Condition
The issue appears when virtualization is enabled, the hart is in VU mode, and a CSR instruction reads or writes a supervisor CSR such as `sstatus`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
