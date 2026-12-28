During a cold-boot power-up, OpenTitan's power manager (`pwrmgr`) generates a life-cycle strap sampling request for the pin multiplexor (`pinmux`), which captures boot-time life-cycle configuration straps. In the fast power-up sequence, this request can be asserted too early: immediately after life-cycle initialization completes, even though the system reset request is still asserted and the Read-Only Memory (ROM) controller has not yet reported both `done` and `good`.

The expected behavior is specific and testable: on the power-up path, `pwrmgr` must assert the life-cycle strap sampling request only after the system reset request has been released and after the ROM controller has completed its boot checks successfully (`done` and `good` are both true).

This bug affects the `pwrmgr` fast power-up finite state machine and its strap-sampling interface to `pinmux`. It is triggered during boot when life-cycle initialization completes before system reset release and before ROM-controller success has been observed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
