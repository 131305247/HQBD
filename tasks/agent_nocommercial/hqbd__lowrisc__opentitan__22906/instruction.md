## Description
OpenTitan's CSRNG (Cryptographically Secure Random Number Generator) accepts application commands through per-interface command staging logic (`cmd_stage`). The affected functionality is the CSRNG software application interface (`SW_APP`) command path in this staging logic. An unsupported application-command opcode can be accepted far enough into that path to leave the interface stuck instead of being rejected cleanly.

## Expected Behavior
If `SW_APP` submits an unsupported application command, CSRNG should treat it as a recoverable error without leaving that interface unusable. After the recoverable alert for the invalid request is handled and cleared, a later valid `instantiate` command followed by a valid `uninstantiate` command on the same interface should still complete normally and report successful completion.

## Actual Behavior
An unsupported command can raise the recoverable alert but still leave the `SW_APP` command staging path wedged. After that happens, later legal commands on the same interface may no longer complete as expected. In particular, a normal `instantiate` followed by `uninstantiate` sequence can stop reaching its completion indication even though both commands are valid.

## Trigger Condition
This is triggered when the software application interface receives an unsupported generate-like application command that also carries extra command words, i.e. a nonzero command-length field (`clen`). The failure is especially visible with a multiword invalid request such as the reserved `GENU` opcode with `clen = 2`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
