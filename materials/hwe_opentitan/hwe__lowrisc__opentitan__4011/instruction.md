## Description
OpenTitan's CSRNG (Cryptographically Secure Random Number Generator) contains a block encryption path that can either run an AES encryption round or return the input block unchanged through a bypass path. That bypass is intended to be available only when the lifecycle Design-for-Test (DFT) enable allows it. In the current behavior, asserting the bypass request can disable AES even when the lifecycle DFT enable is Off.

## Expected Behavior
For a CSRNG block encryption request, if the lifecycle DFT enable is Off, the bypass request must be ignored and the AES cipher must still run. The request should still complete normally, preserve the associated command and instance ID, and return the AES-transformed output block rather than the original input block. The bypass path may only take effect when the lifecycle DFT enable explicitly allows DFT operation.

## Actual Behavior
When bypass is requested while the lifecycle DFT enable is Off, the CSRNG block encryption path can still bypass the AES cipher. The request completes, but the returned data block is the same as the input block instead of an AES output.

## Affected Function
CSRNG `block_encrypt`, specifically the lifecycle gating of the AES cipher bypass in the CSRNG block encryption path.

## Trigger Conditions
This occurs when a CSRNG block encryption request asserts the bypass path while the lifecycle DFT enable input is Off.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
