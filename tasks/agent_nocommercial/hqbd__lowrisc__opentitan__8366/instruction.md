## Description
The Key Manager (keymgr) obtains fresh reseed entropy from the Entropy Distribution Network (EDN). In the keymgr reseed controller, the EDN request signal is derived from the live software-programmable `reseed_interval_i` value, so changing that interval while a reseed transaction is pending can alter the request in the middle of the EDN handshake.

## Affected Function
This affects the Key Manager IP's reseed controller (`keymgr_reseed_ctrl`), which issues EDN reseed requests for keymgr.

## Expected Behavior
Once keymgr starts an EDN reseed transaction, the EDN request for that transaction must remain asserted until the corresponding EDN acknowledge and entropy data are returned and the reseed completes. Software writes to `reseed_interval_i` should only influence when a future automatic reseed is due; they must not change the state of a request that is already in flight.

## Actual Behavior
Because the request depends on the current `reseed_interval_i`, software can influence EDN request timing by rewriting that interval. In particular, a request that has already been asserted can deassert before the EDN response arrives, violating the EDN handshake protocol.

## Trigger Condition
The failure occurs when keymgr has asserted an EDN reseed request and software updates `reseed_interval_i` before the EDN response returns. One observed case is increasing the interval after the request goes high, which causes the outstanding request to drop before reseeding finishes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
