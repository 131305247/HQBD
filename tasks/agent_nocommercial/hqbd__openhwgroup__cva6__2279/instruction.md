## Description
CVA6 can be configured to expose up to 64 Physical Memory Protection (PMP) entries through machine-mode Control and Status Registers (CSRs) such as `pmpaddrN`. In the CV64A6 MMU configuration, `NrPMPEntries` is 64, but the RTL still behaves as if only the first 16 PMP entries are supported. As a result, higher-numbered PMP address CSRs are not decoded and accessed correctly.

## Expected Behavior
When CVA6 is configured with `NrPMPEntries=64`, accesses to implemented PMP address CSRs above `pmpaddr15` must be valid machine-mode CSR accesses. In particular, `pmpaddr63`, which is the highest PMP address CSR in a 64-entry configuration, must address the 64th PMP entry: writing `pmpaddr63` must not raise a CSR access exception, and a subsequent read of `pmpaddr63` must return the value stored in that same entry.

## Actual Behavior
With `NrPMPEntries=64`, an access to a high-numbered PMP address CSR such as `pmpaddr63` can still be treated as an unsupported or incorrectly decoded CSR. The access may raise a CSR access exception or fail to reach the intended upper PMP entry, so software cannot program and read back the full implemented PMP address register range.

## Affected Function
The PMP CSR decode, read, and write path for PMP address registers in the CSR subsystem.

## Trigger Condition
Use the CV64A6 MMU configuration with `NrPMPEntries=64`, then perform a machine-mode read or write to a PMP address CSR above the original 16-entry limit, especially `pmpaddr63`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
