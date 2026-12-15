## Description
The OpenTitan flash controller (`flash_ctrl`) `STATUS` Control and Status Register (CSR) indicates whether flash initialization is busy, but it does not indicate whether flash initialization has completed. This makes it possible for software to confuse a controller that has finished initializing and is now idle with a controller that has not initialized at all.

## Expected Behavior
Once flash initialization completes, the `STATUS` CSR must let firmware distinguish two states: "initialization still in progress" and "initialization completed." In particular, when initialization has finished and the controller is idle, the status must show both that initialization is no longer busy and that initialization has completed.

## Actual Behavior
The current `STATUS` CSR only reports whether initialization is busy. After the busy indication clears, software cannot tell whether initialization completed successfully or whether the controller is simply not initialized, because both cases appear as not busy.

## Affected Function
The affected functionality is the flash controller (`flash_ctrl`) software-visible initialization status reporting through the `STATUS` CSR.

## Trigger Condition
This bug is exposed when firmware polls the flash controller `STATUS` CSR as the controller transitions from initialization-in-progress to the idle post-initialization state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
