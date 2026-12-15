## Description
CVA6's RISC-V Bitmanip (B-extension) decoder accepts an invalid `ctz` encoding as if it were legal. `ctz` is a unary bit-manipulation instruction, and in this encoding bits `instr[24:23]` are reserved and must be zero. In the current RTL, a `ctz` instruction word with either of those reserved bits set can still be decoded and executed as `ctz` instead of being rejected as illegal.

## Expected Behavior
A legal `ctz` encoding with `instr[24:23] == 2'b00` must decode normally. If an instruction otherwise matches the `ctz` encoding but has `instr[24:23] != 2'b00`, it is not a legal Bitmanip instruction and must raise an illegal-instruction exception; the decoder must not treat it as `ctz`.

## Affected Functionality
The affected logic is the Bitmanip instruction decode path in the CVA6 decoder (`core/decoder.sv`), specifically the unary decode handling that includes `ctz`.

## Trigger Condition
The bug is triggered when the Bitmanip extension is enabled and the decoder receives a `ctz`-style instruction encoding with non-zero reserved bits `instr[24:23]`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
