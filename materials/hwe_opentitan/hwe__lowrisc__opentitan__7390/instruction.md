## Description
The Flash Controller (`flash_ctrl`) does not include all sensitive flash information pages in its Return Material Authorization (RMA) entry handling. When the life cycle controller requests RMA entry, `flash_ctrl` uses a hardware-managed sanitization path before the transition completes. The current implementation already handles `owner_seed_info`, but `creator_seed_info` and the isolated information page are not handled the same way.

## Expected Behavior
During RMA entry, `creator_seed_info` and the isolated information page must be treated like `owner_seed_info`: the RMA-phase hardware configuration must allow the controller to read, program, and erase those pages, and the RMA wipe sequence must include them so they are erased before RMA entry completes.

## Actual Behavior
During RMA entry, `owner_seed_info` is covered by the hardware RMA configuration and wipe sequence, but `creator_seed_info` and the isolated information page are omitted. As a result, sensitive data can remain in those pages after the device enters RMA.

## Affected Function
This affects the Flash Controller (`flash_ctrl`) RMA configuration for flash information pages, specifically the RMA access attributes and wipe coverage for `creator_seed_info` and the isolated information page.

## Trigger Condition
The bug is triggered when the life cycle controller requests RMA entry on a device that stores sensitive data in `creator_seed_info` or the isolated information page. In that case, the controller enters its normal RMA sanitization flow, but those pages are not included in the hardware-managed erase path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
