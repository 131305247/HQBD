When an external debug halt request (`debug_req`) arrives while Ibex is executing a regular instruction, the controller logic that enters debug mode saves the current instruction address in the debug return PC CSR (`dpc`) instead of the address of the following instruction. After the core executes the debug return instruction (`dret`), execution resumes from that saved `dpc`, so the interrupted instruction is executed a second time. For halt-request debug entry, `dpc` must hold the next instruction address, and the first instruction executed after `dret` must be the instruction that would have followed the interrupted one.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
