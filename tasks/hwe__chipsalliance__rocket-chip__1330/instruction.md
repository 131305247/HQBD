Rocket Chip's generated Verilog `AsyncResetReg` module does not reliably hold its output low when reset is already asserted at startup. `AsyncResetReg` is the asynchronously reset register blackbox used in Rocket Chip RTL, and when `rst` starts high, especially with randomized register initialization enabled, its output `q` can come up as `X` or a randomized bit even though reset is still asserted. The expected behavior is specific: `q` must remain `0` for the entire time `rst` is high, and after `rst` is deasserted the module should resume normal operation and capture `d` on the next enabled rising clock edge. The bug is triggered by starting the design with `rst` asserted during initialization.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
