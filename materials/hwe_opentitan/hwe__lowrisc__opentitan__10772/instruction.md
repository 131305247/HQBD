## Description
The USB device controller (USBDEV) full-speed packet engine does not correctly resolve transfer type when the same USB endpoint number is used in both directions. If the OUT direction for endpoint N is configured to use control-transfer handling while the IN direction for endpoint N is marked as isochronous, the IN side can still be treated as isochronous.

## Affected Function
The affected logic is the USBDEV full-speed packet engine's endpoint-type handling for a shared endpoint number, specifically the interaction between control handling on the OUT side and isochronous handling on the IN side.

## Expected Behavior
Control-transfer handling on endpoint N OUT must override isochronous classification on endpoint N IN for the same endpoint number. In that mixed configuration, an IN token for endpoint N with no queued IN payload must produce a short USB handshake response rather than starting a longer data-style isochronous transmit response.

## Actual Behavior
The current implementation can leave endpoint N IN classified as isochronous even when the matching endpoint N OUT is configured for control handling. Under that configuration, an IN token can trigger a longer data-style transmit response instead of the short control/handshake response that software expects.

## Trigger Conditions
The bug appears when the same endpoint number is used for both directions, the OUT direction is configured for control handling, the IN direction is marked as isochronous, no IN payload is ready, and the device receives an IN token for that endpoint number.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
