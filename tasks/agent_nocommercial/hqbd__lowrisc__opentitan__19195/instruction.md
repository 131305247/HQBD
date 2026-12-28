## Description
The USB device (`usbdev`) IP's full-speed receive path does not correctly handle the USB 2.0 `PRE` preamble packet identifier (PID) that a hub uses before forwarding low-speed traffic. When a full-speed OpenTitan device is attached through a hub that also serves low-speed peripherals, the hub can place a valid `PRE` PID on the full-speed segment and then continue with low-speed signaling intended for another device. The affected function is the `usbdev` full-speed RX path and its packet-end/error handling after a PID has been decoded.

## Expected Behavior
After the full-speed receive path has accepted a valid `PRE` PID, it should treat that PID as the end of the full-speed reception: it should terminate the current packet immediately, ignore the following low-speed signaling that belongs to another downstream device, and avoid reporting a bit-stuffing error for that forwarded traffic.

## Actual Behavior
`usbdev` keeps decoding bus activity after the `PRE` PID as if it were still part of a normal full-speed packet. The subsequent forwarded low-speed signaling is then misinterpreted, and the receiver reports a spurious bit-stuffing error to software.

## Trigger Condition
The bug appears when `usbdev` is operating as a full-speed USB device behind a hub that forwards low-speed traffic, and the receiver sees a valid packet start plus a valid `PRE` PID before additional line activity from the forwarded low-speed transaction arrives. In that boundary case, the receiver should end the full-speed packet at `PRE`, but instead it continues decoding the later signaling and raises a false bit-stuffing error.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
