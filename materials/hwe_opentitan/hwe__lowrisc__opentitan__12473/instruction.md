## Description
The bug is in OpenTitan's flash controller (`flash_ctrl`), specifically in `flash_phy_core`, the block that arbitrates between an external host-side flash access and an internal controller-initiated flash operation before forwarding a request to the downstream flash macro.

## Expected Behavior
When the controller side issues an erase request while the `flash_phy_core` read stage is idle and there is no competing host-side request, `flash_phy_core` must grant that controller request and forward the corresponding erase request to the flash macro. The flash macro's acknowledge (`ack`) signal may legally remain low while idle and only assert after a request is presented, so controller-side progress must not depend on `ack` already being asserted before the request is sent.

## Actual Behavior
A controller-originated erase request can deadlock inside `flash_phy_core`. The controller request waits for a grant/readiness condition that is itself derived from the downstream flash macro's `ack`, while the flash macro waits to see the erase request before asserting `ack`. As a result, the erase request never reaches the flash macro and the controller operation never completes.

## Affected Function
The affected functionality is the `flash_ctrl` `flash_phy_core` arbitration and request handoff for controller-side erase operations to the downstream flash macro.

## Trigger Conditions
The failure occurs when a controller-side erase operation, including page erase, is issued while the `flash_phy_core` read stage is idle, no host-side request is competing for arbitration, and the downstream flash macro uses a request/acknowledge handshake where `ack` is asserted only after a request is presented rather than being held high while idle.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
