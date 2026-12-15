## Description
OpenTitan's Key Manager (keymgr) relies on the KMAC (Keccak Message Authentication Code) application interface to complete KMAC-backed key-derivation work. The bug is in the keymgr KMAC response handling: a `done` response from KMAC can arrive when keymgr has no outstanding KMAC-backed operation waiting for a response.

## Affected Function
The affected module is the keymgr KMAC response path and the keymgr fault-handling logic for asynchronous KMAC interface errors.

## Expected Behavior
A KMAC `done` indication is valid only while keymgr is actively waiting for the response to a previously issued KMAC-backed operation. If `done` is asserted while keymgr is idle or otherwise not expecting a response, keymgr must treat it as an asynchronous fatal fault. That fault must be reflected in keymgr's fault status, raise the fatal fault alert, and cause a subsequent keymgr advance operation to complete with a failure result rather than succeed; keymgr must enter its invalid state instead of continuing normal operation.

## Actual Behavior
A spurious KMAC `done` indication outside the valid response window can be ignored. As a result, keymgr may fail to report the asynchronous fault, and a later advance operation can proceed without being forced into the failed invalid-state outcome required after such a fault.

## Trigger Condition
The bug is triggered when the KMAC response interface asserts `done` during an idle window, before keymgr has any outstanding KMAC-backed operation waiting for a response.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
