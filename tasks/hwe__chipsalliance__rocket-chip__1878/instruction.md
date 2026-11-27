The RISC-V `misa` CSR is supposed to advertise which ISA extensions a hart supports. In Rocket Chip's standard/default configuration, the core implements the non-standard CEASE instruction (opcode `0x30500073`), but the CSR `misa` ISA-extension reporting logic still generates a `misa` value with the `X` bit clear. The affected function is `misa` extension reporting in the CSR logic, and the bug is triggered in the normal standard/default Rocket configuration. The expected behavior is that this configuration sets `misa.X` so the reported ISA matches the implemented instruction set and software can detect that a non-standard extension is present.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
