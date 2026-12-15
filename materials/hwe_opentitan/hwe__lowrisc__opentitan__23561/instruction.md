## Description
The OpenTitan CSRNG (Cryptographically Secure Random Number Generator) does not locally escalate when the CSRNG command-stage state machine enters an illegal state while CSRNG is actively processing a command. The fault is reported as a fatal condition, but the CSRNG main state machine does not lock up.

## Expected Behavior
If the CSRNG command-stage state machine detects an illegal state encoding, CSRNG must treat that structural fault as a local-escalation event: it must force the CSRNG main state machine into its terminal error or lockup state and stop normal processing, in addition to reporting the fatal condition.

## Actual Behavior
When a command-stage state-machine fault is injected, CSRNG reports the fatal condition, but the CSRNG main state machine continues running instead of transitioning into its terminal error state.

## Affected Function
The affected logic is the CSRNG core's local-escalation path from command-stage state-machine fault detection to the CSRNG main state machine.

## Trigger Condition
The bug is triggered when the CSRNG command-stage state machine enters an illegal state while CSRNG is enabled and handling a command.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
