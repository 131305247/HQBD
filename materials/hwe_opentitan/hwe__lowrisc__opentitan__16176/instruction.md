## Description
The HMAC (Hash-based Message Authentication Code) hardware IP block in OpenTitan exposes a single alert output. At the top-level system integration, that alert is treated as a fatal alert source, but the HMAC alert sender does not classify its only alert as fatal. As a result, the HMAC alert behaves like a recoverable alert even though the rest of the system expects fatal-alert behavior.

## Expected Behavior
HMAC's single alert output must use fatal-alert semantics. After an HMAC alert has been observed, acknowledging the corresponding alert cause while the HMAC clock is gated off must not permanently retire the condition. When the HMAC clock is enabled again, the OpenTitan alert handler should observe the HMAC alert cause asserted again.

## Actual Behavior
The initial HMAC alert can be observed, but if the HMAC clock is disabled before the alert cause is acknowledged, the cause clears on acknowledge and remains cleared after the clock is restored. This is recoverable-alert behavior, not fatal-alert behavior.

## Affected Module
The bug is in the HMAC IP's single alert output path, specifically the severity classification passed to the alert sender that reports HMAC faults to the OpenTitan alert handler.

## Trigger Conditions
The issue appears when an HMAC alert is triggered, the HMAC peripheral clock is turned off during alert handling, the alert cause is acknowledged while that clock is off, and the clock is later turned back on.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
