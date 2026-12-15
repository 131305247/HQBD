#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/lc_ctrl/doc/_index.md b/hw/ip/lc_ctrl/doc/_index.md
index f84d5116b02ab..0f775c4cc81c4 100644
--- a/hw/ip/lc_ctrl/doc/_index.md
+++ b/hw/ip/lc_ctrl/doc/_index.md
@@ -129,7 +129,7 @@ Upon assertion, the life cycle controller asserts the ESCALATE_EN life cycle sig
 
 The second escalation path is used to **TEMPORARILY** alter the life cycle state.
 I.e. when this escalation path is triggered, the life cycle state is transitioned into "ESCALATE", which behaves like a virtual "SCRAP" state (i.e. this state is not programmed into OTP).
-This causes [all decoded outputs]({{< relref "#life-cycle-decoded-outputs-and-controls" >}}) to be disabled until the next power cycle, with the exception of the escalation enable life cycle signal ESCALATE_EN which is used for the first escalation path.
+This causes [all decoded outputs]({{< relref "#life-cycle-decoded-outputs-and-controls" >}}) to be disabled until the next power cycle, with the exception of the ESCALATE_EN signal which will also be asserted in this case.
 
 Whether to escalate to the life cycle controller or not is a software decision, please see the [alert handler]({{< relref "hw/ip/alert_handler/doc/_index.md" >}}) for more details.
 
@@ -210,6 +210,7 @@ The KEY_MANAGER_EN signal is active only during DEV / PROD / PROD_END / RMA.
 #### ESCALATE_EN
 
 The ESCALATE_EN signal is available in all life cycle states and is asserted if for any reason the alert subsystem decides to move the life cycle state into the ESCALATION state.
+This signal is also unconditionally asserted in all INVALID and SCRAP states (including virtual SCRAP states).
 
 #### CHECK_BYP_EN
 
@@ -564,6 +565,7 @@ Note that this first escalation action does not affect the life cycle state.
 
 When the second channel `esc_scrap_state` is asserted, the life cycle controller moves the life cycle state into `EscalateSt`, which behaves like a "virtual" SCRAP life cycle state.
 This transition is not permanent, and will clear upon the next power cycle.
+Note that any scrap state (virtual or encoded in the life cycle state vector) will also cause the `lc_escalate_en` life cycle signal to be asserted.
 
 #### FSM Glitch Countermeasures
 
