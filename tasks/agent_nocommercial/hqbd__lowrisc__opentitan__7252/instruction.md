## Description
The OpenTitan life cycle controller (`lc_ctrl`) enters an internal post-transition FSM state (`PostTransSt`) after a life cycle transition handshake completes successfully. In that state, software or debug logic may need to read the transition result through the life cycle Test Access Port (TAP). The bug is in the `lc_ctrl` output decode path that drives life cycle enable signals while the controller is in `PostTransSt`.

## Expected Behavior
While `lc_ctrl` is in `PostTransSt`, it must remain in a post-transition holding state rather than behaving like an escalation-related state. `lc_escalate_en_o` must stay deasserted, and normal life cycle permission outputs, including `lc_cpu_en_o`, must remain deasserted. A real escalation or scrap-handling state, such as `EscalateSt`, may still assert `lc_escalate_en_o`.

## Actual Behavior
When a transition completes without error and the FSM enters `PostTransSt`, `lc_ctrl` asserts `lc_escalate_en_o`. That assertion can trigger the Alert Handler and, depending on configuration, start an escalation sequence that resets the system. As a result, a successful transition can interfere with reading the transition status through the TAP.

## Affected Function
This affects the `lc_ctrl` IP's post-transition signal decode logic, specifically how `PostTransSt` drives `lc_escalate_en_o` and other life cycle permission outputs.

## Trigger Condition
The bug is triggered when a life cycle transition handshake finishes successfully and the `lc_ctrl` FSM moves into `PostTransSt`. In that condition, the design raises the escalation output even though the controller is only holding the successful transition result for readout.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
