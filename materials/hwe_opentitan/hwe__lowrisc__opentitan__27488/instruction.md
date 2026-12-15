## Description
OpenTitan's USB device (`usbdev`) IP uses the `rxenable_out` control/status register (CSR) to decide which OUT endpoints are allowed to accept USB OUT transactions. When `set_nak_out` is enabled for an endpoint, hardware automatically clears that endpoint's `rxenable_out` bit after one OUT packet so later packets on that endpoint are answered with a negative acknowledgement (NAK) until firmware explicitly re-enables it.

The current `rxenable_out` behavior is not safe when software needs to change one endpoint while hardware may clear another endpoint at the same time. Because software must use a read-modify-write sequence, a concurrent hardware clear can be lost and an endpoint can be re-enabled unintentionally.

## Expected Behavior
The `rxenable_out` CSR must support conditional per-endpoint updates in a single write to the same register. Software must be able to change only the targeted OUT endpoint enables while leaving all untargeted endpoints at their current values, and a write that targets all endpoints must still replace the full OUT-enable bitmap as requested. Reads of `rxenable_out` must continue to report the current OUT-enable state.

## Actual Behavior
Any write to `rxenable_out` overwrites the entire OUT-enable bitmap. If firmware reads the register, changes one endpoint, and writes the result back while hardware clears a different endpoint in the meantime, the write can accidentally re-enable that other endpoint. More generally, a write that is intended to preserve one subset of endpoint states while updating another subset instead replaces every endpoint's enable state.

## Trigger Condition
The bug is triggered in the USBDEV OUT reception path when multiple OUT endpoints are enabled, `set_nak_out` is in use, and firmware re-enables or disables one endpoint while another endpoint may be cleared by hardware. It is also exposed by software writes that are intended to preserve one subset of OUT endpoint enables while updating a different subset in a single `rxenable_out` access.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
