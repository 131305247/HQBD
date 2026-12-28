## Description
The bug is in the Entropy Distribution Network (EDN) core's automatic-request generate-command path, specifically the logic that feeds the internal generate-command FIFO (`gencmd_fifo`) while EDN is issuing a generate command to the Cryptographically Secure Random Number Generator (CSRNG).

## Expected Behavior
If EDN is disabled during this automatic-request flow, the disable transition must not cause `gencmd_fifo` to accept a command word containing unknown (`X`) bits. After disable, either no additional word should be pushed into `gencmd_fifo`, or any pushed word must be fully defined.

## Actual Behavior
When software disables EDN during `AutoSendGenCmd`, `gencmd_fifo` can still receive one more entry, and that entry can contain unknown (`X`) data instead of a defined generate command word.

## Trigger Conditions
This occurs when software disables EDN while automatic request mode is in `AutoSendGenCmd`, the state used to send a generate command. At that disable boundary, `gencmd_fifo` can still be written even though the command value is no longer guaranteed to be defined.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
