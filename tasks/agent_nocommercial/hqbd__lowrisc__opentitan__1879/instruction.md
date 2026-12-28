## Description
The TL-UL (TileLink Uncached Lightweight) host adapter submodule `tlul_adapter_host`, which converts a simple host-side request/grant/response-valid interface into TL-UL requests, mishandles byte-enable information. The incoming `be_i` signal is the host byte-enable mask, and the outgoing `a_mask` field is the TL-UL byte-lane mask.

## Expected Behavior
For a read transaction (`Get`), `be_i` should be ignored and the adapter should drive `a_mask` to all ones for the full access width, because TL-UL reads must mark every active byte lane as enabled. For a write transaction, the adapter should emit `PutFullData` only when every byte lane in the access is enabled. If any byte lane is disabled, it should emit `PutPartialData` and preserve the partial byte mask in `a_mask`.

## Actual Behavior
The adapter currently forwards `be_i` directly into `a_mask` for reads, so a host that leaves `be_i` at zero or otherwise does not drive meaningful byte enables during a read can emit a `Get` request with an invalid zero or partial mask. It also emits `PutFullData` for writes even when `be_i` enables only a subset of the byte lanes, so the TL-UL write opcode does not match the mask.

## Trigger Condition
The bug appears when the host-side interface performs a read without meaningful byte enables, or when it performs a write with a partial byte-enable mask instead of a full-width mask.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
