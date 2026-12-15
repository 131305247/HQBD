## Description
Physical Memory Protection (PMP) uses the `A` field in the `pmpcfgN` configuration CSRs to select the address-matching mode for each PMP entry. For CV32A65X, the user manual says that the NA4 (naturally aligned 4-byte) and NAPOT (naturally aligned power-of-two) modes are not supported. However, the RTL still allows software to write the NAPOT encoding into `pmpcfgN.A`, so an unsupported PMP mode can be observed as if it were valid.

## Expected Behavior
On CV32A65X, the `A` field in `pmpcfgN` is write-any, read-legal (WARL). Writing an unsupported mode such as NAPOT must not make the PMP entry change to NAPOT. A supported write, such as setting an entry to TOR (top of range), must stick; if software later writes the NAPOT encoding to the same entry, the entry must remain at its previous legal mode and CSR readback must still report that legal mode.

## Actual Behavior
On CV32A65X, after a PMP entry has been programmed to a supported mode such as TOR, a later write to `pmpcfgN.A` with the NAPOT encoding is accepted and read back as NAPOT, even though that mode is documented as unsupported.

## Affected Function
PMP CSR handling for the `A` field of `pmpcfgN` on CV32A65X, including the PMP update path referenced in `csr_regfile.sv`.

## Trigger Condition
The issue is triggered when machine-mode software writes a PMP configuration CSR on CV32A65X with `pmpcfgN.A` set to NAPOT after that PMP entry already holds a supported mode such as TOR.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
