## Description
OpenTitan's OTP (One-Time Programmable) Controller exposes a Direct Access Interface (DAI) `ZEROIZE` command that lets firmware erase words in zeroizable partitions. When the target word belongs to a secret partition, firmware cannot inspect the returned raw word directly because secret-partition contents are scrambled, so the controller is supposed to return the number of set bits observed in the zeroized word through the DAI read-data path. Firmware uses that count to decide whether the word was zeroized successfully enough or whether the operation must be retried.

## Affected Function
The affected functionality is the OTP controller's DAI `ZEROIZE` path for zeroizable secret partitions, specifically the logic that publishes the post-zeroization set-bit count back to software.

## Expected Behavior
If a `ZEROIZE` command on a zeroizable secret-partition word completes with no OTP macro error, the controller must always return the observed set-bit count for that word to software through the DAI read-data path. This must remain true even when the count is below the macro-specific threshold used to decide whether a partition should be considered sufficiently zeroized. That threshold is only for judging the zeroization result, not for deciding whether software can see the count.

## Actual Behavior
The DAI can suppress the returned set-bit count for a secret-partition `ZEROIZE` operation even when the OTP macro reports success. When the observed count is below the zeroization-valid threshold, software does not receive the count value that it needs to evaluate a partial zeroization result and decide whether to retry or escalate.

## Trigger Condition
The bug is triggered when firmware issues `ZEROIZE` through the OTP controller DAI to a zeroizable secret partition, the OTP macro completes the command with `NoError`, and the returned zeroization word contains fewer set bits than the zeroization-valid threshold, for example one count below that bound.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
