## Description
In the Entropy Distribution Network (EDN) IP, the fatal error reporting interface is inconsistent for the output first-in, first-out (FIFO) path. The issue report notes that the `ERR_CODE` register describes bits `[19:2]` as reserved, but writing value `2` to `ERR_CODE_TEST` can still trigger a fatal alert. Bit 2 is associated with the output FIFO error source, so the software-visible status map does not match the error-injection map.

## Expected Behavior
`ERR_CODE_TEST` and `ERR_CODE` should use the same error-bit mapping. When software writes `2` to `ERR_CODE_TEST`, the EDN should report the corresponding fatal error source in `ERR_CODE[2]` instead of treating bit 2 as reserved. This makes the alert source identifiable to firmware.

## Actual Behavior
Writing `2` to `ERR_CODE_TEST` can trigger the fatal alert path, but `ERR_CODE[2]` is not exposed as a defined output FIFO error status bit. Software can therefore observe a fatal EDN failure without a matching `ERR_CODE` indication for that source.

## Affected Function
The affected functionality is EDN fatal error status and error-injection handling for the output FIFO path, specifically the mapping between the `ERR_CODE_TEST` and `ERR_CODE` registers.

## Trigger Condition
The inconsistency is observable when software writes value `2` to the EDN `ERR_CODE_TEST` register to inject the output FIFO fatal error condition.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
