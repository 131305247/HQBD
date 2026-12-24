The existing `cr_cp0_lpmd.v` and `gated_clk_cell` blocks are in `/code/E902_RTL_FACTORY/gen_rtl/cp0/rtl` directory. The `cr_cp0_lpmd.v` along with `gated_clk_cell` manages a four-state low-power handshake and gated clocks for entry/exit of CPU low-power mode. We now need to embed a separate, small FSM (“Shutdown Sequencer”) that automatically drives all sub-blocks into reset when low-power mode starts, and de-asserts that reset once low-power exits, without touching the original handshake behavior.

**Goals**

**1. Add a 3-state Shutdown FSM**

 - **SHTDWN_IDLE**: normal operation
      - The CPU is not in low-power mode (i.e. the existing LPMD handshake has completed or never started).
      - The sequencer is not asserting any reset requests (shut_seq_reset_req = 0).
      - The “done” flag is also clear (shut_seq_done = 0).
      - Downstream blocks remain in their usual, un-reset state and continue processing normally.
   In short, SHTDWN_IDLE is simply the default “run” state—no shutdown activity is underway.

 - **SHTDWN_ASSERT_RESET**: request all downstream units to reset
    - Entered immediately when the CPU transitions into low-power mode.
    - The sequencer drives its reset-request output high, signaling all downstream units to enter their reset state.
    - It remains in this state until each downstream unit raises its reset-acknowledge input.

 - **SHTDWN_DONE**: Acknowledge that downstream resets are complete
    - Reached as soon as the external reset-acknowledge is observed.
    - The reset-request output stays asserted, and the sequencer raises its “done” flag to indicate that all sub-blocks are now safely in reset.
    - When the CPU exits low-power mode, the FSM will transition from `SHTDWN_DONE` back to `SHTDWN_IDLE`, de-asserting both reset-request and done.

 - Transitions are triggered by the CPU’s low-power condition(`in_lpmd`) and by an external `shut_seq_reset_ack` input.

 - Two outputs: `shut_seq_reset_req` (active during `SHTDWN_ASSERT_RESET` and `SHTDWN_DONE`) and `shut_seq_done` (active only in `SHTDWN_DONE`).

**2. Keep the Original Low-Power FSM Unchanged**

 - No modifications to its states, control signals, or gating logic.

 - All existing mode-bit outputs, stall signals, and handshake timings must remain identical.

**3. Preserve Clock-Gating Structure**

 - The new sequencer must use its own clock(`shut_seq_clk`) and reset(`shut_seq_rst_b`) inputs.

 - Do not alter the existing gated-clock instantiation or its enable logic.

**4. Maintain Reset Semantics**

 - Upon the sequencer’s asynchronous reset, it must return to `SHTDWN_IDLE` and de-assert both its outputs.

 - Normal CPU reset and low-power entry/exit must not disturb the sequencer’s reset.

**5. Deliverables**

 - A single updated `cr_cp0_lpmd.v` RTL file that layers in the new FSM alongside the original logic.

 - A testbench `tb_cr_cp0_lpmd.v` in `code/smart_run/logical/verif` directory.

The Testbench should exercise 8 different test cases that checks the various features of the modified RTL and must achieve a DUT code coverage of at least 90%.

The details of the test cases that must be present in the Testbench are as follows :
**1. TC_RESET**
 - Perform a full reset of both the LPMD logic and the shutdown sequencer, then display the idle-mode outputs and sequencer signals.

**2. TC_LPMD_HS**
 - Drive an LP instruction through the request–acknowledge cycle and back, displaying handshake progress at each phase.

**3. TC_FLUSH**
 - Issue an LP instruction and immediately flush it, displaying the cancellation of the pending request.

**4. TC_SHUT_SEQ**
 - Sequence entry into low-power via interrupt, display request/done over three stages (pre-ACK, post-ACK, exit), then exit low-power and display final sequencer state.

**5. TC_LPMD_CPLT**
 - Complete a normal LP handshake, force mode-bit exit, and display the resulting in-LPMD indicators.

**6. TC_DBG_ENTRY**
 - Assert debug mode, display the activation of gated-clock paths, then return to normal.

**7. TC_FLUSH_WFACK**
 - Issue LP and flush during the initial wait-for-ACK state, displaying the return to idle.

**8. TC_DATA_STALL**
 - Assert a data-stall request in idle and display the stall output.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
