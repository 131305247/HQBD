## Description
OpenTitan's key manager (`keymgr`) is controlled by the life cycle controller. When software issues an `Advance` command while `keymgr` is in the `Reset` working state, `keymgr` begins the initialization sequence that moves it toward the `Initialized` state.

## Expected Behavior
If the life cycle controller disables `keymgr` before that initialization sequence finishes, the in-progress reset `Advance` must not be reported as a successful initialization. Instead, `keymgr` must take its wipe / invalid-operation handling path, and the operation must complete with `OP_STATUS` indicating failure and `ERR_CODE.INVALID_OP` set.

## Actual Behavior
If the life cycle controller disables `keymgr` during the reset `Advance` sequence, `keymgr` can still complete initialization as though it succeeded instead of terminating the operation as an invalid one.

## Affected Function
This affects the `keymgr` control logic for the `Reset`-to-`Initialized` initialization path, specifically its handling of a life cycle disable while an `Advance` from `Reset` is still in progress.

## Trigger Condition
Start an `Advance` operation from the `Reset` state, then have the life cycle controller disable `keymgr` before initialization reaches the `Initialized` state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
