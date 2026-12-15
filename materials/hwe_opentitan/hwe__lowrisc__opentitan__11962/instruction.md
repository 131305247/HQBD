## Description
OpenTitan's KMAC (Keccak Message Authentication Code) IP has prefix control/status registers (CSRs) that hold the cSHAKE/KMAC function-name and customization prefix. The key manager (KeyMgr) also depends on this prefix when it uses KMAC internally. The bug is that software can still rewrite a KMAC prefix CSR after a KMAC operation has started and the engine is no longer idle.

## Expected Behavior
Once a KMAC operation has started, the prefix CSRs must remain unchanged until that operation finishes and the KMAC engine returns to the idle state. A write attempted while the engine is busy must not change the stored prefix value.

## Actual Behavior
A write to a prefix CSR during an active KMAC operation can change the stored prefix value before the engine returns to idle. As a result, the prefix setting is not guaranteed to stay stable for the full duration of the request, which is also unsafe for KeyMgr operations that rely on the same KMAC prefix setting.

## Trigger Condition
Program the KMAC prefix CSRs, start a KMAC operation, wait until the KMAC engine has left the idle state, and then write a new value to a prefix CSR before the operation completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
