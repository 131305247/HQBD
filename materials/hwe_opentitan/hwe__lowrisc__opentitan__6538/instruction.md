## Description
OpenTitan's CSRNG (Cryptographically Secure Random Number Generator) RTL mishandles the software-application `GEN` command. In the CSRNG zero-seed NIST SP 800-90A known-answer-test flow, the `GENBITS` register value produced by RTL does not match the value expected by DV.

## Expected Behavior
If the software application first instantiates CSRNG in deterministic mode with no additional seed data (`INS` with `clen = 0`, which uses the all-zero seed) and then issues `GEN` with no additional data (`clen = 0`) requesting one 128-bit block (`glen = 1`), the four 32-bit reads from the software-visible `GENBITS` register should match the NIST known-answer-test output for that zero-seed generate operation.

## Actual Behavior
For that command sequence, the RTL returns `GENBITS` data that disagree with the DV model / NIST expected result.

## Affected Function
This affects the CSRNG IP's RTL generate-command path that drives the software-visible `GENBITS` output.

## Trigger Condition
The mismatch is reproducible when CSRNG is instantiated with the all-zero deterministic seed and the next software-application `GEN` request asks for a single 128-bit block with no additional data.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
