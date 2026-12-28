## Description
The bug is in the Flash Controller life-cycle manager (`flash_ctrl_lcmgr`) RMA (Return Material Authorization) entry path. The controller currently treats RMA requests as serviceable only after flash initialization has been started through `FLASH_CTRL.INIT`.

## Expected Behavior
An RMA request must be accepted and completed even when `FLASH_CTRL.INIT` has never been asserted. If the life cycle controller requests RMA while the Flash Controller is still in its pre-initialization state, the controller should start the RMA wipe flow and eventually assert the RMA acknowledge signal instead of waiting for flash initialization first.

## Actual Behavior
If the life cycle controller requests RMA before software starts flash initialization, the request is not serviced. The life-cycle manager stays in the pre-initialization path and does not produce an RMA acknowledge, so the device cannot complete RMA entry through the Flash Controller.

## Affected Function
The affected logic is the Flash Controller life-cycle manager's handling of RMA entry before normal flash initialization.

## Trigger Condition
Leave `FLASH_CTRL.INIT` deasserted after reset, then assert an RMA request from the life cycle controller.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
