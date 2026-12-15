## Description
OpenTitan's ROM controller (`rom_ctrl`) sends boot ROM data to KMAC (Keccak Message Authentication Code) while verifying the boot ROM digest. The `rom_ctrl`-to-KMAC data path uses a ready/valid handshake: once `valid` is asserted for a data beat, that beat remains pending until KMAC accepts it with `ready`.

## Affected Function
The affected logic is the `rom_ctrl` checker path that drives ROM data beats from `rom_ctrl` to KMAC during digest verification.

## Expected Behavior
If `rom_ctrl` has already asserted `valid` for a ROM data beat and KMAC is holding `ready` low, `rom_ctrl` must keep `valid` asserted for that same pending beat until KMAC accepts it. Detecting a fault may prevent new transfers, but it must not withdraw a beat that has already been presented on the interface.

## Actual Behavior
If `rom_ctrl` detects a fault while a beat is pending on the KMAC interface, it can drop `valid` before KMAC raises `ready` and accepts the beat. This violates the ready/valid protocol on the `rom_ctrl`-to-KMAC interface.

## Trigger Condition
The bug is triggered during boot ROM digest verification when `rom_ctrl` has already presented a data beat to KMAC, KMAC is not yet accepting that beat because `ready` is low, and `rom_ctrl` detects a fault before the handshake completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
