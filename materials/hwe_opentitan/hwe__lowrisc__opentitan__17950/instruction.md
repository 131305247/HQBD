The bug is in the CSRNG (Cryptographically Secure Random Number Generator) core's `cs_aes_halt` request/acknowledge interface with the Entropy Source IP. This interface is used when the Entropy Source asks CSRNG to enter a halted state before the Entropy Source performs SHA3 work.

The affected behavior is CSRNG's generation of `cs_aes_halt_ack`. Once the Entropy Source asserts `cs_aes_halt_req` and CSRNG has completed any in-flight AES activity, CSRNG is expected to assert `cs_aes_halt_ack` and keep that acknowledge asserted until the requester deasserts `cs_aes_halt_req`. `cs_aes_halt_ack` must therefore behave as a level-sensitive acknowledge for a four-phase handshake, not as a one-cycle pulse.

CSRNG currently acknowledges the request with a single-cycle pulse. If `cs_aes_halt_req` remains high after that first acknowledge cycle, `cs_aes_halt_ack` drops on the next cycle even though the request is still asserted. This prematurely ends the acknowledged-halt state from the requester's point of view.

The failure is triggered when the Entropy Source keeps `cs_aes_halt_req` asserted for multiple cycles after CSRNG first acknowledges it, instead of dropping the request immediately. This includes the boundary case where the halt request arrives while CSRNG is still finishing current work and then remains asserted after CSRNG becomes idle enough to acknowledge it.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
