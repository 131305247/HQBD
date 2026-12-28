Caliptra's SoC interface (`soc_ifc`) includes watchdog timers that firmware programs through memory-mapped registers. In Verilator-based runs, watchdog Timer1 can report a timeout much too early: after firmware writes a large timeout value to `CPTRA_WDT_TIMER1_TIMEOUT_PERIOD_0/1`, enables Timer1, and issues a restart, the Timer1 timeout status in `CPTRA_WDT_STATUS` and the corresponding watchdog notification status can become asserted during a short polling delay even though the programmed timeout window should still be far in the future. The correct behavior is that, for this sequence, Timer1 must remain inactive during that bounded delay and must not indicate a timeout until the configured timeout period has actually elapsed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
