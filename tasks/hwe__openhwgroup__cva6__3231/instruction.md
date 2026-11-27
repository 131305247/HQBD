## Description
In RV64 configurations that do not implement supervisor mode and/or user mode, reading `mstatus` reports non-zero values in the `SXL` and `UXL` fields. CVA6 currently exposes these fields as if the missing privilege modes still had an effective XLEN of 64 bits, so software can observe `SXL` and `UXL` as `XLEN_64` even when the corresponding mode does not exist.

## Expected Behavior
According to the RISC-V Privileged Specification, `mstatus.SXL` is the effective XLEN for S-mode and must be read-only zero when S-mode is not implemented, and `mstatus.UXL` is the effective XLEN for U-mode and must be read-only zero when U-mode is not implemented. On RV64 systems, these fields should only report `XLEN_64` for privilege modes that are actually implemented.

## Actual Behavior
In the CSR register file logic (`csr_regfile.sv`), `SXL` and `UXL` are reported as `XLEN_64` on RV64 regardless of whether S-mode or U-mode are implemented. This means a machine-only configuration can still read both fields as non-zero, which violates the architectural definition of `mstatus`.

## Affected Function
The affected functionality is the CSR/mstatus reporting logic in the CSR register file, specifically the logic that constructs the architectural `mstatus` view for RV64 configurations.

## Trigger Condition
The bug is triggered when CVA6 is built without S-mode (`RVS=0`) and/or without U-mode (`RVU=0`) and software reads `mstatus`. The machine-only case where both modes are disabled is a direct reproducer: `SXL` and `UXL` should both read as 0, but they instead read as a valid XLEN encoding.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
