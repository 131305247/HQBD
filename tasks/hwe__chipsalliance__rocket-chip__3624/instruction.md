Observed behavior: in a Rocket core built with the hypervisor extension, the machine-level hypervisor trap-instruction CSR `mtinst` behaves as if it is hardwired to zero. If software writes a legal WARL value to `mtinst` and then reads it back, the read still returns zero. Expected behavior: `mtinst` must behave like an implemented hypervisor trap-instruction CSR, so a legal WARL write should be readable as a supported nonzero value instead of always reading as zero. Affected function: hypervisor trap-state and CSR handling for the `mtinst` trap-instruction register. Trigger condition: any hypervisor-enabled configuration where software directly accesses `mtinst`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
