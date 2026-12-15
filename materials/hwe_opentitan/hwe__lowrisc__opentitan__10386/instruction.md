## Description
`prim_count` is an OpenTitan hardened counter primitive. In `CrossCnt` mode, it keeps an up counter and a complementary down counter whose sum must equal the active maximum count value. Some users, including the OTP (One-Time Programmable) controller partition-buffer address counter, do not load a custom maximum with `set_i` and instead rely on the built-in default maximum of `2**Width - 1`.

## Affected Function
The bug affects `prim_count` in `CrossCnt` mode when an instance relies on the implicit default maximum instead of loading a custom one with `set_i`.

## Expected Behavior
If no custom maximum has been loaded, `prim_count` must use `2**Width - 1` as the active maximum. After reset, and after any later `clr_i`, the cross-counter state must return to the default consistent state: the up counter at `0` and the down counter at `2**Width - 1`. When the instance is configured so `cnt_o` exposes the down-counter value (`OutSelDnCnt == 1`), `cnt_o` must therefore read `2**Width - 1` immediately after reset or clear, and `err_o` must remain low in that valid default state.

## Actual Behavior
In the current implementation, reset and `clr_i` do not restore a valid default-maximum state for `CrossCnt` instances that rely on the implicit maximum. As a result, when the down counter is selected as the observable output, `cnt_o` becomes `0` after reset or clear instead of `2**Width - 1`, even though the instance is supposed to restart from the default maximum state.

## Trigger Conditions
This bug appears when `prim_count` runs in `CrossCnt` mode and the design relies on the implicit default maximum rather than loading a new one through `set_i`, either because `set_i` is tied low from power-up or because `clr_i` was asserted after a previous run and no new maximum was loaded afterward.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
