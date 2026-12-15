## Description
OpenTitan's Reset Manager (rstmgr) generates power-on reset (POR) signals and downstream reset sources for the always-on domain and for non-always-on power domains. There is a bug in the non-always-on reset path: when a non-always-on `por_ni` input drops unexpectedly, the downstream resets for that domain are still effectively dependent on synchronous propagation through the domain's fast clocks.

## Affected Function
The affected logic is rstmgr's reset propagation for a non-always-on power domain, specifically the path from a non-always-on POR event to that domain's POR-generated reset, life cycle reset source, and system reset source.

## Trigger Condition
The bug is triggered when a non-always-on POR asserts unexpectedly, such as during a power instability rather than an intentional low-power transition, while the fast clocks for that domain are stopped or disappear at the same time.

## Expected Behavior
For a non-always-on power domain, asserting `por_ni` must deterministically place that domain in reset even when its fast clocks are unavailable. While `por_ni` remains asserted, rstmgr must keep that domain's POR-generated reset, life cycle reset source, and system reset source asserted. After `por_ni` is released and normal clocking resumes, those reset sources may return inactive.

## Actual Behavior
In the failing case, the non-always-on POR event occurs, but the downstream life cycle reset source and system reset source for that domain do not assert if the fast clocks are absent. As a result, an unexpected POR drop does not fully reset logic on that non-always-on power rail.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
