In Rocket Chip's VSSTATUS CSR write handling, software writes can incorrectly change the XS field. XS is the extra/custom-state status field, and in configurations that enable both the hypervisor extension and RoCC/custom coprocessor support it is expected to be read-only and hard-wired to dirty. Instead, writing VSSTATUS, including writing zero, can clear VSSTATUS.XS. Expected behavior: after any VSSTATUS write in a hypervisor-enabled Rocket configuration with RoCC support, XS must still report dirty (`11`) and must not be modified by software.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
