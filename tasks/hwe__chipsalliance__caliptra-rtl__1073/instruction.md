In Caliptra 2.0, the VeeR EL2 RISC-V core's AXI4-to-AHB bridge mishandles back-to-back read requests on the load/store path. If one read is followed immediately by another and the AHB-Lite slave deasserts HREADY while the second request is being presented, the bridge can change that second transfer from a valid AHB NONSEQ read to the wrong transfer type and can lose the low address bits of the buffered request. As a result, the second read can appear on AHB at an aligned or otherwise incorrect address instead of the requested address. The correct behavior is to keep the stalled second read as a valid NONSEQ transfer and preserve its exact requested address, including the low address bits, until the AHB slave accepts it.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
