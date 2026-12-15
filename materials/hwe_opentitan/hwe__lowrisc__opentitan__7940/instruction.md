## Description
The Key Manager (`keymgr`) IP can send an invalid final request beat on its KMAC (Keccak Message Authentication Code) application interface when the life cycle controller (`lc_ctrl`) asynchronously disables `keymgr` during an operation that has already started.

## Expected Behavior
If the life cycle controller withdraws `keymgr_en` after a Key Manager advance or generate request has already been accepted, the in-flight KMAC request must remain protocol-valid until it finishes. In particular, on every cycle where the request `valid` signal is asserted, the byte strobe (`strb`) must be non-zero, including the final transfer beat.

## Actual Behavior
When `lc_ctrl` disables `keymgr` in the middle of an operation, the final KMAC request beat can be driven with `valid` high and `strb` equal to zero. This violates the KMAC application-interface contract.

## Affected Function
The bug affects the Key Manager IP's life-cycle-disable handling for in-flight advance and generate operations that are transmitting data to the KMAC application interface.

## Trigger Condition
Revoke `keymgr_en` asynchronously while the Key Manager is already busy with an accepted advance or generate operation, especially near the final transfer beat of the KMAC request.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
