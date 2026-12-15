On the `sram_ctrl` main memory TL-UL (TileLink Uncached Lightweight) interface, the `tlul_adapter_sram` request/error path does not always report protocol errors correctly when `tlul_sram_byte` handles integrity-protected sub-word writes. A malformed write can be rewritten into a word-sized read-modify-write request with a full-byte mask before the error decision is made, so the checker can evaluate the rewritten request instead of the original incoming request.

The affected logic is the `tlul_adapter_sram` error handling together with the `tlul_sram_byte` sub-word write sequencing used on the `sram_ctrl` main-memory path.

Expected behavior: if the original TL-UL request violates protocol rules, the adapter must return a D-channel response with `d_error` asserted. This includes malformed write requests with an illegal size, an illegal byte-enable mask, a misaligned address/size combination, or a `PutFullData` request whose mask/size combination does not represent a legal full-word write. The request must not be accepted as a normal SRAM access just because the byte-write path can normalize it.

Actual behavior: some malformed writes that enter the integrity byte-write handling path are transformed into an apparently legal word access, so `d_error` can remain deasserted even though the original request was a TL-UL protocol error.

Trigger condition: send TL-UL protocol-error write traffic to the `sram_ctrl` main memory interface, especially malformed partial writes with a non-full byte mask that exercise the `tlul_sram_byte` read-modify-write path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
