## Description
In `issue_read_operands`, CVA6 does not always preserve the full 32-bit original instruction for instructions sent through the CVXIF offload path, the interface used to hand an issued instruction to the extension/offload unit. In the failing case, the value forwarded for that instruction can collapse to a 1-bit value instead of the instruction word that was actually issued.

## Expected Behavior
When a CVXIF offload instruction is issued, the original 32-bit instruction associated with that same issue port must be forwarded unchanged. If that stored instruction is later reported through the offload interface or reused for trap reporting, it must exactly match the instruction that triggered the operation.

## Actual Behavior
The design can forward `0` or `1` instead of the real instruction encoding. A reported symptom is that trapping on a floating-point instruction while the FPU is disabled can produce `mtval = 1` instead of the original instruction value, for example `0x0002b007`.

## Affected Function
The bug affects original-instruction handling for the CVXIF offload path in `issue_read_operands`.

## Trigger Condition
The issue is triggered when an instruction is issued through the CVXIF offload path and CVA6 needs to preserve the original instruction word for that issued operation, including the reproduced case where the instruction is accepted on issue port 0.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