@@ -615,12 +617,11 @@ The latter exposes an address, data and operation field for accessing a CSR spac
 In order to interact with the LC controller through JTAG, the debugging agent should read out the `abits` field from 0x10 in order to determine the address width in the DMI, and verify that the `version` field is indeed set to 1 to confirm that the DTM implements v0.13 of the spec.
 Then, the debbuger can issue a CSR read or write operation via the 0x11 register as explained in more detail in [the RISC-V external specification, Chapter 6.1.5](https://github.com/riscv/riscv-debug-spec/blob/release/riscv-debug-release.pdf).
 
-### TAP Isolation
+### TAP and Isolation
 
 As currently defined, the life cycle controller TAP is a separate entity from the main SOC DFT TAP and the processor TAP.
 This physical separation aids in logical isolation, as the SOC DFT tap can be disabled by DFT_EN, while the processor TAP can be disabled by DEBUG_EN.
-
-**TODO: update this section and add blockdiagram once TAP selection/isolation is implemented in the pinmux**
+The TAP isolation and multiplexing is implemented in the pinmux IP as [described here]({{< relref "hw/ip/pinmux/doc" >}}).
 
 # Programmer's Guide
 
diff --git a/hw/ip/lc_ctrl/doc/lc_ctrl_function_signals_table.md b/hw/ip/lc_ctrl/doc/lc_ctrl_function_signals_table.md
index ec63aac2856de..d03020788a86a 100644
--- a/hw/ip/lc_ctrl/doc/lc_ctrl_function_signals_table.md
+++ b/hw/ip/lc_ctrl/doc/lc_ctrl_function_signals_table.md
@@ -45,18 +45,18 @@
   </tr>
   <tr>
     <td style="text-align:left">SCRAP</td>
-    <td colspan="3" style="background:#dadce0"></td><td>Y*</td><td>Y*</td>
+    <td colspan="3" style="background:#dadce0"></td><td>Y*</td><td>Y</td>
   </tr>
   <tr>
     <td style="text-align:left;color:red">INVALID</td>
-    <td colspan="3" style="background:#dadce0"></td><td>Y*</td><td>Y*</td>
+    <td colspan="3" style="background:#dadce0"></td><td>Y*</td><td>Y</td>
   </tr>
   <tr>
     <td style="text-align:left;color:red">POST_TRANSITION</td>
-    <td colspan="7" style="background:#dadce0"></td><td>Y*</td><td>Y*</td>
+    <td colspan="7" style="background:#dadce0"></td><td>Y*</td><td>Y</td>
   </tr>
   <tr>
     <td style="text-align:left;color:red">ESCALATION</td>
-    <td colspan="7" style="background:#dadce0"></td><td>Y*</td><td>Y*</td>
+    <td colspan="7" style="background:#dadce0"></td><td>Y*</td><td>Y</td>
   </tr>
 </table>
diff --git a/hw/ip/lc_ctrl/dv/env/lc_ctrl_env_pkg.sv b/hw/ip/lc_ctrl/dv/env/lc_ctrl_env_pkg.sv
index 512b7996436bc..c67dcf320ac88 100644
--- a/hw/ip/lc_ctrl/dv/env/lc_ctrl_env_pkg.sv
+++ b/hw/ip/lc_ctrl/dv/env/lc_ctrl_env_pkg.sv
@@ -77,13 +77,13 @@ package lc_ctrl_env_pkg;
     // Rma
     {On,  On,  On,  On,  On,  On,  On,  On,  On,  On,  Off},
     // Scrap
-    {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, Off},
+    {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, On},
     // PostTrans
-    {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, Off},
+    {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, On},
     // Escalate
     {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, On},
     // Invalid
-    {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, Off}
+    {Off, Off, Off, Off, Off, Off, Off, Off, Off, Off, On}
   };
 
   // associative array cannot declare parameter here, so we used const instead
diff --git a/hw/ip/lc_ctrl/dv/env/lc_ctrl_scoreboard.sv b/hw/ip/lc_ctrl/dv/env/lc_ctrl_scoreboard.sv
index 2bd0536ccd0b8..6e3bc2a7a5199 100644
--- a/hw/ip/lc_ctrl/dv/env/lc_ctrl_scoreboard.sv
+++ b/hw/ip/lc_ctrl/dv/env/lc_ctrl_scoreboard.sv
@@ -104,6 +104,7 @@ class lc_ctrl_scoreboard extends cip_base_scoreboard #(
     bit     do_read_check   = 1'b0;
     bit     write           = item.is_write();
     uvm_reg_addr_t csr_addr = ral.get_word_aligned_addr(item.a_addr);
+    lc_outputs_t exp        = '{default:lc_ctrl_pkg::Off};
 
     bit addr_phase_read   = (!write && channel == AddrChannel);
     bit addr_phase_write  = (write && channel == AddrChannel);
@@ -132,8 +133,10 @@ class lc_ctrl_scoreboard extends cip_base_scoreboard #(
       "lc_transition_cnt", "lc_state": do_read_check = 1;
       "status": begin
         if (data_phase_read) begin
-          // when lc successfully req a transition, all outputs are turned off
-          if (item.d_data[ral.status.transition_successful.get_lsb_pos()]) check_lc_outputs();
+          // when lc successfully req a transition, all outputs are turned off, except for the
+          // lc_escalate_en_o signal, which is asserted when in scrap state.
+          exp.lc_escalate_en_o = lc_ctrl_pkg::On;
+          if (item.d_data[ral.status.transition_successful.get_lsb_pos()]) check_lc_outputs(exp);
         end
       end
       default: begin
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
index 8ec8e37dd105a..48cbfdf55ddc5 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl.sv
@@ -456,23 +456,6 @@ module lc_ctrl
   assign pwr_lc_o.lc_done = lc_done_q;
   assign pwr_lc_o.lc_idle = lc_idle_q;
 
