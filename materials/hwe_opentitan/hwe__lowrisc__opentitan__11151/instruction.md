## Description
The bug is in the OpenTitan Flash Controller IP's flash PHY erase-control path (`flash_phy_erase`), which mediates erase and erase-suspend requests between the controller and the underlying flash primitive. After an erase request has already been accepted and the erase is in progress, the erase-suspend request does not follow the documented suspend-handshake behavior.

## Expected Behavior
Once an erase operation is busy, an incoming erase-suspend request must be forwarded to the flash primitive so the primitive can acknowledge the suspend request. The suspend handshake and erase completion are separate, observable events: the suspend request is consumed when the flash side acknowledges it, while the controller-facing completion acknowledge must be generated only when the flash later reports that the erase operation is done.

## Actual Behavior
The current erase-control path does not preserve that separation. The suspend request is effectively tied to the later erase-complete indication instead of being handled as an acknowledge-based handshake while the erase is still active, so the suspend behavior is inconsistent with the documented flash interface.

## Trigger Condition
The problem is triggered when an erase request has already been accepted and is still busy, and an erase-suspend request arrives before the erase completes, especially when the flash side acknowledges the suspend request before it raises the erase-done indication.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
