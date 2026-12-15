Modify the existing `edma` module based on the following requirements. 

The specification of the earlier version of the `edma` RTL module is present in `/code/docs/edma.md`. Add the submodule RTL files inside the `/code/src` directory and instantiate the submodules into the `edma` module.
The sub-module `edma_sec_checker` and the necessary secure configuration extensions for `edma_regs` and `edma_ctrl` modules are to be implemented as specified below.

#Sub-module

## RTL Module Implementation: `edma_sec_checker`

### 1. Overview
- The `edma_sec_checker` is a lightweight RTL monitor that detects security violations by checking DMA source and destination addresses against a secure region defined via base and mask registers.

### 2. Interface Specification

#### Inputs
- `clk`: System clock signal. All sequential logic inside the security checker is synchronized to the positive edge of this clock.
- `nreset`: Active-low asynchronous reset. When deasserted (nreset = 0), the internal violation flag is cleared.
- `[AW-1:0] srcaddr`: Source address used in the current DMA transfer. This address is monitored to detect violations of secure memory access rules.
- `[AW-1:0] dstaddr`: Destination address used in the current DMA transfer. Like `srcaddr`, it is checked against secure region boundaries.
- `[AW-1:0] secure_base`: Base address that defines the start of the secure memory region. Any DMA address must match this base when masked.
- `[AW-1:0] secure_mask`: Bitmask used to define the granularity of the secure region. Bits set to 1 in this mask must match between an address and the `secure_base`.

#### Outputs
- `violation`: Single-bit output signal. Asserted high (1) whenever either `srcaddr` or `dstaddr` falls outside the secured memory region. This flag is used by the DMA controller to enter an error state and stop unsafe transfers.

### 3. Functional Description
- On each clock cycle, the module compares `srcaddr` and `dstaddr` against secure_base using the bitmask secure_mask. A violation is raised if either address falls outside the defined region.

## Extension to `edma_regs` Module
### 1. New Register Ports Added
#### Outputs
- `[AW-1:0] secure_base_reg ` — holds the base address of the secure region.
- `[AW-1:0] secure_mask_reg` — holds the mask that defines the size/granularity of the secure region.

### 2. Decode Logic Extended
#### Write‐enable signals

- `secbase_write` is asserted when an EMESH write targets the new `EDMA_SECBASE`(value = 8) address.
- `secmask_write` is asserted when an EMESH write targets `EDMA_SECMASK`(value = 9).
- These signals are generated alongside the existing config_write, stride_write, etc., based on `dstaddr_in == EDMA_SECBASE` or `EDMA_SECMASK`.

### 3. Register Update Logic Added
#### Synchronous reset behavior
- On !nreset, both secure_base_reg and secure_mask_reg are cleared to all-zeros.

#### Write behavior
- When `secbase_write` is high, `secure_base_reg` is loaded with the incoming data_in.
- When `secmask_write` is high, `secure_mask_reg` is loaded similarly.

## Extension to `edma_ctrl` Module
### 1. Input Port Added
- `sec_violation`: Single-bit signal asserted by the `edma_sec_checker` when a secure access violation is detected.

### 2. Modified FSM Behavior
- The DMA state machine now transitions to the `DMA_ERROR` state if `sec_violation` is high, regardless of current state.
- While in `DMA_ERROR`, the controller halts further DMA activity and awaits a reset or config change to recover.

### 3. State Machine Logic Update
- When the `reset` signal is active, the controller always goes back to the `DMA_IDLE` state.
- On every clock cycle, the controller checks `sec_violation`.
- If `sec_violation` is true, the controller immediately switches to the `DMA_ERROR` state.
- If there is no reset and no security violation, it continues its normal state transitions.

## Top-Level edma Integration
- Instantiate `edma_sec_checker` in the top-level edma module.
- Wire srcaddr, dstaddr, secure_base, and secure_mask to it.
- Connect `violation` output to `sec_violation` input of edma_ctrl.
- Route `sec_violation` to the `irq` output of edma for system-level exception signaling.

## Location:

- Add `edma_sec_checker.sv` in `/code/src/`.
- Extend `edma_ctrl.sv` and `edma_regs.sv` accordingly.
- Modify top-level `edma.sv` to instantiate and connect all logic.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