-  // Life cycle ACK signals.
-  lc_tx_t [0:0] lc_clk_byp_ack;
-  prim_lc_sync u_prim_lc_sync_clk_byp_ack (
-    .clk_i,
-    .rst_ni,
-    .lc_en_i(lc_clk_byp_ack_i),
-    .lc_en_o(lc_clk_byp_ack)
-  );
-
-  lc_tx_t [0:0] lc_flash_rma_ack;
-  prim_lc_sync u_prim_lc_sync_flash_rma_ack (
-    .clk_i,
-    .rst_ni,
-    .lc_en_i(lc_flash_rma_ack_i),
-    .lc_en_o(lc_flash_rma_ack)
-  );
-
   ////////////
   // LC FSM //
   ////////////
@@ -532,9 +515,9 @@ module lc_ctrl
     .lc_escalate_en_o,
     .lc_check_byp_en_o,
     .lc_clk_byp_req_o,
-    .lc_clk_byp_ack_i      ( lc_clk_byp_ack[0]               ),
+    .lc_clk_byp_ack_i,
     .lc_flash_rma_req_o,
-    .lc_flash_rma_ack_i    ( lc_flash_rma_ack[0]             ),
+    .lc_flash_rma_ack_i,
     .lc_keymgr_div_o
   );
 
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
index 11cb9fe49b23e..4724da80bce2c 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
@@ -70,7 +70,7 @@ module lc_ctrl_fsm
   output lc_tx_t                lc_keymgr_en_o,
   output lc_tx_t                lc_escalate_en_o,
   output lc_tx_t                lc_check_byp_en_o,
-    // Request and feedback to/from clock manager and AST.
+  // Request and feedback to/from clock manager and AST.
   output lc_tx_t                lc_clk_byp_req_o,
   input  lc_tx_t                lc_clk_byp_ack_i,
   // Request and feedback to/from flash controller
@@ -80,6 +80,33 @@ module lc_ctrl_fsm
   output lc_keymgr_div_t        lc_keymgr_div_o
 );
 
+  /////////////////////////////
+  // Synchronizers / Buffers //
+  /////////////////////////////
+
+  // We use multiple copies of these signals in the
+  // FSM checks below.
+  lc_tx_t [2:0] lc_clk_byp_ack;
+  lc_tx_t [1:0] lc_flash_rma_ack;
+
+  prim_lc_sync #(
+    .NumCopies(3)
+  ) u_prim_lc_sync_clk_byp_ack (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_clk_byp_ack_i),
+    .lc_en_o(lc_clk_byp_ack)
+  );
+
+  prim_lc_sync #(
+    .NumCopies(2)
+  ) u_prim_lc_sync_flash_rma_ack (
+    .clk_i,
+    .rst_ni,
+    .lc_en_i(lc_flash_rma_ack_i),
+    .lc_en_o(lc_flash_rma_ack)
+  );
+
   ///////////////
   // FSM Logic //
   ///////////////
@@ -97,9 +124,9 @@ module lc_ctrl_fsm
   // Working register for hashed token.
   lc_token_t hashed_token_d, hashed_token_q;
 
-  // Feed the lc state reg back to the programming interface of OTP.
-  assign otp_prog_lc_state_o = lc_state_q;
-  assign otp_prog_lc_cnt_o   = lc_cnt_q;
+  // Feed the next lc state reg back to the programming interface of OTP.
+  assign otp_prog_lc_state_o = next_lc_state;
+  assign otp_prog_lc_cnt_o   = next_lc_cnt;
 
   // Conditional LC signal outputs
   lc_tx_t lc_clk_byp_req, lc_flash_rma_req, lc_check_byp_en;
@@ -166,10 +193,8 @@ module lc_ctrl_fsm
       // in the lc_ctrl_signal_decode submodule.
       IdleSt: begin
         idle_o = 1'b1;
