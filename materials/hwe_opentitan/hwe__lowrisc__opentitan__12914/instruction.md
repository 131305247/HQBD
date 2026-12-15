## Description
In the OpenTitan Flash Controller IP, the program FIFO level interrupt (`prog_lvl`) is generated from the current `prog_fifo` depth without distinguishing whether that depth changed because software deposited data or because an active flash program operation withdrew data. As a result, `prog_lvl` can assert immediately after software writes program words into `prog_fifo`, creating a false indication that the controller is ready for a refill.

## Expected Behavior
`prog_lvl` is a refill interrupt for the program FIFO. It should assert only after a flash program operation withdraws entries from `prog_fifo` and the remaining FIFO depth reaches the configured program FIFO interrupt threshold. Software writes that deposit data into `prog_fifo` must not assert `prog_lvl`.

## Actual Behavior
During an in-progress flash program transaction, `prog_lvl` can assert as soon as software writes data into `prog_fifo`, before the controller has consumed any queued program word.

## Trigger Conditions
This appears when a flash program operation is already running and the program FIFO interrupt threshold is configured to a low value such as 1 entry. In that state, writing program words into `prog_fifo` can incorrectly raise `prog_lvl` even though no withdrawal-based refill condition has occurred.

## Affected Function
The affected logic is the OpenTitan Flash Controller IP's program FIFO level interrupt generation for `prog_lvl`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
