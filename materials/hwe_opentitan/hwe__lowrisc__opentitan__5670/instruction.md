## Description
The Reset Manager (`rstmgr`) has a Design-for-Test (DFT) scan-reset controllability bug. The linked DFT reports identify uncontrollable reset roots in both `rstmgr_ctrl` (`rst_pd_nq[0]` and `rst_aon_nq`) and the power-on-reset block `rstmgr_por` (`rst_nq` and `rst_root_n`). For the observable failure used in this benchmark, the relevant consequence is in `rstmgr_por`: in scan mode, the active-low reset output `rst_no` is not fully overridden by the dedicated active-low scan reset input `scan_rst_ni`, so scan-resettable logic behind that output can remain uncontrollable.

## Expected Behavior
When `scanmode_i` is asserted, the active-low scan reset input `scan_rst_ni` must directly determine the active-low `rstmgr_por` output `rst_no`. If `scan_rst_ni` changes from `0` to `1` while scan mode is active, `rst_no` must also change from `0` to `1` immediately, even if the normal power-on-reset release sequence has not finished yet.

## Actual Behavior
If scan mode is enabled before the normal `rstmgr_por` power-on-reset release sequence completes, changing `scan_rst_ni` from `0` to `1` does not immediately change `rst_no` from `0` to `1`. `rst_no` can remain low because the normal `rstmgr_por` reset path is still gating the release. The linked DFT reports also describe related scan-reset controllability problems on `rstmgr_ctrl` reset roots such as `rst_pd_nq[0]` and `rst_aon_nq`.

## Affected Function
Reset Manager DFT scan-reset control, with the benchmarked failure in the `rstmgr_por` power-on-reset output path.

## Trigger Condition
Release `rst_ni`, assert `scanmode_i` before the normal `rstmgr_por` power-on-reset release sequence finishes, and then change `scan_rst_ni` from `0` to `1`. Under those conditions, `rst_no` should rise immediately but does not.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
