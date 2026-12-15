OpenTitan's HMAC (Hash-based Message Authentication Code) IP has a synchronization problem in the SHA-384/SHA-512 status-reporting path. CSR (Control and Status Register) read checking in the HMAC DV (design verification) scoreboard had been disabled because, in these digest modes, reads of the software-visible `STATUS` register can stop matching the scoreboard's expected view while a message is being consumed from `MSG_FIFO`. The digest computation itself is not reported as incorrect; the mismatch is in the visible progress and status behavior during the operation.

Expected behavior: when the HMAC IP runs in the SHA-384/SHA-512 path, `STATUS` must continue to reflect the engine's real progress, including FIFO depth / empty state and idle-versus-busy state, so CSR read checking can remain enabled. In particular, during a SHA-512 operation on a full 1024-bit message block, repeated `STATUS` polls while the block is being loaded and processed should stay consistent with the actual message-consumption state until completion.

Affected module: the HMAC IP's SHA-384/SHA-512 message-loading and `STATUS` reporting path, together with the HMAC DV scoreboard logic that predicts `STATUS` reads for these digest sizes.

Trigger condition: start a SHA-512 hash, write a full 1024-bit message block into the HMAC message FIFO, and poll `STATUS` while the block is being consumed and processed. Under this condition, the expected and observed `STATUS` values can fall out of sync, which is why CSR read checking had been commented out for this path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
