OpenTitan's RISC-V debug module (`rv_dm`) does not correctly report a System Bus Access (SBA) write failure when the downstream TL-UL (TileLink Uncached Lightweight) target returns an error response. SBA is the path that lets an external debugger access memory-mapped addresses through JTAG and the Debug Module Interface (DMI). In the failing case, the debugger issues a normal SBA write, the request is accepted, and the target later responds with a TL-UL error. That response is currently dropped, so the debugger can observe the transaction without any corresponding SBA error being recorded.

This affects the `rv_dm` SBA path, specifically the logic that turns TL-UL response errors into status in the System Bus Control and Status (`SBCS`) register.

Expected behavior: when an SBA write receives a TL-UL error response from the addressed target, `rv_dm` must update `SBCS.sberror` to the SBA bad-address / bus-access error classification so the debugger can tell that the access failed. The failure must not be reported as a busy error (`sbbusyerror`), and it must not be indistinguishable from a timeout or a successful completion.

Trigger condition: a debugger-initiated SBA write reaches the TL-UL system bus and the downstream target returns an error response for that write on the response path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
