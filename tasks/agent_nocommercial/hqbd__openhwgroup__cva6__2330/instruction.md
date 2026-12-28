## Description
In the CV32A65X RV32 configuration of CVA6, the machine-level CSR `pmpcfg1` does not handle a full 32-bit write correctly. On RV32, `pmpcfg1` carries four 8-bit Physical Memory Protection (PMP) configuration fields. When software writes a non-zero 32-bit value to `pmpcfg1`, only the least-significant byte takes effect correctly, while the other three bytes do not update the remaining PMP configuration fields represented by `pmpcfg1`.

## Expected Behavior
`pmpcfg1` is an implemented PMP configuration CSR in this configuration and must not behave as if only one byte were writable. If software writes four distinct byte values to `pmpcfg1`, all four 8-bit PMP configuration fields represented by `pmpcfg1` must reflect their corresponding written values.

## Actual Behavior
After a write to `pmpcfg1`, CVA6 behaves as if only the low byte of the CSR were writable. The upper three PMP configuration fields represented by `pmpcfg1` do not take effect correctly.

## Affected Function
The bug affects PMP CSR handling for `pmpcfg1` in the CV32A65X CSR implementation.

## Trigger Condition
The issue is triggered when software writes `pmpcfg1` in the CV32A65X RV32 configuration, especially with a 32-bit value whose four bytes are different, because that exposes that only the least-significant byte is applied.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
