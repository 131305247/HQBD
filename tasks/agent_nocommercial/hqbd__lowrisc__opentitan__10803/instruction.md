## Description
OpenTitan's ENTROPY_SRC IP runs Adaptive Proportion and Markov health tests over multi-line random number generator (RNG) input windows. The `CONF.THRESHOLD_SCOPE` field is intended to make both tests use the same interpretation of a window. When this field is enabled, both tests should treat the four RNG lines as one combined stream for thresholding and for the reported test counts.

## Expected Behavior
With multi-line RNG input active and `CONF.THRESHOLD_SCOPE` enabled, both the Adaptive Proportion test and the Markov test must compare a single aggregate count, summed across all RNG lines in the window, against their configured high and low thresholds. The reported high and low counts for each test must reflect that same aggregate-by-sum interpretation.

## Actual Behavior
The two health tests do not honor `CONF.THRESHOLD_SCOPE` consistently. The Adaptive Proportion test already behaves as an aggregate-by-sum check, but the Markov test still evaluates each RNG line separately and derives its high and low results from per-line extrema. As a result, enabling `CONF.THRESHOLD_SCOPE` does not actually make both tests operate on the same scope, and the Markov test's threshold comparisons and reported counts do not match the configured mode.

## Affected Function
The bug affects the ENTROPY_SRC health-test logic for the Adaptive Proportion and Markov tests, specifically the logic that applies `CONF.THRESHOLD_SCOPE` to multi-line RNG windows.

## Trigger Condition
The mismatch appears when software enables `CONF.THRESHOLD_SCOPE` while ENTROPY_SRC is processing normal multi-line RNG input rather than single-lane mode.

## Implementation Constraint
The implementation should provide the software-visible control `CONF.THRESHOLD_SCOPE`, and the DV/config layer should expose a corresponding threshold-scope enable token named `ht_threshold_scope_pct` so tests can force this mode on.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
