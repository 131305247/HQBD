The affected component is the Mask ROM shutdown finalization path in OpenTitan's silicon_creator subsystem. During fatal shutdown, this path reports a ROM error code and may redact parts of that code based on the chip lifecycle state and an OTP (One-Time Programmable) setting that controls ROM error reporting.

Expected behavior: if shutdown is entered while the chip is in the RMA (Return Material Authorization) lifecycle state, the reported error code must not be redacted. Even when the OTP error-reporting setting requests module redaction, `shutdown_finalize()` should emit the original full ROM error value.

Actual behavior: the current shutdown reporting path still follows the OTP redaction setting in RMA. When module redaction is configured, the reported shutdown error loses its module information instead of remaining fully visible.

Trigger condition: invoke `shutdown_finalize()` with a nonzero ROM error while the lifecycle state is RMA and the OTP error-reporting policy is set to redact the module portion of the error code.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
