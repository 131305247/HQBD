## Description
OpenTitan's RISC-V Debug Module (`rv_dm`) exposes the standard `dmcontrol` register. The `hartselhi` and `hartsello` fields in that register choose which RISC-V hart (processor hardware thread) is targeted by debug operations. On an OpenTitan configuration that implements only one hart, those fields currently accept an all-ones hart-selection probe value and return the same non-zero value on readback, making the debug module appear to select harts that do not exist.

## Expected Behavior
The `hartsel` field must follow WARL (Write-Any, Read-Legal) behavior as required by the RISC-V Debug Specification. A debugger may write all ones to `hartsel` to discover the implemented hart-selection width, but the value read back must be limited to legal implemented hart indices. For OpenTitan's single-hart configuration, hart 0 is the only legal selection, so after `dmactive` is set, writing an all-ones value to `hartselhi` and `hartsello` must read back with all `hartsel` bits cleared while `dmactive` remains set.

## Actual Behavior
After the debug module is activated, writing an all-ones value into the `hartselhi` and `hartsello` fields is accepted and read back unchanged. This reports a non-existent hart selection instead of constraining the readback to hart 0.

## Affected Function
The affected functionality is the `rv_dm` control and status register handling for `dmcontrol.hartselhi` and `dmcontrol.hartsello`.

## Trigger Condition
This bug is triggered on a single-hart OpenTitan target when a debugger enables the debug module (`dmactive = 1`) and writes an all-ones hart-selection probe pattern to `dmcontrol`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
