## Description
The OpenTitan Key Manager (keymgr) IP mishandles its life cycle (LC) enable input during the reset-to-initialization path. If the life cycle controller deasserts `keymgr_en` during the first `advance` operation after reset, keymgr can still complete that command as if it succeeded even though LC disable should invalidate the block and wipe its secrets.

## Expected Behavior
If the life cycle controller disables keymgr before initialization has completed, keymgr must not continue into an initialized working state. The in-flight first `advance` operation must be reported as a failed or invalid operation rather than a success, and the block must end in the `Invalid` working state.

## Actual Behavior
When `keymgr_en` is deasserted during the first `advance` after reset, keymgr may report successful completion. After that, it wipes keys and moves to the `Invalid` state, so the externally visible status of the command is inconsistent with the fact that keymgr was disabled.

## Affected Function
This affects the Key Manager (keymgr) control logic that consumes the life cycle controller's `keymgr_en` signal during initialization and updates the working state and operation status for the first `advance` after reset.

## Trigger Condition
Start the first `advance` used to bring keymgr out of reset, then deassert the life cycle controller's `keymgr_en` signal before initialization finishes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
