## Description
The bug is in OpenTitan's `prim_arbiter` primitive. If one requester has already been selected but the downstream interface keeps `arb_ready` low, a later higher-priority requester can replace the first requester before any `arb_valid && arb_ready` handshake occurs. This changes the granted requester and `arb_data` for a transfer that is still pending. The problem can appear on TileLink Uncached Lightweight (TL-UL) request paths such as `tlul_socket_m1`, where the downstream side may observe request information change without a new handshake.

## Expected Behavior
After `prim_arbiter` raises `arb_valid` for a requester, that same requester and its associated `arb_data` must remain selected until the transfer is accepted with `arb_valid && arb_ready`. If another requester asserts later while the first transfer is stalled, it must wait for the next arbitration opportunity. On TL-UL paths, this means request fields carried through the arbiter, such as address or write data, must not change while `valid` remains asserted and `ready` is low.

## Actual Behavior
While a transfer is stalled by `arb_ready == 0`, asserting a later higher-priority request can change the arbiter output before the original transfer is accepted. The pending transfer can therefore appear to switch to the newer request, changing the observed grant and forwarded data without an acceptance handshake.

## Affected Function
The affected functionality is `prim_arbiter`'s handling of a request that has already been selected but has not yet been accepted.

## Trigger Condition
This occurs when a requester is selected, `arb_valid` remains high, the downstream interface applies backpressure with `arb_ready == 0`, and another requester with higher priority becomes active before the stalled transfer is accepted.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
