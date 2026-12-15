## Description
OpenTitan's Reset Manager (rstmgr) includes a leaf-reset consistency mechanism that watches generated leaf resets for unexpected child reset assertions or releases. The Always-On (AON) leaf reset `por_io_div4` is special: instead of only driving downstream logic, it is routed back into rstmgr as the block's own reset input. A shadowed copy of this leaf output exists as well.

## Expected Behavior
Because `por_io_div4` and its shadowed copy are part of rstmgr's own incoming reset path, they must not be treated as ordinary independently checkable leaf resets. When leaf-reset consistency checking is exercised, those two outputs should be excluded from consistency-fault checking instead of being expected to raise a leaf-reset consistency fault.

## Actual Behavior
The current rstmgr implementation includes `por_io_div4` and its shadowed copy in the normal leaf-reset consistency flow. If unexpected child reset activity is applied on either path, the same event can reset or shut down the checker before it finishes, so the consistency check for that leaf cannot complete.

## Affected Function
Reset Manager (rstmgr) leaf-reset consistency checking for the AON `por_io_div4` leaf reset, which loops back into rstmgr, and for the shadowed copy of that leaf output.

## Trigger Condition
The bug appears when the leaf-reset consistency mechanism iterates across reset leaves and includes `por_io_div4` or its shadowed copy, then applies unexpected child reset activity to that path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
