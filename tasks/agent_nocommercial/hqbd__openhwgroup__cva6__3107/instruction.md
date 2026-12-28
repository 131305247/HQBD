## Description
The CVA6 Instruction Trace Interface (ITI) logic in `core/cva6_iti/iti.sv` contains an inferred latch in the combinational generation of `valid_o`. When one cycle produces a valid ITI output and a later cycle on the same output bit should not produce any ITI output, `valid_o` can retain its previous asserted value instead of reflecting only the current inputs.

## Expected Behavior
`valid_o` must be fully determined by the current-cycle inputs on every combinational path. If the current cycle does not produce an ITI record for a given output bit, that `valid_o` bit must be `0`, and the logic must not depend on stored state or an inferred latch to preserve a previous value.

## Actual Behavior
Because `valid_o` is not assigned on all combinational paths, static analysis reports an inferred latch. As a result, `valid_o` can remain high after a previous ITI-producing cycle even when the current cycle should not mark any ITI output as valid.

## Affected Function
The bug affects the output-valid generation logic for the CVA6 Instruction Trace Interface in `core/cva6_iti/iti.sv`.

## Trigger Condition
The issue is triggered by a transition from a cycle that generates a valid ITI output to a following cycle in which no ITI output should be generated for the same output bit.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
