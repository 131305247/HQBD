## Description
The OTP (One-Time Programmable) controller's secret-data scrambling path can corrupt an encrypt/decrypt round trip. In `otp_ctrl_scrmbl`, data encrypted with a secret partition scrambling key and then decrypted with the same key can come back as a different 64-bit value instead of the original plaintext.

## Expected Behavior
For the OTP controller's secret partition scrambling path, an `Encrypt` operation followed by a `Decrypt` operation with the same secret key selection must be lossless: decrypting the produced ciphertext must return exactly the original 64-bit plaintext, and the scrambler must complete the operation without entering an FSM error state.

## Actual Behavior
In the current implementation, the decrypt path is not consistent with the way the iterative one-round PRESENT block-cipher primitive advances its key-schedule index. As a result, `otp_ctrl_scrmbl` can produce ciphertext that its own decrypt path does not recover to the original plaintext, so secret data read back from OTP does not match what was previously written.

## Affected Function
This affects the OTP controller secret partition scrambling datapath in `otp_ctrl_scrmbl`, specifically the encrypt/decrypt path that uses the PRESENT block-cipher primitive (`prim_present`) and the derived decryption key for secret-partition data.

## Trigger Condition
The bug is triggered when `otp_ctrl_scrmbl` performs an `Encrypt` operation on secret-partition data and then performs the matching `Decrypt` operation on that ciphertext with the same secret key selection in the iterative one-round PRESENT configuration used by the OTP scrambler.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
