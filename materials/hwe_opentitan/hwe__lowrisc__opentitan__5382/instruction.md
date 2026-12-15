## Description
In the `lc_ctrl` IP, which is OpenTitan's life cycle controller, the `ESCALATE_EN` output (`lc_escalate_en_o`) is not handled correctly for SCRAP-class life cycle conditions. OpenTitan can represent a scrapped device either as the permanent `SCRAP` life cycle state stored in One-Time Programmable (OTP) memory, or as a temporary virtual SCRAP condition entered at runtime without reprogramming OTP.

## Expected Behavior
Whenever `lc_ctrl` decodes a SCRAP-class condition, `lc_escalate_en_o` must be asserted. In particular, if the OTP life cycle state is already `SCRAP` when the controller initializes, then `lc_escalate_en_o` must be asserted once initialization completes. The same output must also be asserted when the controller enters the temporary virtual SCRAP condition.

## Actual Behavior
`lc_ctrl` can leave `lc_escalate_en_o` deasserted even though the decoded life cycle condition is SCRAP. As a result, downstream logic can observe a scrapped device without seeing the escalation indication that should accompany that state.

## Affected Function
The bug is in the `lc_ctrl` life cycle signal decode logic that generates external function-enable outputs, specifically the rule that drives `ESCALATE_EN` for SCRAP-class states.

## Trigger Conditions
The problem appears when `lc_ctrl` decodes a SCRAP-class condition, especially when the device starts up with OTP already programmed to `SCRAP`, and also when a runtime path moves the controller into the temporary virtual SCRAP condition.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
