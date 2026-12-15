## Description
In OpenTitan's life cycle controller (`lc_ctrl`), the controller finite state machine (FSM) keeps the current life cycle state and the life cycle transition count in the internal sparse-encoded registers `u_state_regs` and `u_cnt_regs`. These values are derived from the chip's One-Time Programmable (OTP) life cycle data.

## Expected Behavior
`u_state_regs` and `u_cnt_regs` should be protected in the same way as the main `lc_ctrl` FSM state register. If either register is corrupted to an invalid sparse encoding after reset, OpenTitan's predefined security-countermeasure fault-injection checks for sparse FSM state should be able to target that register, and `lc_ctrl` should treat the corruption as a life cycle state error: it must raise `fatal_state_error` instead of continuing to report a normal life cycle state.

## Actual Behavior
`u_state_regs` and `u_cnt_regs` are not handled as protected sparse FSM state elements in the same way as the main FSM state register. Because of that, the predefined security-countermeasure checks do not cover these two registers correctly, and fault injection or other corruption in either register can miss the expected fatal life cycle state error response.

## Trigger Condition
The bug is triggered when a runtime fault, tamper event, or security-countermeasure fault injection corrupts `u_state_regs` or `u_cnt_regs` after reset so that the stored life cycle state or life cycle count is no longer a valid sparse encoding.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
