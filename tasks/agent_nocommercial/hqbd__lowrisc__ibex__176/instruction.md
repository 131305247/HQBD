The Ibex instruction decoder accepts the load encoding with `funct3 = 3'b110` as a normal load instead of flagging it as illegal. In RISC-V, that encoding is `LWU` (`load word unsigned`), but this instruction is not supported by Ibex and must not be decoded as a valid load. The expected behavior is that the decoder continues to accept a normal `LW` instruction, but asserts its illegal-instruction indication for the `LWU` encoding. This bug affects the decoder's load handling whenever a load instruction uses the `funct3 = 3'b110` variant.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
