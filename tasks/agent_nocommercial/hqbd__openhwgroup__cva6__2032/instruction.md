## Description
CVA6's instruction decoder mishandles the RISC-V bit-manipulation instruction `zext.h`. In 64-bit configurations (RV64), a legal `zext.h` instruction is decoded as illegal and raises an illegal-instruction exception. In 32-bit configurations (RV32), the decoder accepts `zext.h`-like encodings that are not legal `zext.h` instructions, which is the source of the reported encoding overlap with `pack`.

## Expected Behavior
CVA6 must apply the `zext.h` legality rules consistently in both XLEN configurations. In RV64, a legal `zext.h` instruction must decode to the `ZEXTH` operation and must not raise `ILLEGAL_INSTR`. In RV32, only the `zext.h` encoding with `bits[24:20] == 0` is legal; if the same opcode/funct pattern appears with `bits[24:20] != 0`, the decoder must raise an illegal-instruction exception instead of decoding it as `ZEXTH`.

## Actual Behavior
CVA6 currently rejects a legal RV64 `zext.h` as illegal. It also decodes RV32 encodings with nonzero `bits[24:20]` as `ZEXTH` instead of treating them as illegal, so the decoder accepts encodings outside the legal RV32 `zext.h` form.

## Affected Function
This bug affects the `zext.h` decode logic in the CVA6 instruction decoder (`decoder.sv`) for both RV64 and RV32 configurations.

## Trigger Condition
The bug is triggered when the decoder sees a legal `zext.h` instruction in an RV64 configuration, or when it sees an RV32 instruction with the `zext.h` opcode/funct pattern but a nonzero `bits[24:20]` field.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