-        lc_clk_byp_req   = Off;
-        lc_flash_rma_req = Off;
-        lc_check_byp_en  = Off;
         // Continuously fetch LC state vector from OTP.
+        // The state is locked in once a transition is started.
         lc_state_d    = lc_state_i;
         lc_cnt_d      = lc_cnt_i;
         lc_id_state_d = lc_id_state_i;
@@ -194,7 +219,7 @@ module lc_ctrl_fsm
                                LcStTestLocked1,
                                LcStTestLocked2}) begin
           lc_clk_byp_req = On;
-          if (lc_clk_byp_ack_i == On) begin
+          if (lc_clk_byp_ack[0] == On) begin
             fsm_state_d = CntIncrSt;
           end
         end else begin
@@ -209,14 +234,22 @@ module lc_ctrl_fsm
           fsm_state_d = PostTransSt;
         end else begin
           fsm_state_d = CntProgSt;
-          lc_cnt_d = next_lc_cnt;
         end
       end
       ///////////////////////////////////////////////////////////////////
       // This programs the life cycle counter state.
       CntProgSt: begin
         otp_prog_req_o = 1'b1;
-        // Check return value and
+
+        // If the clock mux has been steered, double check that this is still the case.
+        // Otherwise abort the transition operation.
+        if (lc_clk_byp_req != lc_clk_byp_ack[1]) begin
+            fsm_state_d = PostTransSt;
+            otp_prog_error_o = 1'b1;
+        end
+
+        // Check return value and abort if there
+        // was an error.
         if (otp_prog_ack_i) begin
           if (otp_prog_err_i) begin
             fsm_state_d = PostTransSt;
@@ -263,7 +296,7 @@ module lc_ctrl_fsm
       FlashRmaSt: begin
         if (trans_target_i == DecLcStRma) begin
           lc_flash_rma_req = On;
-          if (lc_flash_rma_ack_i == On) begin
+          if (lc_flash_rma_ack[0] == On) begin
             fsm_state_d = TokenCheck0St;
           end
         end else begin
@@ -283,16 +316,15 @@ module lc_ctrl_fsm
           // all of them must be true at the same time.
           if ((trans_target_i != DecLcStRma &&
                lc_flash_rma_req_o == Off    &&
-               lc_flash_rma_ack_i == Off)   ||
+               lc_flash_rma_ack[1] == Off)   ||
               (trans_target_i == DecLcStRma &&
                lc_flash_rma_req_o == On     &&
-               lc_flash_rma_ack_i == On)) begin
+               lc_flash_rma_ack[1] == On)) begin
             if (hashed_token_i == hashed_token_mux) begin
               if (fsm_state_q == TokenCheck1St) begin
                 // This is the only way we can get into the
                 // programming state.
                 fsm_state_d = TransProgSt;
-                lc_state_d = next_lc_state;
               end else begin
                 fsm_state_d = TokenCheck1St;
               end
@@ -314,6 +346,14 @@ module lc_ctrl_fsm
       // done with the transition and can go into the terminal PosTransSt.
       TransProgSt: begin
         otp_prog_req_o = 1'b1;
+
+        // If the clock mux has been steered, double check that this is still the case.
+        // Otherwise abort the transition operation.
+        if (lc_clk_byp_req != lc_clk_byp_ack[2]) begin
+            fsm_state_d = PostTransSt;
+            otp_prog_error_o = 1'b1;
+        end
+
         if (otp_prog_ack_i) begin
           fsm_state_d = PostTransSt;
           otp_prog_error_o = otp_prog_err_i;
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
index 6087d6d85cbd3..fc18fa56bdc5e 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
@@ -67,94 +67,124 @@ module lc_ctrl_signal_decode
     lc_keymgr_div_d          = RndCnstLcKeymgrDivInvalid;
     // The escalation life cycle signal is always decoded, no matter
     // which state we currently are in.
+    // Note that this can be overridden by scrap states further below.
     if (esc_wipe_secrets_i) begin
       lc_escalate_en = On;
     end
 
