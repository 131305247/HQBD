## Description
CVA6 reports an incorrect value when software reads back `pmpaddr0` while `pmpcfg0` is `OFF`. PMP (Physical Memory Protection) software commonly determines the implemented PMP granularity by clearing `pmpcfg0`, writing all ones to `pmpaddr0`, and reading `pmpaddr0` back. On CVA6, this readback can leave bit 0 set, which makes software infer 4-byte PMP granularity and `NA4`, the 4-byte naturally aligned PMP matching mode, even though that mode is not actually supported.

## Affected Function
The bug is in the CSR read path for PMP address registers, which determines what value software observes when it reads `pmpaddr[i]`.

## Trigger Condition
The problem is triggered when a PMP entry is left in `OFF` mode, software writes `pmpaddr0` with a value whose low bit is `1`, and then reads `pmpaddr0` back. The standard PMP granularity-discovery sequence (`pmpcfg0 = 0`, write all ones to `pmpaddr0`, read `pmpaddr0`) reproduces the issue.

## Expected Behavior
When `pmpcfg0` is `OFF`, `pmpaddr0` readback must not report unsupported low-order granularity bits as implemented. In particular, bit 0 must read back as `0`, so the granularity-discovery sequence does not report 4-byte PMP granularity or `NA4` support when the implementation cannot support it.

## Actual Behavior
CVA6 can return `pmpaddr0` with bit 0 still set while `pmpcfg0` is `OFF`. This makes the granularity-discovery readback report a smaller PMP granularity than the implementation actually supports.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
