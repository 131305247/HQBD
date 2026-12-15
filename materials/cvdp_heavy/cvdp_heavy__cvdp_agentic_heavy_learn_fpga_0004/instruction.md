The verification team has identified incorrect immediate value generation in the `NrvDecoder` module, which is responsible for calculating instruction offsets and constants across all instruction types (`B`, `I`, `S`, `J`, `U`).
During comprehensive immediate value testing, the data appearing at the decoder output does not match expected values for any instruction type.

Specifically:

* Branch offsets are doubled (e.g., `+8` becomes `+16`)
* Load/store addresses are miscalculated
* Jump targets are incorrect
* Upper immediates are shifted

These issues occur despite valid instruction encodings and proper control signal assertions, and are reproducible across all immediate types and value ranges. The failure compromises CPU execution correctness for both control flow and data operations.

You’ll find the RTL implementation in `FemtoRV/RTL/Attic/mini_decoder.v`
Identify and fix the bug in the immediate calculation logic for all instruction types.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
