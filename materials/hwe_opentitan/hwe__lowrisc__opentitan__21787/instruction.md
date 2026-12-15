## Description
OpenTitan's Entropy Source IP contains a SHA3/Keccak-based conditioner and a `cs_aes_halt` request/acknowledge interface to CSRNG (Cryptographically Secure Random Number Generator). This interface is intended to prevent simultaneous activity in the Entropy Source conditioner and CSRNG's internal AES engine, which can otherwise create chip-level power spikes.

## Affected Function
The affected functionality is the Entropy Source conditioner path that starts Keccak processing and coordinates that processing with CSRNG through the `cs_aes_halt` interface.

## Expected Behavior
Whenever the Entropy Source is about to start a Keccak operation, it must assert `cs_aes_halt_req`, wait until CSRNG acknowledges that its AES engine is halted, and keep the request asserted until the Keccak operation completes. Keccak must not be active in any cycle where the `cs_aes_halt` request/acknowledge handshake is not active.

## Actual Behavior
`entropy_src` can activate its SHA3/Keccak conditioner before the `cs_aes_halt` handshake is active, or while the halt request is not asserted at all. As a result, Keccak can run concurrently with CSRNG's AES engine instead of being serialized behind the halt handshake.

## Trigger Conditions
The bug is exposed when the Entropy Source is actively conditioning entropy at a sustained high rate and the conditioning pipeline experiences significant backpressure, causing Keccak operations to be triggered frequently or with very little spacing between runs.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
