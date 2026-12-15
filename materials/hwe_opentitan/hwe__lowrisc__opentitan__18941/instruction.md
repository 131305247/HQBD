## Description
In the OpenTitan USB device (USBDEV) IP, the receive-side data-toggle state for non-control OUT endpoints is cleared when the USB link becomes inactive during suspend. This state is used by the USB device OUT packet engine to distinguish a new packet from a retransmission. As a result, after suspend and resume, the first new OUT packet can be acknowledged but not committed to the endpoint buffer.

## Expected Behavior
Suspend and resume, without a USB bus reset, must preserve the current data-toggle value for each non-control OUT endpoint. If an endpoint successfully accepts a DATA0 packet before suspend, it must still expect DATA1 after resume. A valid DATA1 packet received after resume must be treated as new data, written into the endpoint buffer, and advance the endpoint's data-toggle state.

## Trigger Condition
The failure occurs on a non-control OUT endpoint after it has already accepted a DATA0 packet, the USB link then enters the inactive/suspended state, and the link later resumes without a bus reset. In that scenario, a host that correctly continues with DATA1 can have the first post-resume OUT packet acknowledged by the device but effectively dropped.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
