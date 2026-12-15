## Description
Key Manager DPE (DICE Protection Environment) can expose a real slot secret on the KMAC (Keccak Message Authentication Code) sideload key interface when software starts an `erase` operation. Each DPE slot stores a secret, and only derivation operations that actively use KMAC should be allowed to present that secret to the KMAC key path. `erase` is only supposed to clear the selected slot; it must not cause the controller to switch KMAC over to the slot secret.

## Affected Function
The affected functionality is the `keymgr_dpe_ctrl` output path that drives the KMAC sideload key interface for the currently selected DPE slot.

## Expected Behavior
When an `erase` request is issued, the KMAC sideload output from `keymgr_dpe_ctrl` must remain invalid as a real key source, and the key data presented on that interface must stay randomized instead of exposing the selected slot secret. Only key-derivation operations such as `advance` or `generate` may present a real slot key to KMAC.

## Actual Behavior
If Key Manager DPE has already reached its normal available state and a valid slot is selected, starting an `erase` operation can make `keymgr_dpe_ctrl` drive that slot's real secret onto the KMAC sideload interface and mark it as a valid key source even though no derivation is taking place.

## Trigger Conditions
This bug is triggered when Key Manager DPE is in its normal available state with a valid active slot secret, and software issues an `erase` operation for that slot.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
