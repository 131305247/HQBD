Caliptra integrates a VeeR RISC-V core and exposes its debug path through a JTAG Test Access Port (TAP). In the affected VeeR TAP, when an external debugger resets the TAP and performs the default post-reset data-register scan, the TAP can return a legacy VeeR-specific IDCODE. In a larger system JTAG chain, that makes the Caliptra block appear to be a standalone VeeR device instead of a Caliptra submodule. The incorrect behavior is in the VeeR JTAG TAP used by Caliptra's RISC-V debug interface. The expected behavior is that after TAP reset, the default data-register scan must not expose that legacy IDCODE, while standard debug transport access remains available, such as a valid Debug Transport Module Control and Status (DTMCS) read.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
