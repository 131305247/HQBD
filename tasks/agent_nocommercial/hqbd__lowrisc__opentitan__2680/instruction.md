## Description
The Reset Manager (`rstmgr`) drives the active-low reset bundle `resets_o` for the chip's reset domains. In scan/test mode, this bundle is supposed to be controlled by the dedicated active-low scan reset input instead of the normal reset-generation path.

## Expected Behavior
After the normal reset sequence has completed, asserting `scanmode_i` should hand control of every bit in `resets_o` to `scan_rst_ni`. Driving `scan_rst_ni` low should force all reset outputs low, and driving `scan_rst_ni` high should release all reset outputs high again.

## Actual Behavior
Once `rstmgr` has left its normal reset flow, asserting `scanmode_i` does not transfer control of `resets_o` to the scan reset input. The bundle continues to reflect the normal reset path, so toggling `scan_rst_ni` does not force all reset outputs low and then release them high.

## Trigger Condition
The bug appears when the design first completes its normal reset sequence and then enters scan/test mode while `scan_rst_ni` is toggled.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
