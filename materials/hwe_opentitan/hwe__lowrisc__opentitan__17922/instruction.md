## Description
The OpenTitan Life Cycle Controller (`lc_ctrl`) exposes a life cycle transition interface through memory-mapped control and status registers (CSRs) on the system bus and through the Joint Test Action Group (JTAG) interface. Because that interface can request irreversible life cycle transitions such as the terminal `SCRAP` state, leaving the software-visible CSR path always re-openable creates a remote denial-of-service (DoS) risk if an attacker gains privileged software access to the system bus.

## Expected Behavior
There must be a way to disable software-initiated access to the `lc_ctrl` transition interface. After privileged software has locked out further software claims, later system-bus writes must no longer be able to claim the `CLAIM_TRANSITION_IF` hardware mutex. In particular, after software has claimed and then released the transition interface, a later write to `CLAIM_TRANSITION_IF` must be ignored, the register must read back as 0, and `TRANSITION_REGWEN` must remain 0 so the transition interface does not become writable from the software-visible CSR path again.

## Actual Behavior
In the current implementation, the software-visible claim path is always available. Privileged software with system-bus write access can write `CLAIM_TRANSITION_IF`, make the claim stick, and cause `TRANSITION_REGWEN` to become 1. Even after the mutex has been released, nothing prevents software from claiming it again, so the transition interface can be reopened from the system bus and the remote DoS path remains available.

## Affected Function
This affects the `lc_ctrl` software-accessible life cycle transition interface, specifically the system-bus claim mutex (`CLAIM_TRANSITION_IF`) and the hardware write-enable (`TRANSITION_REGWEN`) that gates the transition interface CSRs.

## Trigger Condition
The issue is triggered when privileged software can write to the `lc_ctrl` CSRs over the system bus and attempts to claim or re-claim the transition interface. The important boundary condition is a second software claim after the interface has already been claimed once and then released: once software-initiated transitions have been locked out, that later claim must not succeed and must not make `TRANSITION_REGWEN` go high again.

## Implementation Constraint
The software-visible claim path for life-cycle transitions should add a dedicated write-enable control whose identifier includes the exact token `claim_transition_if_regwen`. This control must be separate from `TRANSITION_REGWEN` and must prevent later software writes from re-claiming `CLAIM_TRANSITION_IF` once software lockout is active.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
