## Description
The OpenTitan Key Manager IP (`keymgr`) consumes derived values from the KMAC (Keccak Message Authentication Code) application interface. When KMAC masking is enabled, that interface returns two shares. When KMAC masking is disabled, the interface returns the effective derived value in share 0 and drives share 1 to all zeroes. `keymgr` currently still validates the response as if both shares must contain valid masked data, so an unmasked KMAC response can be misclassified as invalid output.

## Expected Behavior
`keymgr` must interpret KMAC output using the same masking assumption as the KMAC IP. In builds where KMAC masking is disabled, a KMAC response with a valid value in share 0 and all zeroes in share 1 must be accepted as valid. After the key manager has been initialized, an advance operation that receives such a response should complete successfully and move the key manager to its next working state instead of reporting an invalid-output error.

## Actual Behavior
With KMAC masking disabled, `keymgr` treats share 1 being all zeroes as a bad KMAC result. In the failing case above, the advance operation fails with an invalid-output condition and the key manager transitions to its disabled state instead of continuing normal operation.

## Affected Module
This bug affects the OpenTitan Key Manager IP (`keymgr`), specifically the control logic that validates KMAC application-response data during key-manager advance operations.

## Trigger Condition
The bug is triggered when OpenTitan is built with KMAC masking disabled and `keymgr` receives an unmasked KMAC response: share 0 contains a valid derived value and share 1 is zero. A concrete reproducer is an advance operation issued after key-manager initialization under that configuration.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
