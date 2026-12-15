## Description
The Entropy Source IP has two repetition-count health checks, `repcnt` and `repcnts`, that monitor repeated incoming entropy samples and record a high-watermark value in software-visible control/status registers (CSRs). Two problems exist in this watermarking path. First, the value used for the watermark tracks post-threshold failing counts instead of the actual repetition length. Second, the watermark only updates at the end of a health-test window, even when the repeated run has already grown further inside the current window.

## Expected Behavior
For both `repcnt` and `repcnts`, the high-watermark value for the active mode must represent the largest repetition length observed so far. If a run of identical samples continues to grow after the configured repetition threshold is crossed, the recorded watermark should increase immediately to that larger repetition length; it must not wait for the health-test window boundary, and it must not report only the number of threshold violations.

## Actual Behavior
When repeated samples continue within an open health-test window, the recorded watermark can stay stale or too small because it is driven by failing-count activity and is only committed at window completion. As a result, software may read a repetition-count watermark that is lower than the true longest run already seen.

## Affected Function
The affected logic is the Entropy Source IP's `repcnt` and `repcnts` repetition-count watermarking path, including the software-visible high-watermark fields for these health checks.

## Trigger Condition
A clear reproducing case is bypass mode: if identical entropy samples continue past the configured repetition threshold before the current health-test window ends, the bypass watermark for `repcnt` and `repcnts` should already reflect the full current run length, but it does not.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
