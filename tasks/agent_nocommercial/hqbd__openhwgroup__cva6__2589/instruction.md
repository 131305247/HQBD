## Description
In CVA6, the control and status register (CSR) file does not correctly support configurations where Physical Memory Protection (PMP) is disabled by setting `NrPMPEntries` to 0. The PMP configuration (`pmpcfg`) and PMP address (`pmpaddr`) declarations in `core/csr_regfile.sv` still use a range derived from `NrPMPEntries-1`, which becomes invalid for a zero-entry configuration.

## Expected Behavior
When `NrPMPEntries` is 0, CVA6 should still elaborate and build successfully. The CSR register file must expose a valid zero-entry PMP interface, and the PMP configuration and address outputs must not use negative or otherwise invalid ranges.

## Actual Behavior
With `NrPMPEntries=0`, the PMP-related declarations in the CSR register file use an invalid range derived from `NrPMPEntries-1`. As a result, configurations that disable PMP fail to elaborate or build.

## Affected Function
PMP-related logic in the CVA6 CSR register file (`core/csr_regfile.sv`), specifically the `pmpcfg` and `pmpaddr` declarations and sizing.

## Trigger Condition
A CVA6 configuration sets `NrPMPEntries` to 0, disabling PMP entries entirely.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
