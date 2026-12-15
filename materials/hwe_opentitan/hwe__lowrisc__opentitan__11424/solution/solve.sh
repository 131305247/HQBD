#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/data/keymgr.hjson b/hw/ip/keymgr/data/keymgr.hjson
index 98dda867763d0..841b7414d27d6 100644
--- a/hw/ip/keymgr/data/keymgr.hjson
+++ b/hw/ip/keymgr/data/keymgr.hjson
@@ -295,6 +295,11 @@
         further legal operations from executing.
       '''
     }
+    { name: "CTRL.FSM.CONSISTENCY",
+      desc: '''
+        Main and operational fsm transitions are consistent with software commands.
+      '''
+    }
     { name: "CTRL.FSM.GLOBAL_ESC",
       desc: '''
         When the system globally escalates, the main control fsm also transitions to invalid state
@@ -331,6 +336,11 @@
         Primary count is duplicated.
       '''
     }
+    { name: "SIDE_LOAD_SEL.CTRL.CONSISTENCY",
+      desc: '''
+        Sideload key slot select is checked for consistency against original software command.
+      '''
+    }
   ]
 
   regwidth: "32",
@@ -1071,20 +1081,30 @@
           desc: "Control FSM integrity error, asynchronous fault",
         },
         { bits: "8",
+          name: "CTRL_FSM_CHK",
+          resval: "0x0"
+          desc: "Control FSM cross check error, asynchronous fault",
+        },
+        { bits: "9",
           name: "CTRL_FSM_CNT",
           resval: "0x0"
           desc: "Control FSM counter integrity error, asynchronous fault",
         },
-        { bits: "9",
+        { bits: "10",
           name: "RESEED_CNT",
           resval: "0x0"
           desc: "Reseed counter integrity error, asynchronous fault",
         },
-        { bits: "10",
+        { bits: "11",
           name: "SIDE_CTRL_FSM",
           resval: "0x0"
           desc: "Sideload control FSM integrity error, asynchronous fault",
         },
+        { bits: "12",
+          name: "SIDE_CTRL_SEL",
+          resval: "0x0"
+          desc: "Sideload control key select error, synchronous fault",
+        },
       ]
     },
 
diff --git a/hw/ip/keymgr/doc/_index.md b/hw/ip/keymgr/doc/_index.md
index 36a4b5c3afa2c..fdc0dd2bb65c2 100644
--- a/hw/ip/keymgr/doc/_index.md
+++ b/hw/ip/keymgr/doc/_index.md
@@ -491,6 +491,34 @@ When later a successful `advance` call is made, the key manager then unlocks by
 An unsuccessful advance call (errors) does not unlock the binding.
 This allows the next stage of software to re-use the binding registers.
 
+### Custom Security Checks
+
+The keymgr has several custom security checks.
+
+#### One-Hot Command Check
+The command received by the kmac interface must always be in one-hot form and unchanging during the life time of a kmac transaction.
+If this check fails, an error is reflected in {{< regref FAULT_STATUS.CMD >}}.
+
+#### Unexpected KMAC Done
+The kmac done signal can only happen during the expected transaction window.
+If this check fails, an error is reflected in {{< regref FAULT_STATUS.KMAC_DONE >}}.
+
+#### Control State Machine Check
+This error checks for two things:
+-  The key manager can advance to one of the key states (e.g. RootKey, OwnerIntermediateKey) only when there is a legal advanced operation.
+-  The key manager can issue an advance or generate operation to the KMAC interface only if the original software request is an advanced or generate command.
+
+If these checks fail, an error is reflected in {{< regref FAULT_STATUS.CTRL_FSM_CHK >}}.
+
+#### Sideload Select Check
+A sideload key slot is selected for update only if the original software request targeted that key slot.
+
+If this check fails, an error is reflected in {{< regref FAULT_STATUS.SIDE_CTRL_SEL >}}.
+
+####
+
+####
+
 ## Hardware Interfaces
 {{< incGenFromIpDesc "../data/keymgr.hjson" "hwcfg" >}}
 
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index 5bc01e2bd71ce..46e3ff2761fa2 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -273,6 +273,7 @@ module keymgr
   logic sw_binding_unlock;
   logic [CdiWidth-1:0] cdi_sel;
   logic sideload_fsm_err;
+  logic sideload_sel_err;
 
   for (genvar i = 0; i < Shares; i++) begin : gen_truncate_data
     assign kmac_data_truncated[i] = kmac_data[i][KeyWidth-1:0];
@@ -288,6 +289,7 @@ module keymgr
     .shadowed_update_err_i(shadowed_update_err),
     .shadowed_storage_err_i(shadowed_storage_err),
     .reseed_cnt_err_i(reseed_cnt_err),
+    .sideload_sel_err_i(sideload_sel_err),
     .sideload_fsm_err_i(sideload_fsm_err),
     .prng_reseed_req_o(reseed_req),
     .prng_reseed_ack_i(reseed_ack),
@@ -445,18 +447,18 @@ module keymgr
 
   // Generate output operation input construction
   logic [KeyWidth-1:0] output_key;
-  keymgr_key_dest_e cipher_sel;
-  logic [KeyWidth-1:0] cipher_seed;
+  keymgr_key_dest_e dest_sel;
+  logic [KeyWidth-1:0] dest_seed;
 
-  assign cipher_sel = keymgr_key_dest_e'(reg2hw.control_shadowed.dest_sel.q);
-  assign cipher_seed = cipher_sel == Aes  ? aes_seed  :
-                       cipher_sel == Kmac ? kmac_seed :
-                       cipher_sel == Otbn ? otbn_seed : none_seed;
+  assign dest_sel = keymgr_key_dest_e'(reg2hw.control_shadowed.dest_sel.q);
+  assign dest_seed = dest_sel == Aes  ? aes_seed  :
+                       dest_sel == Kmac ? kmac_seed :
+                       dest_sel == Otbn ? otbn_seed : none_seed;
   assign output_key = mubi4_test_true_strict(hw_key_sel) ? hard_output_seed :
                       soft_output_seed;
   assign gen_in = invalid_stage_sel ? {GenLfsrCopies{lfsr[31:0]}} : {reg2hw.key_version,
                                                                      reg2hw.salt,
-                                                                     cipher_seed,
+                                                                     dest_seed,
                                                                      output_key};
 
   // Advance state operation input construction
@@ -538,7 +540,7 @@ module keymgr
     .entropy_i(data_rand),
     .clr_key_i(keymgr_sideload_clr_e'(reg2hw.sideload_clear.q)),
     .wipe_key_i(wipe_key),
-    .dest_sel_i(cipher_sel),
+    .dest_sel_i(dest_sel),
     .hw_key_sel_i(hw_key_sel),
     // SEC_CM: OUTPUT_KEYS.CTRL.REDUN
     .data_en_i(data_en),
@@ -549,6 +551,7 @@ module keymgr
     .aes_key_o,
     .otbn_key_o,
     .kmac_key_o,
+    .sideload_sel_err_o(sideload_sel_err),
     .fsm_err_o(sideload_fsm_err)
   );
 
@@ -627,20 +630,24 @@ module keymgr
   assign hw2reg.fault_status.regfile_intg.de  = fault_code[FaultRegIntg];
   assign hw2reg.fault_status.shadow.de        = fault_code[FaultShadow];
   assign hw2reg.fault_status.ctrl_fsm_intg.de = fault_code[FaultCtrlFsm];
+  assign hw2reg.fault_status.ctrl_fsm_chk.de  = fault_code[FaultCtrlFsmChk];
   assign hw2reg.fault_status.ctrl_fsm_cnt.de  = fault_code[FaultCtrlCnt];
   assign hw2reg.fault_status.reseed_cnt.de    = fault_code[FaultReseedCnt];
   assign hw2reg.fault_status.side_ctrl_fsm.de = fault_code[FaultSideFsm];
+  assign hw2reg.fault_status.side_ctrl_sel.de = fault_code[FaultSideSel];
   assign hw2reg.fault_status.cmd.d            = 1'b1;
   assign hw2reg.fault_status.kmac_fsm.d       = 1'b1;
   assign hw2reg.fault_status.kmac_done.d      = 1'b1;
   assign hw2reg.fault_status.kmac_op.d        = 1'b1;
   assign hw2reg.fault_status.kmac_out.d       = 1'b1;
   assign hw2reg.fault_status.regfile_intg.d   = 1'b1;
-  assign hw2reg.fault_status.ctrl_fsm_intg.d  = 1'b1;
   assign hw2reg.fault_status.shadow.d         = 1'b1;
+  assign hw2reg.fault_status.ctrl_fsm_intg.d  = 1'b1;
+  assign hw2reg.fault_status.ctrl_fsm_chk.d   = 1'b1;
   assign hw2reg.fault_status.ctrl_fsm_cnt.d   = 1'b1;
   assign hw2reg.fault_status.reseed_cnt.d     = 1'b1;
   assign hw2reg.fault_status.side_ctrl_fsm.d  = 1'b1;
+  assign hw2reg.fault_status.side_ctrl_sel.d  = 1'b1;
 
   // There are two types of alerts
   // - alerts for hardware errors, these could not have been generated by software.
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index db98bb550c07a..746ec8cc4935b 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -25,6 +25,7 @@ module keymgr_ctrl
   input shadowed_update_err_i,
   input shadowed_storage_err_i,
   input reseed_cnt_err_i,
+  input sideload_sel_err_i,
   input sideload_fsm_err_i,
 
   // Software interface
@@ -255,6 +256,7 @@ module keymgr_ctrl
   //   state.
   // - when there are no operations, the key state also should be exposed.
   assign key_o.valid = op_req;
+
   assign cdi_sel_o = advance_sel ? cdi_cnt : op_cdi_sel_i;
 
   assign invalid_stage_sel_o = ~(stage_sel_o inside {Creator, OwnerInt, Owner});
@@ -675,6 +677,10 @@ module keymgr_ctrl
     .state_o ( op_state_raw_q )
   );
 
+  logic gen_en;
+  assign id_en_o = gen_en & gen_id_op;
+  assign gen_en_o = gen_en & (gen_sw_op | gen_hw_op);
+
   always_comb begin
     op_state_d = op_state_q;
     op_update = 1'b0;
@@ -683,9 +689,8 @@ module keymgr_ctrl
 
     // output to kmac interface
     adv_en_o = 1'b0;
-    id_en_o = 1'b0;
-    gen_en_o = 1'b0;
 
+    gen_en = 1'b0;
     op_fsm_err = 1'b0;
 
     unique case (op_state_q)
@@ -717,8 +722,7 @@ module keymgr_ctrl
 
       // Not an advanced operation
       StWait: begin
-        id_en_o = gen_id_op;
-        gen_en_o = gen_sw_op | gen_hw_op;
+        gen_en = 1'b1;
 
         if (kmac_done_i) begin
           op_ack = 1'b1;
@@ -746,6 +750,38 @@ module keymgr_ctrl
                          (op_ack | op_update)                ? KeyUpdateKmac : KeyUpdateIdle;
 
 
+  /////////////////////////
+  // Cross-checks, errors and faults
+  /////////////////////////
+
+  logic vld_state_change_d, vld_state_change_q;
+  assign vld_state_change_d = (state_d != state_q) &
+                              (state_d inside {StCtrlInit,
+                                               StCtrlCreatorRootKey,
+                                               StCtrlOwnerIntKey,
+                                               StCtrlOwnerKey});
+
+  // capture for cross check in following cycle
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      vld_state_change_q <= '0;
+    end else begin
+      vld_state_change_q <= vld_state_change_d;
+    end
+  end
+
+  // state cross check
+  // if the state advanced, ensure that it was due to an advanced operation
+  logic state_change_err;
+  assign state_change_err = vld_state_change_q & !adv_op;
+
+
+  // operational state cross check.  The state value must be consistent with
+  // the input operations.
+  logic op_state_cmd_err;
+  assign op_state_cmd_err = (adv_en_o & ~(advance_sel | disable_sel)) |
+                            (gen_en_o & ~gen_op);
+
   // Advance calls are made up of multiple rounds of kmac operations.
   // Any sync error that occurs is treated as an error of the entire call.
   // Therefore sync errors that happen before the end of the call must be
@@ -778,6 +814,7 @@ module keymgr_ctrl
   // sync faults
   assign sync_fault_d[SyncFaultKmacOp] = err_vld & kmac_op_err_i;
   assign sync_fault_d[SyncFaultKmacOut] = err_vld & invalid_kmac_out;
+  assign sync_fault_d[SyncFaultSideSel] = err_vld & sideload_sel_err_i;
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
       sync_fault_q <= '0;
@@ -805,6 +842,9 @@ module keymgr_ctrl
   assign async_fault_d[AsyncFaultRegIntg]  = regfile_intg_err_i;
   assign async_fault_d[AsyncFaultShadow ]  = shadowed_storage_err_i;
   assign async_fault_d[AsyncFaultFsmIntg]  = state_intg_err_q | data_fsm_err | op_fsm_err;
+
+  // SEC_CM: CTRL.FSM.CONSISTENCY
+  assign async_fault_d[AsyncFaultFsmChk]   = state_change_err | op_state_cmd_err;
   assign async_fault_d[AsyncFaultCntErr ]  = cnt_err;
   assign async_fault_d[AsyncFaultRCntErr]  = reseed_cnt_err_i;
   assign async_fault_d[AsyncFaultSideErr]  = sideload_fsm_err_i;
@@ -817,17 +857,19 @@ module keymgr_ctrl
   assign error_o[ErrShadowUpdate] = async_err[AsyncErrShadowUpdate];
 
   // output to fault code register
-  assign fault_o[FaultKmacOp]    = op_ack & sync_fault[SyncFaultKmacOp];
-  assign fault_o[FaultKmacOut]   = op_ack & sync_fault[SyncFaultKmacOut];
-  assign fault_o[FaultKmacCmd]   = async_fault[AsyncFaultKmacCmd];
-  assign fault_o[FaultKmacFsm]   = async_fault[AsyncFaultKmacFsm];
-  assign fault_o[FaultKmacDone]  = async_fault[AsyncFaultKmacDone];
-  assign fault_o[FaultRegIntg]   = async_fault[AsyncFaultRegIntg];
-  assign fault_o[FaultShadow]    = async_fault[AsyncFaultShadow];
-  assign fault_o[FaultCtrlFsm]   = async_fault[AsyncFaultFsmIntg];
-  assign fault_o[FaultCtrlCnt]   = async_fault[AsyncFaultCntErr];
-  assign fault_o[FaultReseedCnt] = async_fault[AsyncFaultRCntErr];
-  assign fault_o[FaultSideFsm]   = async_fault[AsyncFaultSideErr];
+  assign fault_o[FaultKmacOp]     = op_ack & sync_fault[SyncFaultKmacOp];
+  assign fault_o[FaultKmacOut]    = op_ack & sync_fault[SyncFaultKmacOut];
+  assign fault_o[FaultSideSel]    = op_ack & sync_fault[SyncFaultSideSel];
+  assign fault_o[FaultKmacCmd]    = async_fault[AsyncFaultKmacCmd];
+  assign fault_o[FaultKmacFsm]    = async_fault[AsyncFaultKmacFsm];
+  assign fault_o[FaultKmacDone]   = async_fault[AsyncFaultKmacDone];
+  assign fault_o[FaultRegIntg]    = async_fault[AsyncFaultRegIntg];
+  assign fault_o[FaultShadow]     = async_fault[AsyncFaultShadow];
+  assign fault_o[FaultCtrlFsm]    = async_fault[AsyncFaultFsmIntg];
+  assign fault_o[FaultCtrlFsmChk] = async_fault[AsyncFaultFsmChk];
+  assign fault_o[FaultCtrlCnt]    = async_fault[AsyncFaultCntErr];
+  assign fault_o[FaultReseedCnt]  = async_fault[AsyncFaultRCntErr];
+  assign fault_o[FaultSideFsm]    = async_fault[AsyncFaultSideErr];
 
   always_comb begin
     status_o = OpIdle;
diff --git a/hw/ip/keymgr/rtl/keymgr_kmac_if.sv b/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
index d4880f6bd09b9..d6993a940d42a 100644
--- a/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
+++ b/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
@@ -121,6 +121,7 @@ module keymgr_kmac_if import keymgr_pkg::*;(
   logic [3:0] inputs_invalid_d, inputs_invalid_q;
   logic clr_err;
   logic kmac_done_vld;
+  logic cmd_chk;
 
   data_state_e state_q, state_d;
 
@@ -192,11 +193,16 @@ module keymgr_kmac_if import keymgr_pkg::*;(
 
     kmac_done_vld = '0;
 
+    cmd_chk = 1'b1;
+
     unique case (state_q)
 
       StIdle: begin
         // if for some reason multiple bits are set, adv_en has priority
         // as the current key state will be destroyed
+
+        // cross check for commands once trasnaction begins
+        cmd_chk = '0;
         if (start) begin
           cnt_set = 1'b1;
           if (adv_en_i) begin
@@ -256,6 +262,7 @@ module keymgr_kmac_if import keymgr_pkg::*;(
       end
 
       StClean: begin
+        cmd_chk = '0;
         done_o = 1'b1;
 
         // wait for control side to ack done by waiting start de-assertion
@@ -346,28 +353,43 @@ module keymgr_kmac_if import keymgr_pkg::*;(
 
 
   // the enables must be 1 hot
-  logic [2:0] enables, enables_sub;
-  assign enables = {adv_en_i, id_en_i, gen_en_i};
-  assign enables_sub = enables - 1'b1;
+  logic [2:0] enables_d, enables_q, enables_sub;
+  assign enables_d = {adv_en_i, id_en_i, gen_en_i};
+  assign enables_sub = enables_d - 1'b1;
+
+  // cross check to ensure the one-hot command that kicked off
+  // the transaction remains consistent throughout.
+  logic cmd_consty_err_q, cmd_consty_err_d;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      enables_q <= '0;
+    end else if (cnt_set) begin
+      enables_q <= enables_d;
+    end
+  end
+  assign cmd_consty_err_d = (cmd_chk & (enables_q != enables_d)) |
+                            cmd_consty_err_q;
 
   // if a one hot error occurs, latch onto it permanently
   // SEC_CM: KMAC_IF_CMD.CTRL.CONSISTENCY
   logic one_hot_err_q, one_hot_err_d;
-  assign one_hot_err_d = |(enables & enables_sub) |
+  assign one_hot_err_d = |(enables_d & enables_sub) |
                          one_hot_err_q;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
       one_hot_err_q <= '0;
       kmac_done_err_q <= '0;
+      cmd_consty_err_q <= '0;
     end else begin
       one_hot_err_q <= one_hot_err_d;
       kmac_done_err_q <= kmac_done_err_d;
+      cmd_consty_err_q <= cmd_consty_err_d;
     end
   end
 
   // command error occurs if kmac errors or if the command itself is invalid
-  assign cmd_error_o = one_hot_err_q;
+  assign cmd_error_o = one_hot_err_q | cmd_consty_err_q;
 
   // request entropy to churn whenever a transaction is accepted
   assign prng_en_o = kmac_data_o.valid & kmac_data_i.ready;
diff --git a/hw/ip/keymgr/rtl/keymgr_pkg.sv b/hw/ip/keymgr/rtl/keymgr_pkg.sv
index 1a2f8d9513444..e8d668aafce1f 100644
--- a/hw/ip/keymgr/rtl/keymgr_pkg.sv
+++ b/hw/ip/keymgr/rtl/keymgr_pkg.sv
@@ -153,6 +153,7 @@ package keymgr_pkg;
   typedef enum logic [1:0] {
     SyncFaultKmacOp,
     SyncFaultKmacOut,
+    SyncFaultSideSel,
     SyncFaultLastIdx
   } keymgr_sync_fault_e;
 
@@ -163,6 +164,7 @@ package keymgr_pkg;
     AsyncFaultRegIntg,
     AsyncFaultShadow,
     AsyncFaultFsmIntg,
+    AsyncFaultFsmChk,
     AsyncFaultCntErr,
     AsyncFaultRCntErr,
     AsyncFaultSideErr,
@@ -189,9 +191,11 @@ package keymgr_pkg;
     FaultRegIntg,
     FaultShadow,
     FaultCtrlFsm,
+    FaultCtrlFsmChk,
     FaultCtrlCnt,
     FaultReseedCnt,
     FaultSideFsm,
+    FaultSideSel,
     FaultLastPos
   } keymgr_fault_pos_e;
 
diff --git a/hw/ip/keymgr/rtl/keymgr_reg_pkg.sv b/hw/ip/keymgr/rtl/keymgr_reg_pkg.sv
index c86426c3302ee..5ec2e8858c2f0 100644
--- a/hw/ip/keymgr/rtl/keymgr_reg_pkg.sv
+++ b/hw/ip/keymgr/rtl/keymgr_reg_pkg.sv
@@ -140,6 +140,9 @@ package keymgr_reg_pkg;
     struct packed {
       logic        q;
     } ctrl_fsm_intg;
+    struct packed {
+      logic        q;
+    } ctrl_fsm_chk;
     struct packed {
       logic        q;
     } ctrl_fsm_cnt;
@@ -149,6 +152,9 @@ package keymgr_reg_pkg;
     struct packed {
       logic        q;
     } side_ctrl_fsm;
+    struct packed {
+      logic        q;
+    } side_ctrl_sel;
   } keymgr_reg2hw_fault_status_reg_t;
 
   typedef struct packed {
@@ -237,6 +243,10 @@ package keymgr_reg_pkg;
       logic        d;
       logic        de;
     } ctrl_fsm_intg;
+    struct packed {
+      logic        d;
+      logic        de;
+    } ctrl_fsm_chk;
     struct packed {
       logic        d;
       logic        de;
@@ -249,41 +259,45 @@ package keymgr_reg_pkg;
       logic        d;
       logic        de;
     } side_ctrl_fsm;
+    struct packed {
+      logic        d;
+      logic        de;
+    } side_ctrl_sel;
   } keymgr_hw2reg_fault_status_reg_t;
 
   // Register -> HW type
   typedef struct packed {
-    keymgr_reg2hw_intr_state_reg_t intr_state; // [943:943]
-    keymgr_reg2hw_intr_enable_reg_t intr_enable; // [942:942]
-    keymgr_reg2hw_intr_test_reg_t intr_test; // [941:940]
-    keymgr_reg2hw_alert_test_reg_t alert_test; // [939:936]
-    keymgr_reg2hw_start_reg_t start; // [935:935]
-    keymgr_reg2hw_control_shadowed_reg_t control_shadowed; // [934:928]
-    keymgr_reg2hw_sideload_clear_reg_t sideload_clear; // [927:925]
-    keymgr_reg2hw_reseed_interval_shadowed_reg_t reseed_interval_shadowed; // [924:909]
-    keymgr_reg2hw_sw_binding_regwen_reg_t sw_binding_regwen; // [908:907]
-    keymgr_reg2hw_sealing_sw_binding_mreg_t [7:0] sealing_sw_binding; // [906:651]
-    keymgr_reg2hw_attest_sw_binding_mreg_t [7:0] attest_sw_binding; // [650:395]
-    keymgr_reg2hw_salt_mreg_t [7:0] salt; // [394:139]
-    keymgr_reg2hw_key_version_mreg_t [0:0] key_version; // [138:107]
-    keymgr_reg2hw_max_creator_key_ver_shadowed_reg_t max_creator_key_ver_shadowed; // [106:75]
-    keymgr_reg2hw_max_owner_int_key_ver_shadowed_reg_t max_owner_int_key_ver_shadowed; // [74:43]
-    keymgr_reg2hw_max_owner_key_ver_shadowed_reg_t max_owner_key_ver_shadowed; // [42:11]
-    keymgr_reg2hw_fault_status_reg_t fault_status; // [10:0]
+    keymgr_reg2hw_intr_state_reg_t intr_state; // [945:945]
+    keymgr_reg2hw_intr_enable_reg_t intr_enable; // [944:944]
+    keymgr_reg2hw_intr_test_reg_t intr_test; // [943:942]
+    keymgr_reg2hw_alert_test_reg_t alert_test; // [941:938]
+    keymgr_reg2hw_start_reg_t start; // [937:937]
+    keymgr_reg2hw_control_shadowed_reg_t control_shadowed; // [936:930]
+    keymgr_reg2hw_sideload_clear_reg_t sideload_clear; // [929:927]
+    keymgr_reg2hw_reseed_interval_shadowed_reg_t reseed_interval_shadowed; // [926:911]
+    keymgr_reg2hw_sw_binding_regwen_reg_t sw_binding_regwen; // [910:909]
+    keymgr_reg2hw_sealing_sw_binding_mreg_t [7:0] sealing_sw_binding; // [908:653]
+    keymgr_reg2hw_attest_sw_binding_mreg_t [7:0] attest_sw_binding; // [652:397]
+    keymgr_reg2hw_salt_mreg_t [7:0] salt; // [396:141]
+    keymgr_reg2hw_key_version_mreg_t [0:0] key_version; // [140:109]
+    keymgr_reg2hw_max_creator_key_ver_shadowed_reg_t max_creator_key_ver_shadowed; // [108:77]
+    keymgr_reg2hw_max_owner_int_key_ver_shadowed_reg_t max_owner_int_key_ver_shadowed; // [76:45]
+    keymgr_reg2hw_max_owner_key_ver_shadowed_reg_t max_owner_key_ver_shadowed; // [44:13]
+    keymgr_reg2hw_fault_status_reg_t fault_status; // [12:0]
   } keymgr_reg2hw_t;
 
   // HW -> register type
   typedef struct packed {
-    keymgr_hw2reg_intr_state_reg_t intr_state; // [568:567]
-    keymgr_hw2reg_cfg_regwen_reg_t cfg_regwen; // [566:566]
-    keymgr_hw2reg_start_reg_t start; // [565:564]
-    keymgr_hw2reg_sw_binding_regwen_reg_t sw_binding_regwen; // [563:563]
-    keymgr_hw2reg_sw_share0_output_mreg_t [7:0] sw_share0_output; // [562:299]
-    keymgr_hw2reg_sw_share1_output_mreg_t [7:0] sw_share1_output; // [298:35]
-    keymgr_hw2reg_working_state_reg_t working_state; // [34:31]
-    keymgr_hw2reg_op_status_reg_t op_status; // [30:28]
-    keymgr_hw2reg_err_code_reg_t err_code; // [27:22]
-    keymgr_hw2reg_fault_status_reg_t fault_status; // [21:0]
+    keymgr_hw2reg_intr_state_reg_t intr_state; // [572:571]
+    keymgr_hw2reg_cfg_regwen_reg_t cfg_regwen; // [570:570]
+    keymgr_hw2reg_start_reg_t start; // [569:568]
+    keymgr_hw2reg_sw_binding_regwen_reg_t sw_binding_regwen; // [567:567]
+    keymgr_hw2reg_sw_share0_output_mreg_t [7:0] sw_share0_output; // [566:303]
+    keymgr_hw2reg_sw_share1_output_mreg_t [7:0] sw_share1_output; // [302:39]
+    keymgr_hw2reg_working_state_reg_t working_state; // [38:35]
+    keymgr_hw2reg_op_status_reg_t op_status; // [34:32]
+    keymgr_hw2reg_err_code_reg_t err_code; // [31:26]
+    keymgr_hw2reg_fault_status_reg_t fault_status; // [25:0]
   } keymgr_hw2reg_t;
 
   // Register offsets
diff --git a/hw/ip/keymgr/rtl/keymgr_reg_top.sv b/hw/ip/keymgr/rtl/keymgr_reg_top.sv
index e25c5810cfe9f..e7c79c8025964 100644
--- a/hw/ip/keymgr/rtl/keymgr_reg_top.sv
+++ b/hw/ip/keymgr/rtl/keymgr_reg_top.sv
@@ -310,9 +310,11 @@ module keymgr_reg_top (
   logic fault_status_regfile_intg_qs;
   logic fault_status_shadow_qs;
   logic fault_status_ctrl_fsm_intg_qs;
+  logic fault_status_ctrl_fsm_chk_qs;
   logic fault_status_ctrl_fsm_cnt_qs;
   logic fault_status_reseed_cnt_qs;
   logic fault_status_side_ctrl_fsm_qs;
+  logic fault_status_side_ctrl_sel_qs;
 
   // Register instances
   // R[intr_state]: V(False)
@@ -2292,7 +2294,32 @@ module keymgr_reg_top (
     .qs     (fault_status_ctrl_fsm_intg_qs)
   );
 
-  //   F[ctrl_fsm_cnt]: 8:8
+  //   F[ctrl_fsm_chk]: 8:8
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0)
+  ) u_fault_status_ctrl_fsm_chk (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (hw2reg.fault_status.ctrl_fsm_chk.de),
+    .d      (hw2reg.fault_status.ctrl_fsm_chk.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.fault_status.ctrl_fsm_chk.q),
+
+    // to register interface (read)
+    .qs     (fault_status_ctrl_fsm_chk_qs)
+  );
+
+  //   F[ctrl_fsm_cnt]: 9:9
   prim_subreg #(
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRO),
@@ -2317,7 +2344,7 @@ module keymgr_reg_top (
     .qs     (fault_status_ctrl_fsm_cnt_qs)
   );
 
-  //   F[reseed_cnt]: 9:9
+  //   F[reseed_cnt]: 10:10
   prim_subreg #(
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRO),
@@ -2342,7 +2369,7 @@ module keymgr_reg_top (
     .qs     (fault_status_reseed_cnt_qs)
   );
 
-  //   F[side_ctrl_fsm]: 10:10
+  //   F[side_ctrl_fsm]: 11:11
   prim_subreg #(
     .DW      (1),
     .SwAccess(prim_subreg_pkg::SwAccessRO),
@@ -2367,6 +2394,31 @@ module keymgr_reg_top (
     .qs     (fault_status_side_ctrl_fsm_qs)
   );
 
+  //   F[side_ctrl_sel]: 12:12
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0)
+  ) u_fault_status_side_ctrl_sel (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (hw2reg.fault_status.side_ctrl_sel.de),
+    .d      (hw2reg.fault_status.side_ctrl_sel.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.fault_status.side_ctrl_sel.q),
+
+    // to register interface (read)
+    .qs     (fault_status_side_ctrl_sel_qs)
+  );
+
 
 
   logic [61:0] addr_hit;
@@ -2961,9 +3013,11 @@ module keymgr_reg_top (
         reg_rdata_next[5] = fault_status_regfile_intg_qs;
         reg_rdata_next[6] = fault_status_shadow_qs;
         reg_rdata_next[7] = fault_status_ctrl_fsm_intg_qs;
-        reg_rdata_next[8] = fault_status_ctrl_fsm_cnt_qs;
-        reg_rdata_next[9] = fault_status_reseed_cnt_qs;
-        reg_rdata_next[10] = fault_status_side_ctrl_fsm_qs;
+        reg_rdata_next[8] = fault_status_ctrl_fsm_chk_qs;
+        reg_rdata_next[9] = fault_status_ctrl_fsm_cnt_qs;
+        reg_rdata_next[10] = fault_status_reseed_cnt_qs;
+        reg_rdata_next[11] = fault_status_side_ctrl_fsm_qs;
+        reg_rdata_next[12] = fault_status_side_ctrl_sel_qs;
       end
 
       default: begin
diff --git a/hw/ip/keymgr/rtl/keymgr_sideload_key_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_sideload_key_ctrl.sv
index 3d3826e449106..acc143e2d1211 100644
--- a/hw/ip/keymgr/rtl/keymgr_sideload_key_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_sideload_key_ctrl.sv
@@ -23,6 +23,7 @@ module keymgr_sideload_key_ctrl import keymgr_pkg::*;(
   output hw_key_req_t aes_key_o,
   output hw_key_req_t kmac_key_o,
   output otbn_key_req_t otbn_key_o,
+  output logic sideload_sel_err_o,
   output logic fsm_err_o
 );
 
@@ -136,9 +137,9 @@ module keymgr_sideload_key_ctrl import keymgr_pkg::*;(
   end
 
   import prim_mubi_pkg::mubi4_test_true_strict;
-  prim_mubi_pkg::mubi4_t [2:0] hw_key_sel;
+  prim_mubi_pkg::mubi4_t [4:0] hw_key_sel;
   prim_mubi4_sync #(
-    .NumCopies(3),
+    .NumCopies(5),
     .AsyncOn(0)
   ) u_mubi_buf (
     .clk_i('0),
@@ -148,9 +149,9 @@ module keymgr_sideload_key_ctrl import keymgr_pkg::*;(
   );
 
   logic aes_sel, kmac_sel, otbn_sel;
-  assign aes_sel  = dest_sel_i == Aes  & mubi4_test_true_strict(hw_key_sel[0]);
-  assign kmac_sel = dest_sel_i == Kmac & mubi4_test_true_strict(hw_key_sel[1]);
-  assign otbn_sel = dest_sel_i == Otbn & mubi4_test_true_strict(hw_key_sel[2]);
+  assign aes_sel  = (dest_sel_i == Aes) & mubi4_test_true_strict(hw_key_sel[0]);
+  assign kmac_sel = (dest_sel_i == Kmac) & mubi4_test_true_strict(hw_key_sel[1]);
+  assign otbn_sel = (dest_sel_i == Otbn) & mubi4_test_true_strict(hw_key_sel[2]);
 
   keymgr_sideload_key u_aes_key (
     .clk_i,
@@ -194,6 +195,37 @@ module keymgr_sideload_key_ctrl import keymgr_pkg::*;(
     .key_o(kmac_sideload_key.key)
   );
 
+  // a sideload slot can only be selected if the original destination
+  // is also set.
+  // If the two values do not agree, (1/0 and 0/1), trigger an error.
+  logic [2:0] sideload_sel;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      sideload_sel <= '0;
+    end else if ((data_valid_i || data_en_i) && mubi4_test_true_strict(hw_key_sel[3])) begin
+      sideload_sel <= {otbn_sel, kmac_sel, aes_sel};
+    end
+  end
+
+  keymgr_key_dest_e cfg;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      cfg <= None;
+    end else if ((data_valid_i || data_en_i) && mubi4_test_true_strict(hw_key_sel[4])) begin
+      cfg <= dest_sel_i;
+    end
+  end
+
+  // when data valid pulse is seen, capture both the original input and the eventual select.
+  // The two should always match
+  logic [2:0] dest_sel;
+  assign dest_sel[0] = cfg == Aes;
+  assign dest_sel[1] = cfg == Kmac;
+  assign dest_sel[2] = cfg == Otbn;
+
+  // SEC_CM: SIDE_LOAD_SEL.CTRL.CONSISTENCY
+  assign sideload_sel_err_o = |(sideload_sel ^ dest_sel);
+
   // when directed by keymgr_ctrl, switch over to internal key and feed to kmac
   assign kmac_key_o = key_i.valid ? key_i : kmac_sideload_key;
 

PATCH_EOF
