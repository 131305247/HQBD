On base commit e8b8efd8ae05cdca049bc114c86ace7d4417d790, enabling hypervisor support in a Rocket configuration causes hardware elaboration to fail before RTL generation. A configuration such as `WithHypervisor ++ DefaultConfig` throws a Chisel `TruthTable conflict` from the CSRFile system-instruction decoder when hypervisor-specific privileged instructions are included. The affected logic is the CSR and system-instruction decode path in `CSRFile`. The bug is triggered whenever `usingHypervisor` is enabled during elaboration. Expected behavior: a hypervisor-enabled Rocket configuration should elaborate successfully, and the CSR/system-instruction decoder should accept the hypervisor instruction set without any decode conflict.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
