## Description
`prim_packer` is the OpenTitan primitive that packs masked input data into fixed-width output words of configured width `OutW`. Under output back-pressure, it mishandles the case where the module already holds a partial word and a new masked input contributes enough additional valid bits to complete at least one full output word. In that situation, the module can expose an inconsistent handshake state even though a complete output word is pending.

## Expected Behavior
Once the buffered data covers one full `OutW`-wide output word, `prim_packer` must present that word as pending output: `valid_o` must remain asserted, the output must represent a full-width word rather than a partial one, and `ready_o` must deassert while the downstream interface keeps `ready_i` low and the pending word has not yet been accepted. When the downstream side later reasserts `ready_i`, the pending word may be transferred and the packer may accept new input again.

## Actual Behavior
If the downstream side is stalled and the buffered occupancy crosses the `OutW` boundary because of a new masked input, `prim_packer` may drop `valid_o` or keep `ready_o` asserted even though it has already accumulated a full output word and cannot safely store another input beat. This makes the module appear ready for more input while a complete output word is still waiting at the output.

## Trigger Condition
The bug is triggered when `prim_packer` has buffered a partial word, `ready_i` is low, and the next accepted input has enough asserted mask bits to make the total buffered data reach or exceed one full output word. One concrete example is a partial masked write followed by a full-width masked write while the output remains blocked.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
