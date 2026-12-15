XiangShan's FDP data-prefetch logic uses CounterFilter to track incoming load requests. CounterFilter can fire its internal enqueue assertion during legal sustained traffic: when multiple load pipeline ports send back-to-back load requests for several cycles, the filter may report that no allocation slot is available and abort simulation even though those requests should still be accepted. The affected component is the CounterFilter used by FDP. The expected behavior is that CounterFilter must continue accepting valid consecutive load allocations from the load pipeline without raising an internal overflow or enqueue assertion.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
