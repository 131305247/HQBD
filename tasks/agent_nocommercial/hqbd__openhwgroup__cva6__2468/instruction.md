## Description
In CVA6 configurations that do not implement performance counters, accesses to the machine Control and Status Register (CSR) `mcountinhibit` are handled incorrectly. The core raises an exception when software accesses this CSR, even though the CSR is still architecturally visible in that configuration.

## Expected Behavior
When performance counters are not implemented, reading `mcountinhibit` must complete without an exception and return `0`. Writing `mcountinhibit` must also complete without an exception, and the CSR must remain `0` after the write. In other words, the CSR is accessible to software but behaves as a hard-wired zero register when performance counters are absent.

## Actual Behavior
On builds without performance counter support, a read or write access to `mcountinhibit` raises a CSR access exception instead of completing normally.

## Affected Function
The bug affects CVA6 machine CSR handling for `mcountinhibit`, the CSR associated with performance-counter inhibit control.

## Trigger Condition
The bug is triggered when CVA6 is built with performance counters disabled and machine-mode software reads or writes `mcountinhibit`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
