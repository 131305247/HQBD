## Description
CVA6 incorrectly accepts illegal encodings of the RISC-V Zbb word bit-manipulation instructions `CLZW`, `CTZW`, and `CPOPW`. For these instructions, bits `[24:22]` are reserved and must be `000`, so legality depends on the full `[24:20]` field rather than only on bits `[21:20]`. In the current decoder behavior, encodings with nonzero bits `[24:22]` can alias to these legal instructions instead of being rejected.

## Expected Behavior
When decoding `CLZW`, `CTZW`, and `CPOPW`, CVA6 must treat the instruction as legal only when the full `[24:20]` field matches the architecturally defined encoding for that operation. If bits `[24:22]` are not `000`, the decoder must raise an illegal-instruction exception.

## Actual Behavior
If an instruction otherwise matches the `CLZW`/`CTZW`/`CPOPW` decode pattern and bits `[21:20]` select one of those operations, CVA6 still decodes it as legal even when bits `[24:22]` are nonzero. Illegal encodings are therefore accepted by the decoder instead of being flagged as illegal instructions.

## Affected Function
The affected logic is the CVA6 decoder handling of the RISC-V Zbb word bit-manipulation instructions `CLZW`, `CTZW`, and `CPOPW`.

## Trigger Condition
This bug is triggered by `CLZW`, `CTZW`, or `CPOPW`-like encodings whose bits `[21:20]` select one of those operations while bits `[24:22]` are not `000`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
