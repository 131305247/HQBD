## Description
The Alert Handler's escalation output is not fully connected into the Power Manager (pwrmgr) reset path. In OpenTitan, an escalation event should create a dedicated escalation-driven reset request inside pwrmgr instead of being treated like an ordinary peripheral reset request.

## Expected Behavior
When the Alert Handler asserts an escalation reset, pwrmgr must detect that escalation, propagate the resulting reset request through the clock-domain crossing into the slow reset logic, and expose that event through its escalation-reset status indication. This reset path must remain effective even if ordinary peripheral reset requests are disabled by the software-controlled reset-enable mask.

## Actual Behavior
The current design can detect incoming escalation activity, but the corresponding escalation-driven reset request is not carried through the internal pwrmgr reset path correctly. As a result, the slow-domain masked reset-request path does not reflect the escalation reset, and the escalation-reset status indication does not assert.

## Affected Function
Power Manager (pwrmgr) handling of Alert Handler escalation resets, specifically the dedicated escalation-reset input path, the propagation of that request into the slow reset domain, and the status reporting for an observed escalation reset.

## Trigger Condition
The bug is triggered when the Alert Handler asserts an escalation reset into pwrmgr.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
