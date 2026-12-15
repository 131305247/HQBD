## Description
OpenTitan's RISC-V Debug Module (`rv_dm`) does not fully enforce life cycle based debug disablement on its System Bus Access (SBA) path. SBA lets a debugger issue memory-mapped accesses over the TL-UL (TileLink Uncached Lightweight) bus through the Debug Module Interface (DMI). The design relies in part on external JTAG Test Access Port (TAP) selection controls to keep debug traffic out of `rv_dm`, but the module should still remain non-operational if those controls are bypassed and DMI requests reach the block while hardware debug is disabled.

## Expected Behavior
When the life cycle hardware debug enable is Off, `rv_dm` must not start any SBA transaction on its TL-UL host interface. If JTAG traffic carrying DMI commands still reaches `rv_dm` and a debugger attempts an SBA read or write, the module must not drive an outbound SBA request toward the system bus.

## Actual Behavior
The life cycle gating around the SBA path is too weak. Under debug-disabled life cycle conditions, JTAG/DMI activity can still trigger an SBA access and cause `rv_dm` to emit a TL-UL host-side SBA request. This means that defeating a single external gating point can partially restore debug functionality even though hardware debug is supposed to be disabled.

## Affected Function
The affected functionality is the `rv_dm` System Bus Access path, specifically the life cycle enforcement on the TL-UL host request side used for SBA operations.

## Trigger Condition
This occurs when the life cycle controller has hardware debug disabled, but JTAG/TAP routing or another external gate is bypassed so that DMI commands still reach `rv_dm`, and an SBA read or write is attempted.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
