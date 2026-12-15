## Description
CVA6 vendors a Spike ISA simulator with CVXIF support for custom RISC-V instructions. In the decoder path for CVXIF instructions with `funct3 = 0` that do not use the optional third source register (`rs3`), an unsupported instruction encoding can be decoded as a valid CVXIF operation instead of being rejected.

## Expected Behavior
The vendored Spike CVXIF decoder must accept only the explicitly supported encodings for this instruction form. If a `funct3 = 0` CVXIF instruction without `rs3` uses an unsupported `funct7` encoding, Spike must raise an illegal-instruction trap rather than execute it as a supported custom operation.

## Actual Behavior
Some unsupported encodings in this decode path are treated as if they were supported CVXIF instructions. As a result, an invalid custom instruction may execute instead of trapping as illegal.

## Affected Function
The vendored Spike ISA simulator's CVXIF custom-instruction decoder for `funct3 = 0` instructions without the optional `rs3` source register.

## Trigger Condition
This occurs when a CVXIF custom instruction enters the `funct3 = 0` decode path without `rs3` and uses an unsupported `funct7` value that the decoder incorrectly accepts as a supported operation.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
