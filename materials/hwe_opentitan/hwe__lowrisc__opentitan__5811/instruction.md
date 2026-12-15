## Description
The OpenTitan OTP (One-Time Programmable) controller can leave a TL-UL (TileLink Uncached Lightweight) read outstanding after a life cycle escalation event. If `lc_escalate_en` drives an unbuffered OTP software partition into the terminal `ErrorSt` state, a read through that partition's TL-UL software window, the memory-mapped read path exposed to software, may be accepted but never produce a valid response. From the bus master's point of view, the transaction hangs instead of completing.

## Expected Behavior
After life cycle escalation has moved an unbuffered OTP software partition into `ErrorSt`, a TL-UL read to that partition's software window must still complete with an error response. The read response must assert the TL-UL error indication (`d_error`), return `d_data` as 0, and present a valid completion so the request does not remain outstanding on the bus.

## Actual Behavior
After `lc_escalate_en` is asserted, the partition enters `ErrorSt`, but a subsequent TL-UL read to the software window does not return the expected error completion. The request is visible on the request side, yet no valid response is returned, so neither `d_error` nor zero data is observed.

## Affected Function
The bug affects the OTP controller's TL-UL software-window read path for unbuffered software partitions once the partition finite-state machine has entered its terminal error state because of life cycle escalation.

## Trigger Condition
Let an unbuffered OTP software partition finish initialization so its TL-UL software window is available, assert `lc_escalate_en` to force that partition into `ErrorSt`, and then issue a TL-UL read to the partition's software window.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
