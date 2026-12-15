## Description
The life cycle controller (`lc_ctrl`) IP reports internal faults through the `STATUS` register and fatal alerts. In the affected implementation, corruption of the controller's main finite-state machine (FSM) state is not reported correctly.

## Expected Behavior
After `lc_ctrl` has reached its normal ready state, if the controller FSM state is tampered with or otherwise corrupted so that it takes an invalid value, the `STATUS.STATE_ERROR` bit must be set and the `fatal_state_error` alert must be raised.

## Actual Behavior
When the controller FSM state itself is forced to an invalid value, `lc_ctrl` can detect the bad state without setting `STATUS.STATE_ERROR`, and the `fatal_state_error` alert may not be generated. This leaves software-visible status and alert handling inconsistent with the documented state-error behavior.

## Affected Module
The bug is in the `lc_ctrl` IP, specifically the main controller FSM state-error reporting path that turns an invalid controller FSM state into the `STATUS.STATE_ERROR` indication and the `fatal_state_error` alert.

## Trigger Condition
The failure occurs when `lc_ctrl` is already in ready operation and its internal controller FSM state is forced or corrupted to an unsupported value.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
