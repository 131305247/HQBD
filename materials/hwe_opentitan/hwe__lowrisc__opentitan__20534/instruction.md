## Description
The affected block is the RISC-V Debug Module (RV_DM) DMI-facing TL-UL (TileLink Uncached Lightweight) access path that serves the debug-module register space. When access to RV_DM has been gated and the debug module is unavailable behind the DMI (Debug Module Interface) transport, a DMI read is currently turned into a TL-UL error response instead of the defined blank reply.

## Expected Behavior
If RV_DM is unavailable behind the DMI transport, a read of the RV_DM register space must still complete with a valid non-error response. The returned data must be all zeros, and the response must not indicate an access error.

## Actual Behavior
When the DMI-side path is gated, reading the RV_DM register space produces an error response rather than a valid all-zero response.

## Trigger Conditions
The bug appears when a DMI read targets the RV_DM register space while the DMI transport itself is still present, but access to RV_DM has been gated off by the debug-access controls.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
