## Description
In the OpenTitan AES IP, automatic operation can start an encryption too early after software clears the key, initialization vector (IV), and data input registers. The issue is observed in Cipher Feedback (CFB) mode: software writes `DATA_IN_3`, clears the key/IV/data input registers, and then writes the key, IV, and only `DATA_IN_0` through `DATA_IN_2` for the next transaction. Even though the last word of the new 128-bit input block has not been rewritten, the AES block can leave `IDLE` and later produce output.

## Expected Behavior
After software clears the AES key, IV, and data input registers, automatic mode must treat the next input block as incomplete until software rewrites all four `DATA_IN` registers (`DATA_IN_0` through `DATA_IN_3`) for that block. A `DATA_IN_3` write that happened before the clear must not satisfy the start condition for the post-clear transaction. In the sequence above, the AES block should remain idle and must not produce output until `DATA_IN_3` is written again after the clear. Once all four `DATA_IN` registers have been rewritten after the clear, the new encryption may start normally.

## Actual Behavior
If `DATA_IN_3` is written before the clear, the AES block can still start a new automatic encryption after the clear once the key, IV, and only `DATA_IN_0` through `DATA_IN_2` are rewritten. That causes encryption to run even though the post-clear input block is still missing `DATA_IN_3`.

## Affected Function
The affected functionality is the AES IP automatic-start logic that determines whether a complete 128-bit input block has been provided after the key, IV, and data input registers are cleared.

## Trigger Condition
This occurs when the AES IP is in automatic mode, configured for Cipher Feedback (CFB), `DATA_IN_3` is written, the key/IV/data input registers are cleared, and software then rewrites the key, IV, and only `DATA_IN_0` through `DATA_IN_2`. Under that sequence, the block may start before `DATA_IN_3` is rewritten after the clear.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
