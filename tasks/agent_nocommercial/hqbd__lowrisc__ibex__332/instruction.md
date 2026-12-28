The Ibex instruction-fetch prefetch buffer can change the address on the external instruction request interface before the current request has completed its request/grant handshake. When an instruction fetch request is still pending and a branch redirects fetching to a different address, `instr_req_o` remains asserted but `instr_addr_o` can incorrectly switch from the original fetch address to the branch target before `instr_gnt_i` arrives. This affects the prefetch buffer and instruction-side request path. The correct behavior is that, once an instruction fetch request is pending, the corresponding `instr_addr_o` must remain stable until the `instr_req_o`/`instr_gnt_i` handshake completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
