## Description
OpenTitan's register generator (`reggen`) can build a register top with a TL-UL (TileLink Uncached Lightweight) window, where a sub-range of an IP block's address space is forwarded to a downstream TL-UL interface instead of the normal register bank. In that generated window path, the HMAC register top, and similarly SPI Device, can accept a window-targeted request even when the downstream window interface is stalled.

## Expected Behavior
A request that targets the TL-UL window must not be accepted at the IP's external TL-UL device port until the selected downstream window interface is ready to receive it. Back-pressure from the window side must propagate to the boundary of the register top. In HMAC, this must also hold for a request at the first address that is routed to the window, not only for later addresses inside the window range.

## Actual Behavior
The generated window route can accept the request before the downstream window interface is ready. This hidden buffering creates extra in-flight acceptance at the IP boundary, which is why HMAC and SPI Device appear to allow more outstanding TL-UL requests than intended.

## Affected Function
The affected logic is the `reggen`-generated TL-UL window routing in `*_reg_top` modules that use `tl_socket_1n` to steer traffic between the normal register bank and a window interface.

## Trigger Condition
The bug appears when a TL-UL bus master sends a request to a window-mapped address, including the boundary where HMAC traffic first switches from the register bank to the window, while the selected downstream window interface is not ready to accept the request.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
