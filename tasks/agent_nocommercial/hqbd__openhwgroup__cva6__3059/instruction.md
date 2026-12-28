## Description
CVA6 incorrectly accepts an illegal 16-bit encoding as `C.sh`, the RISC-V Zcb compressed store-halfword instruction. In the failing case, the instruction matches the `C.sh` format except that instruction bit 6 is `1`. Instead of rejecting the encoding, the compressed-instruction decoder expands it into a normal `sh` instruction, so the store executes and retires as if the input were a legal `C.sh`.

## Expected Behavior
For `C.sh`, instruction bit 6 is required to be `0`. If a 16-bit instruction otherwise matches the `C.sh` encoding, then bit 6 = `0` must decode as a legal `C.sh`, while bit 6 = `1` must be marked as an illegal compressed instruction and must not expand into a valid store-halfword operation.

## Actual Behavior
An encoding such as `0x8c7c` is decoded as a legal `C.sh` and translated into `sh x15, 2(x8)`, so software observes a real halfword store where the ISA requires an illegal-instruction exception.

## Affected Function
The bug affects the compressed-instruction decode path that recognizes the Zcb `C.sh` instruction.

## Trigger Condition
The issue occurs when the implementation supports the Zcb `C.sh` instruction and the decoder receives a 16-bit instruction in the `C.sh` encoding family with instruction bit 6 set to `1`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
