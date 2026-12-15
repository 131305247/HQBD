## Description
OpenTitan clock manager (`clkmgr`) uses the `prim_clock_meas` primitive to monitor root clocks against an always-on (AON) reference clock. In the timeout path that detects a stopped measured clock from the reference-clock domain, the timeout margin is too large.

## Affected Function
The affected functionality is the `prim_clock_meas` timeout check that `clkmgr` uses to detect when a measured root clock stops while the AON reference clock continues running.

## Expected Behavior
After monitoring has fully enabled and the reference-side enable is active, halting the measured clock should cause the reference-domain timeout indication to assert after the normal synchronization delay of the timeout mechanism. A stopped clock should not remain undetected for a couple of extra AON cycles once checking is active.

## Actual Behavior
A measured clock can be absent for a couple of AON cycles without a timeout being reported, even though timeout checking is already enabled. This weakens the timeout mechanism and can allow a short clock stoppage to go undetected.

## Trigger Condition
The issue appears when `prim_clock_meas` is already in steady-state monitoring, the AON reference clock keeps toggling, and the measured clock is then turned off.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
