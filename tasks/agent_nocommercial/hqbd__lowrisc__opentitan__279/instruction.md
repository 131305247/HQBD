## Description
`tlul_adapter_reg` is the device-side TileLink Uncached Lightweight (TL-UL) register adapter used by OpenTitan peripherals. It accepts TL-UL requests on the A channel and returns completions on the D channel. When a host sends a request whose A-channel opcode is not one of the supported register-access operations (`Get`, `PutFullData`, or `PutPartialData`), the adapter can still treat the transaction as a normal access and return a completion that does not indicate an error.

## Expected Behavior
An unsupported TL-UL A-channel opcode must not be reported as a successful register access. `tlul_adapter_reg` should return a D-channel error response for that transaction: the response opcode should be `AccessAck`, `d_error` must be asserted, and the original source ID must be preserved so the error is attributed to the correct request.

## Actual Behavior
With an illegal A-channel opcode, the adapter can produce a normal-looking `AccessAck` response without asserting `d_error`, which makes the malformed request appear successful to the host.

## Affected Function
This bug affects the device-side request validation and D-channel error reporting logic in `tlul_adapter_reg`.

## Trigger Conditions
The bug is triggered when a host issues a TL-UL register request through `tlul_adapter_reg` with an unsupported A-channel opcode.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
