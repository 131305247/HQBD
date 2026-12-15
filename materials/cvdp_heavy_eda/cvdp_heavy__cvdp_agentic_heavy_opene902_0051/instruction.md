I have a set of modules associated with the CP0 low-power mode controller located in `/code/E902_RTL_FACTORY/gen_rtl/cp0/rtl`. The modules of interest for developing the TB stimulus in the above directory are as follows:
 - **cr_cp0_lpmd.v**
 - **gated_clk_cell.v**

`cr_cp0_lpmd.v` is the top-level low-power mode management module: it listens for low-power mode requests (from CP0 and SYSIO), hands them off to the IFU, waits for an acknowledgment, controls stall and flush sequences, monitors wakeup interrupts, and instantiates one or more `gated_clk_cell` instances to gate off the CPU clock during low-power states. It also embeds a Shutdown-Sequencer FSM that, upon assertion of a shutdown request, drives a dedicated `shut_seq_reset_req` output, waits for the corresponding `shut_seq_reset_ack` handshake, then raises `shut_seq_done` once the downstream reset is complete, ensuring an orderly power-down sequence before returning to idle.

`gated_clk_cell.v `is a module that takes the always-on clock, a local enable and scan enable, and produces a gated clock output.

Kindly analyze the Verilog sources of these two modules, understand their interrelated handshake and clock-gating functionality, and develop a Verilog testbench that comprehensively exercises the top module `cr_cp0_lpmd.v` so that the code-coverage of the DUT instantiated in the testbench achieves at least 90%.

**Requirements**:
- Implement exactly 8 directed stimulus tasks. A short abstract description of each of the tasks is given as follows :

   **1. tc_reset**	
          - Assert asynchronous reset (`cpurst_b=0`) with LP status bits = `2’b11`.
          - Observe `cpurst_b`, `cp0_yy_clk_en`, `lpmd_sm_clk_en`, `shut_seq_reset_req` and `shut_seq_done` remain in their idle states.
         
    **2. tc_lpmd_handshake**	
          - Phase 1: Issue `inst_lpmd`=1→0 , `cp0_ifu_lpmd_req`, `cp0_cache_lpmd_req` go high and `lpmd_iui_stall` asserts.
          - Phase 2: Drive `ifu_cp0_lpmd_ack=1` & `cache_cp0_lpmd_ack=1` → stall waits for ACKs to drop.
          - Phase 3: De-assert ACKs → `lpmd_iui_stall` remains until FSM exit.
        
    **3. tc_debug_flush**	
       - Issue `inst_lpmd=1` then mid-handshake assert `iu_yy_xx_flush=1→0`.
       -  Observe `inst_lpmd`, `iu_yy_xx_flush` and `cp0_ifu_lpmd_req` show the abort of the LP request.
       
    **4. tc_shutdown_sequence**
       - Assert `iu_cp0_lp_wk_int=1` with LP bits = `2’b00` , `shut_seq_reset_req` goes high, `shut_seq_done` stays low.
       - Hold ACKs low → `shut_seq_reset_req` remains high.
       - Drive `shut_seq_reset_ack=1` , `shut_seq_reset_req` de-asserts, `shut_seq_done` asserts.
       - Restore LP bits = `2’b11`, toggle `shut_seq_clk` → both signals return to idle.
       
    **5. tc_lpmd_complete**
        - Run full handshake: `inst_lpmd=1→0`, `ifu_cp0_lpmd_ack` & `cache_cp0_lpmd_ack` = 1→0.
        - Drive LP bits = `2’b11` → observe `inst_lpmd`, `cp0_ifu_in_lpmd`, `cp0_had_lpmd_b`, `cp0_sysio_lpmd_b` assert one cycle then de-assert.
        
    **6. tc_debug_entry**
        - Assert `had_yy_xx_dbg=1` & `iu_yy_xx_dbgon=1`.
        - Observe `lpmd_sm_clk_en` and `cp0_yy_clk_en` remain high for debug operation.
        
    **7. tc_flush_during_wfack**
        -  Issue `inst_lpmd=1`; once `cp0_ifu_lpmd_req` asserts, `pulse iu_yy_xx_flush=1→0`.
        -  Observe `inst_lpmd`, `iu_yy_xx_flush` and `cp0_ifu_lpmd_req` show immediate cancellation.
        
    **8. tc_data_stall**
         - Assert `iui_lpmd_inst_lpmd_for_data=1→0`.
         - Observe `iui_lpmd_inst_lpmd_for_data` and `lpmd_iui_stall` reflect the data-driven stall and its release.

 - Do not implement any pass/fail checking or scoreboarding; the TB is solely for directed stimulus generation and waveform inspection.

- Ensure the TB file resides in `/code/smart_run/logical/verif` and is named exactly `tb_cr_cp0_lpmd.v`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
