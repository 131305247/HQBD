## Description
The bug affects OpenTitan's `tlul_adapter_sram`, the TileLink Uncached Lightweight (TL-UL) adapter that converts TL-UL bus transactions into SRAM accesses. When the adapter receives a TL-UL request-channel (A-channel) transaction with an unsupported `a_opcode`, it can treat that beat as a real SRAM access instead of rejecting it locally as a protocol error.

## Expected Behavior
`tlul_adapter_sram` must validate each incoming TL-UL request before asserting its SRAM request output. If `a_opcode` is not one of the supported commands (`Get`, `PutFullData`, or `PutPartialData`), the adapter must not issue an SRAM request. Instead, it must complete that transaction on the TL-UL response channel (D-channel) with `AccessAck`, `d_error` asserted, and the original source ID.

## Actual Behavior
With the buggy implementation, an A-channel beat with an illegal `a_opcode` can still be forwarded onto the SRAM request interface. As a result, an invalid TL-UL transaction can reach the memory-side logic, and the host may fail to receive the required local error response for that transaction.

## Affected Function
The affected logic is the `tlul_adapter_sram` request admission and error-response handling for invalid TL-UL opcodes.

## Trigger Condition
This occurs when `tlul_adapter_sram` accepts a TL-UL request whose opcode is outside the legal command set while the rest of the request fields are otherwise valid and the downstream SRAM side is ready to take a request.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