-    // Only broadcast during the following main FSM states
-    if (lc_state_valid_i && fsm_state_i inside {IdleSt,
-                                                ClkMuxSt,
-                                                CntIncrSt,
-                                                CntProgSt,
-                                                TransCheckSt,
-                                                FlashRmaSt,
-                                                TokenHashSt,
-                                                TokenCheck0St,
-                                                TokenCheck1St}) begin
-      unique case (lc_state_i)
-        ///////////////////////////////////////////////////////////////////
-        // Enable DFT and debug functionality, including the CPU in the
-        // test unlocked states.
-        LcStTestUnlocked0,
-        LcStTestUnlocked1,
-        LcStTestUnlocked2,
-        LcStTestUnlocked3: begin
-          lc_dft_en            = On;
-          lc_nvm_debug_en      = On;
-          lc_hw_debug_en       = On;
-          lc_cpu_en            = On;
-          lc_iso_part_sw_wr_en = On;
-          lc_keymgr_div_d      = RndCnstLcKeymgrDivTestDevRma;
-        end
-        ///////////////////////////////////////////////////////////////////
-        // Enable production functions
-        LcStProd, LcStProdEnd: begin
-          lc_cpu_en              = On;
-          lc_keymgr_en           = On;
-          lc_owner_seed_sw_rw_en = On;
-          lc_iso_part_sw_wr_en   = On;
-          lc_iso_part_sw_rd_en   = On;
-          lc_keymgr_div_d        = RndCnstLcKeymgrDivProduction;
-          // Only allow provisioning if the device has not yet been personalized.
-          if (lc_id_state_i == LcIdBlank) begin
-            lc_creator_seed_sw_rw_en = On;
-          end
-          // Only allow hardware to consume the seeds once personalized.
-          if (lc_id_state_i == LcIdPersonalized) begin
-            lc_seed_hw_rd_en = On;
-          end
+    unique case (fsm_state_i)
+      ///////////////////////////////////////////////////////////////////
+      // Don't broadcast anything in this state.
+      ResetSt: ;
+      ///////////////////////////////////////////////////////////////////
+      // Broadcasting of most signals is only enabled during the following life cycle states.
+      IdleSt,
+      ClkMuxSt,
+      CntIncrSt,
+      CntProgSt,
+      TransCheckSt,
+      FlashRmaSt,
+      TokenHashSt,
+      TokenCheck0St,
+      TokenCheck1St,
+      TransProgSt: begin
+        if (lc_state_valid_i) begin
+          unique case (lc_state_i)
+            ///////////////////////////////////////////////////////////////////
+            // RAW and test locked states, nothing to broadcast
+            LcStRaw,
+            LcStTestLocked0,
+            LcStTestLocked1,
+            LcStTestLocked2: ;
+            ///////////////////////////////////////////////////////////////////
+            // Enable DFT and debug functionality, including the CPU in the
+            // test unlocked states.
+            LcStTestUnlocked0,
+            LcStTestUnlocked1,
+            LcStTestUnlocked2,
+            LcStTestUnlocked3: begin
+              lc_dft_en            = On;
+              lc_nvm_debug_en      = On;
+              lc_hw_debug_en       = On;
+              lc_cpu_en            = On;
+              lc_iso_part_sw_wr_en = On;
+              lc_keymgr_div_d      = RndCnstLcKeymgrDivTestDevRma;
+            end
+            ///////////////////////////////////////////////////////////////////
+            // Enable production functions
+            LcStProd,
+            LcStProdEnd: begin
+              lc_cpu_en              = On;
+              lc_keymgr_en           = On;
+              lc_owner_seed_sw_rw_en = On;
+              lc_iso_part_sw_wr_en   = On;
+              lc_iso_part_sw_rd_en   = On;
+              lc_keymgr_div_d        = RndCnstLcKeymgrDivProduction;
+              // Only allow provisioning if the device has not yet been personalized.
+              if (lc_id_state_i == LcIdBlank) begin
+                lc_creator_seed_sw_rw_en = On;
+              end
+              // Only allow hardware to consume the seeds once personalized.
+              if (lc_id_state_i == LcIdPersonalized) begin
+                lc_seed_hw_rd_en = On;
+              end
 
