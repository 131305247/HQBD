## Description
The bug affects the TL-UL (TileLink Uncached Lightweight) crossbar's `socket_1n` 1:N fanout path. A host-to-device request that is routed to one downstream device can still expose request payload information on the other, unselected device ports, which defeats the intended address-based blanking in the crossbar.

## Expected Behavior
When `socket_1n` routes a request to one downstream device, the selected port must see the original request unchanged. Every unselected port must keep `a_valid` low, replace the request data (`a_data`) with the all-ones blanking value, and must not reuse the original command/data integrity carried in the request user metadata (`a_user`). Unrelated `a_user` metadata may remain unchanged, but the integrity fields on an unselected port must be invalid so downstream logic cannot accept the blanked transfer as a legitimate command. Using an all-ones blanking value is important because zeroing the payload could create a usable multi-bit boolean (MUBI) disable value in security-sensitive registers.

## Actual Behavior
Unselected downstream ports suppress `a_valid`, but they still carry the original host request payload. In particular, an unselected device can observe the live `a_data` and the original, valid-looking integrity metadata in `a_user` from a request that is actually addressed to a different device.

## Trigger Condition
The problem appears on a host-to-device write routed through the TL-UL crossbar when one downstream device is selected and at least one other device port is unselected. In that case, the selected device should receive the original request, while the other ports should observe only the blanked payload.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
