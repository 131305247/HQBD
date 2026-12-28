The OpenTitan always-on timer (AON timer) wakeup request path does not satisfy the power manager (`pwrmgr`) wakeup protocol. The power manager does not latch incoming wakeup requests, so each wakeup source must hold its wakeup output high until software acknowledges the event by clearing that source's recorded wakeup cause.

For the AON timer, when its wakeup threshold expires while sleep mode is active, the timer records the wakeup cause and asserts its wakeup request. If the system then exits sleep because of that wakeup before software clears the AON timer wakeup cause register (`WKUP_CAUSE`), the wakeup request must remain asserted. It should deassert only after software clears `WKUP_CAUSE`. The observed bug is that the AON timer wakeup request can drop as soon as sleep mode is exited, even though the wakeup cause is still set and software has not acknowledged it.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
