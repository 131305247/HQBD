## Description
In RV32 (32-bit RISC-V) configurations of CVA6, the instruction decoder incorrectly accepts reserved encodings of the RISC-V bit-manipulation immediate instructions `BCLRI`, `BINVI`, `BSETI`, `BEXTI`, and `RORI`. For these five instructions, instruction bit 25 is reserved in RV32 and must be zero.

## Expected Behavior
When CVA6 decodes any of these instructions in RV32, the encoding with bit 25 cleared must be treated as legal, and the encoding with bit 25 set must be rejected by raising an illegal instruction exception.

## Actual Behavior
CVA6 currently decodes these instructions as legal in RV32 even when bit 25 is set, so no illegal instruction exception is raised for the reserved encoding.

## Affected Function
Instruction decode logic for RV32 bit-manipulation immediate instructions, specifically the path that classifies `BCLRI`, `BINVI`, `BSETI`, `BEXTI`, and `RORI` and decides whether to raise an illegal instruction exception.

## Trigger Condition
The bug is triggered when an RV32 CVA6 core decodes `BCLRI`, `BINVI`, `BSETI`, `BEXTI`, or `RORI` with instruction bit 25 equal to 1.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