+            end
+            ///////////////////////////////////////////////////////////////////
+            // Same functions as PROD, but with additional debug functionality.
+            LcStDev: begin
+              lc_hw_debug_en         = On;
+              lc_cpu_en              = On;
+              lc_keymgr_en           = On;
+              lc_owner_seed_sw_rw_en = On;
+              lc_iso_part_sw_wr_en   = On;
+              lc_iso_part_sw_rd_en   = On;
+              lc_keymgr_div_d        = RndCnstLcKeymgrDivTestDevRma;
+              // Only allow provisioning if the device has not yet been personalized.
+              if (lc_id_state_i == LcIdBlank) begin
+                lc_creator_seed_sw_rw_en = On;
+              end
+              // Only allow hardware to consume the seeds once personalized.
+              if (lc_id_state_i == LcIdPersonalized) begin
+                lc_seed_hw_rd_en = On;
+              end
+            end
+            ///////////////////////////////////////////////////////////////////
+            // Enable all test and production functions.
+            LcStRma: begin
+              lc_dft_en                = On;
+              lc_nvm_debug_en          = On;
+              lc_hw_debug_en           = On;
+              lc_cpu_en                = On;
+              lc_keymgr_en             = On;
+              lc_creator_seed_sw_rw_en = On;
+              lc_owner_seed_sw_rw_en   = On;
+              lc_iso_part_sw_wr_en     = On;
+              lc_iso_part_sw_rd_en     = On;
+              lc_seed_hw_rd_en         = On;
+              lc_keymgr_div_d          = RndCnstLcKeymgrDivTestDevRma;
+            end
+            ///////////////////////////////////////////////////////////////////
+            // Invalid or scrapped life cycle state, make sure the escalation
+            // signal is also asserted in this case.
+            default: begin
+              lc_escalate_en = On;
+            end
+          endcase // lc_state_i
         end
-        ///////////////////////////////////////////////////////////////////
-        // Same functions as PROD, but with additional debug functionality.
-        LcStDev: begin
-          lc_hw_debug_en         = On;
-          lc_cpu_en              = On;
-          lc_keymgr_en           = On;
-          lc_owner_seed_sw_rw_en = On;
-          lc_iso_part_sw_wr_en   = On;
-          lc_iso_part_sw_rd_en   = On;
-          lc_keymgr_div_d        = RndCnstLcKeymgrDivTestDevRma;
-          // Only allow provisioning if the device has not yet been personalized.
-          if (lc_id_state_i == LcIdBlank) begin
-            lc_creator_seed_sw_rw_en = On;
-          end
-          // Only allow hardware to consume the seeds once personalized.
-          if (lc_id_state_i == LcIdPersonalized) begin
-            lc_seed_hw_rd_en = On;
-          end
-        end
-        ///////////////////////////////////////////////////////////////////
-        // Enable all test and production functions.
-        LcStRma: begin
-          lc_dft_en                = On;
-          lc_nvm_debug_en          = On;
-          lc_hw_debug_en           = On;
-          lc_cpu_en                = On;
-          lc_keymgr_en             = On;
-          lc_creator_seed_sw_rw_en = On;
-          lc_owner_seed_sw_rw_en   = On;
-          lc_iso_part_sw_wr_en     = On;
-          lc_iso_part_sw_rd_en     = On;
-          lc_seed_hw_rd_en         = On;
-          lc_keymgr_div_d          = RndCnstLcKeymgrDivTestDevRma;
-        end
-        ///////////////////////////////////////////////////////////////////
-        // Invalid or scrapped life cycle state, do not assert
-        // any signals other than escalate_en and clk_byp_en.
-        default: ;
-      endcase // lc_state_i
-    end
+      end
+      ///////////////////////////////////////////////////////////////////
+      // Virtual scrap states, make sure the escalation signal is
+      // also asserted in this case.
+      PostTransSt,
+      EscalateSt,
+      InvalidSt: begin
+        lc_escalate_en = On;
+      end
+      default: begin
+        lc_escalate_en = On;
+      end
+    endcase // fsm_state_i
   end
 
   /////////////////////////////////
