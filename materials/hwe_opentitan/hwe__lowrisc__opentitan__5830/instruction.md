## Description
The Entropy Source (ENTROPY_SRC) IP and the Cryptographically Secure Random Number Generator (CSRNG) IP can both use power-hungry cryptographic datapaths in the background. In the affected path, ENTROPY_SRC uses its SHA3 conditioning path while CSRNG uses its AES cipher datapath. The affected functionality is the inter-module coordination between these two IPs that is needed to avoid a worst-case chip power spike when both datapaths would otherwise be active at the same time.

## Expected Behavior
The `entropy_src` and `csrng` IPs should expose an explicit coordination mechanism at their module boundary so an integration can prevent the SHA3 conditioning work in ENTROPY_SRC and the AES work in CSRNG from running simultaneously. This requirement belongs to the public interface between the two IPs, not only to one specific top-level integration.

## Actual Behavior
The current `entropy_src`/`csrng` IP boundary does not provide that coordination path. As a result, the design cannot express the power-spike-prevention contract between these two IPs at their integration boundary.

## Trigger Conditions
The issue is relevant when both IPs are present in a design, ENTROPY_SRC is configured to use its conditioning path instead of bypassing it, and CSRNG may still have AES activity in progress when ENTROPY_SRC needs to start conditioning.

## Implementation Constraint
The coordination mechanism between `entropy_src` and `csrng` should expose boundary signals using the exact tokens `cs_aes_halt_i` and `cs_aes_halt_o`, so integration can explicitly stall the SHA3/AES power-hungry datapaths when needed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
