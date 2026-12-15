## Description
In the buffered `prim_fifo_sync` synchronous FIFO primitive (`Depth > 0`, not the pass-through configuration), the external write-side handshake is inconsistent while the active-low reset input `rst_ni` is asserted. When the FIFO is empty and held in reset, `wready_o` can remain high, so upstream logic can interpret the FIFO as ready to accept a write even though the FIFO is still under reset. Because `prim_fifo_sync` is a reusable OpenTitan primitive, any IP block that samples this interface during reset can observe the incorrect handshake behavior.

## Expected Behavior
For an empty buffered `prim_fifo_sync` while `rst_ni == 0`, the FIFO should present an inactive empty interface: `wready_o` must be `0`, `rvalid_o` must be `0`, and the reported occupancy `depth_o` must remain `0`. After reset is released, the same empty FIFO should return to normal empty-FIFO behavior by becoming write-ready again while still reporting no readable entry and zero occupancy.

## Actual Behavior
During reset, the FIFO can assert `wready_o` even though it is empty and being reset. This makes the reset-time interface inconsistent with an inactive empty FIFO and can cause surrounding logic to treat the FIFO as ready for a write during the reset window. The observable failure is the incorrect `wready_o` value during reset.

## Affected Module
The bug affects the buffered implementation of the `prim_fifo_sync` FIFO primitive, specifically its externally visible write-side ready signal and reset-time empty-interface behavior.

## Trigger Condition
The problem occurs when a buffered `prim_fifo_sync` instance is empty and `rst_ni` is asserted while surrounding logic observes the FIFO interface. The key failing case is sampling `wready_o` during reset and seeing it high instead of low.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
