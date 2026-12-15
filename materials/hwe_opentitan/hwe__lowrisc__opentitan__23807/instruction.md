## Description
The bug is in the OpenTitan USB device IP, specifically the full-speed non-isochronous OUT packet engine (`usb_fs_nb_out_pe`) and the receive-side bookkeeping in `usbdev_usbif`. When the USB device responds to a host-to-device OUT transaction with `STALL`, the rejected packet is not rolled back internally. Receive-side state from that rejected OUT transaction can remain allocated even though the USB host was told that the transfer failed.

## Expected Behavior
A `STALL` response to an OUT transaction means the packet was rejected and must not consume receive state. After a stalled OUT transaction, the USB device must discard the rejected packet's bookkeeping, reset the receive-side byte count for that packet, and be ready to accept the next receive transaction. In particular, if control endpoint 0 (EP0) stalls a long OUT transaction, the following SETUP packet must still be acknowledged and its receive FIFO (RX FIFO) entry must match the actual SETUP packet length and payload.

## Actual Behavior
If a non-isochronous OUT transaction is stalled, the receive bookkeeping is not rolled back. For OUT packets 62 bytes or longer, the byte-counting logic in `usbdev_usbif` is left uncleared before the next receive transaction arrives. As a result, the next SETUP packet, or another OUT packet, can be recorded with the wrong length in the RX FIFO and may not be captured correctly; once this happens, the true size of the affected packet cannot be recovered from the RX FIFO entry.

## Trigger Conditions
This occurs when an endpoint is configured to return `STALL` for a non-isochronous OUT transaction, the device receives a long OUT packet (reported starting at 62 bytes, including a 64-byte OUT packet), and another receive transaction follows immediately. The benchmarked case is control endpoint 0 (EP0): a 64-byte OUT packet is stalled, and the very next SETUP packet should still be accepted correctly.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
