## Description
The OpenTitan ROM controller IP (`rom_ctrl`) uses `rom_ctrl_mux` to hand over ROM access from the internal ROM checker to the system bus. While `sel_i` is 1, the checker owns the ROM port. When the initial ROM check finishes, `sel_i` transitions to 0 and the bus is allowed to start issuing ROM reads.

## Affected Function
The affected logic is the `rom_ctrl_mux` handover from checker-owned ROM access to bus-owned ROM access, specifically the timing relationship between `bus_gnt_o` and `bus_rvalid_o` for the first bus transaction after the initial check completes.

## Trigger Condition
The failure occurs when checker traffic has been active, `sel_i` changes from 1 to 0, and the bus issues its first ROM request in that same cycle. This can happen immediately after reset release or wake-up, when the initial ROM check has just completed and the bus starts reading ROM right away.

## Expected Behavior
If the first bus ROM request is asserted in the same cycle that `sel_i` drops from 1 to 0, that request must be granted in that cycle. The corresponding `bus_rvalid_o` must only assert on a later cycle as the response to that granted bus request. The checker-to-bus handover must not make the transfer appear to complete in zero time.

## Actual Behavior
At the checker-to-bus handover, `rom_ctrl_mux` can assert `bus_rvalid_o` for the first bus access even though the bus request was not granted in the previous cycle. In practice, the first post-check bus transaction can appear to receive `bus_gnt_o` and `bus_rvalid_o` together, which makes the response look zero-latency and violates the bus-facing request/response contract.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
