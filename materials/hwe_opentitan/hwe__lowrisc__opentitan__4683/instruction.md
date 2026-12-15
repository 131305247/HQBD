## Description
The OpenTitan key manager (`keymgr`) can incorrectly report success for a KMAC (Keccak Message Authentication Code)-backed software output generation request that violates the creator-stage key version policy. After `keymgr` advances into `CreatorRootKey`, which is the first operational state where software output generation is allowed, software can program `key_version` to a value greater than `max_creator_key_ver` and then start `OpGenSwOut`. In this boundary case, the request should be rejected, but the invalid-input condition is not preserved through final completion, so the operation can finish with a success status instead of a failure.

## Expected Behavior
In the `CreatorRootKey` state, an `OpGenSwOut` request with `key_version > max_creator_key_ver` must complete as a failed operation. When the request finishes, the final operation status must report failure (`OpDoneFail`), not success, for this out-of-range key version.

## Actual Behavior
When software starts `OpGenSwOut` from the `CreatorRootKey` state with `key_version` above `max_creator_key_ver`, the key manager can still finish with a success status (`OpDoneSuccess`). As a result, the key version policy violation is not visible in the final operation result.

## Affected Function
The bug affects the OpenTitan key manager (`keymgr`) control path for KMAC-backed software output generation in the `CreatorRootKey` stage, specifically the logic that carries invalid-input errors into the final operation status.

## Trigger Conditions
The bug is triggered when the key manager has advanced into `CreatorRootKey`, software programs `key_version` above `max_creator_key_ver`, and software then starts an `OpGenSwOut` request.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
