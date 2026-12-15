## Description
The OpenTitan AON (always-on) timer IP contains a wakeup timer that is expected to keep running from the always-on clock while the rest of the chip is in low-power mode. In the observed failure, after the wakeup timer is programmed and low-power mode is entered, the wakeup timer stops advancing even though the life cycle controller escalation signal is inactive. Because the count stalls, the programmed wakeup threshold is never reached and the wakeup expiration interrupt does not fire.

## Expected Behavior
If the wakeup timer is enabled and the life cycle controller escalation signal is inactive, entering low-power mode must not pause the wakeup timer. After software programs the threshold and enables the timer, the prescaler and wakeup counter must continue incrementing on the always-on clock during sleep, and the wakeup expiration interrupt must assert when the counter reaches the programmed threshold.

## Actual Behavior
In low-power mode with the life cycle controller escalation signal inactive, the wakeup timer's counting path is blocked and the wakeup counter stops increasing. As a result, the wakeup timer does not expire and its interrupt is not generated.

## Affected Function
AON (always-on) timer IP, specifically the wakeup timer counting and expiry logic in the always-on clock domain.

## Trigger Condition
Program a wakeup threshold, enable the wakeup timer, and then enter low-power mode while the life cycle controller escalation signal remains inactive. Under this condition, the wakeup timer should continue running, but it stalls instead.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