@@ -266,6 +296,47 @@ module lc_ctrl_signal_decode
       lc_keymgr_div_o == RndCnstLcKeymgrDivInvalid)
 
   `ASSERT(EscalationAlwaysDecoded_A,
-      (lc_escalate_en_o == On) == $past(esc_wipe_secrets_i))
+      esc_wipe_secrets_i |=> lc_escalate_en_o == On)
+
+  `ASSERT(FsmInScrap_A,
+      !(fsm_state_i inside {ResetSt,
+                            TransProgSt,
+                            IdleSt,
+                            ClkMuxSt,
+                            CntIncrSt,
+                            CntProgSt,
+                            TransCheckSt,
+                            FlashRmaSt,
+                            TokenHashSt,
+                            TokenCheck0St,
+                            TokenCheck1St})
+      |=>
+      lc_escalate_en_o == On)
+
+  `ASSERT(StateInScrap_A,
+      lc_state_valid_i &&
+      fsm_state_i inside {IdleSt,
+                          ClkMuxSt,
+                          CntIncrSt,
+                          CntProgSt,
+                          TransCheckSt,
+                          FlashRmaSt,
+                          TokenHashSt,
+                          TokenCheck0St,
+                          TokenCheck1St} &&
+      !(lc_state_i inside {LcStRaw,
+                           LcStTestUnlocked0,
+                           LcStTestLocked0,
+                           LcStTestUnlocked1,
+                           LcStTestLocked1,
+                           LcStTestUnlocked2,
+                           LcStTestLocked2,
+                           LcStTestUnlocked3,
+                           LcStDev,
+                           LcStProd,
+                           LcStProdEnd,
+                           LcStRma})
+      |=>
+      lc_escalate_en_o == On)
 
 endmodule : lc_ctrl_signal_decode
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_state_transition.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_state_transition.sv
index ceb82e635c923..b46758adab1e1 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_state_transition.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_state_transition.sv
@@ -39,7 +39,7 @@ module lc_ctrl_state_transition
     trans_cnt_oflw_error_o = 1'b0;
     trans_invalid_error_o = 1'b0;
 
-    if (fsm_state_i == CntIncrSt) begin
+    if (fsm_state_i inside {CntIncrSt, CntProgSt}) begin
       // In this state, the life cycle counter is incremented.
       // Throw an error if the counter is already maxed out.
       unique case (lc_cnt_i)
@@ -62,9 +62,14 @@ module lc_ctrl_state_transition
         LcCnt16:  trans_cnt_oflw_error_o = 1'b1;
         default:  trans_cnt_oflw_error_o = 1'b1;
       endcase // lc_cnt_i
+
+      // In case the transition target is SCRAP, max out the counter.
+      if (trans_target_i == DecLcStScrap) begin
+        next_lc_cnt_o = LcCnt16;
+      end
     end
 
-    if (fsm_state_i inside {TransCheckSt, TokenCheck0St, TokenCheck1St}) begin
+    if (fsm_state_i inside {TransCheckSt, TokenCheck0St, TokenCheck1St, TransProgSt}) begin
       // Check that the decoded transition indexes are valid
       // before indexing the state transition matrix.
       if (dec_lc_state_i <= DecLcStScrap ||
@@ -74,6 +79,10 @@ module lc_ctrl_state_transition
         // from InvalidTokenIdx.
         if (TransTokenIdxMatrix[dec_lc_state_i][trans_target_i] != InvalidTokenIdx) begin
           // Encode the target state.
+          // Note that the life cycle encoding itself also ensures that only certain transitions are
+          // possible. So even if this logic here is tampered with, the encoding values won't allow
+          // an invalid transition (instead, the programming operation will fail and leave the life
+          // cycle state corrupted/invalid).
           unique case (trans_target_i)
             DecLcStRaw:           next_lc_state_o = LcStRaw;
             DecLcStTestUnlocked0: next_lc_state_o = LcStTestUnlocked0;

PATCH_EOF
