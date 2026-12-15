## Description
The affected module is the OpenTitan key manager (`keymgr`) control and fault-capture path for KMAC (Keccak Message Authentication Code) digest responses. During key manager operations that wait for a KMAC digest, the returned masked digest shares are checked for invalid values.

## Expected Behavior
If the KMAC response for an in-flight key manager operation contains an invalid digest that should be classified as `FAULT_STATUS.KMAC_OUT` — for example, one returned digest share is all 0s or all 1s — the key manager must attribute that fault to the same operation. That operation must complete as a failure, not as a success, and software must be able to observe the `KMAC_OUT` fault for that transaction.

## Actual Behavior
When the invalid KMAC digest becomes visible only as the KMAC transaction is completing, the key manager can miss the `KMAC_OUT` fault. In that case, the operation completion is reported without the expected fault record, so software may observe a successful completion even though the returned digest was invalid.

## Trigger Condition
This occurs when a key manager operation that uses KMAC reaches the end of the KMAC response and one of the returned masked digest shares is all 0s or all 1s.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
