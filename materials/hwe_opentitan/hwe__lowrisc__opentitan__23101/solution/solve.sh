#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index 61150df22862f..7cf3a45ce8cd7 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -188,6 +188,7 @@ module keymgr
   logic [LfsrWidth-1:0] seed;
   logic reseed_req;
   logic reseed_ack;
+  logic reseed_done;
   logic reseed_cnt_err;
 
   keymgr_reseed_ctrl u_reseed_ctrl (
@@ -197,6 +198,7 @@ module keymgr
     .rst_edn_ni,
     .reseed_req_i(reseed_req),
     .reseed_ack_o(reseed_ack),
+    .reseed_done_o(reseed_done),
     .reseed_interval_i(reg2hw.reseed_interval_shadowed.q),
     .edn_o,
     .edn_i,
@@ -288,6 +290,7 @@ module keymgr
     .sideload_fsm_err_i(sideload_fsm_err),
     .prng_reseed_req_o(reseed_req),
     .prng_reseed_ack_i(reseed_ack),
+    .prng_reseed_done_i(reseed_done),
     .prng_en_o(ctrl_lfsr_en),
     .entropy_i(ctrl_rand),
     .op_i(keymgr_ops_e'(reg2hw.control_shadowed.operation.q)),
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index 5173f20b61564..10d4e42fd5e33 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -66,6 +66,7 @@ module keymgr_ctrl
 
   // prng control interface
   input [Shares-1:0][RandWidth-1:0] entropy_i,
+  input prng_reseed_done_i,
   input prng_reseed_ack_i,
   output logic prng_reseed_req_o,
   output logic prng_en_o
@@ -234,7 +235,24 @@ module keymgr_ctrl
   //  interaction between main fsm and prng
   ///////////////////////////
 
-  assign prng_en_o = random_req | disabled | invalid | wipe_req;
+  // Upon entering StCtrlDisabled or StCtrlInvalid, the PRNG is kept advancing until it has been
+  // reseeded twice (through the reseeding mechansism inside keymgr_reseed_ctrl.sv).
+  logic [1:0] prng_en_dis_inv_d, prng_en_dis_inv_q;
+  logic prng_en_dis_inv_set;
+
+  assign prng_en_dis_inv_d =
+      prng_en_dis_inv_set ? 2'b11 :
+      prng_reseed_done_i  ? {1'b0, prng_en_dis_inv_q[1]} : prng_en_dis_inv_q;
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      prng_en_dis_inv_q <= '0;
+    end else begin
+      prng_en_dis_inv_q <= prng_en_dis_inv_d;
+    end
+  end
+
+  assign prng_en_o = random_req | wipe_req | prng_en_dis_inv_q[0];
 
   //////////////////////////
   // Main Control FSM
@@ -456,7 +474,10 @@ module keymgr_ctrl
     // indication that state is invalid
     invalid = 1'b0;
 
-    // enable prng toggling
+    // Don't request final PRNG updating and reseeding.
+    prng_en_dis_inv_set = 1'b0;
+
+    // Request PRNG reseeding.
     prng_reseed_req_o = 1'b0;
 
     // initialization complete
@@ -535,6 +556,7 @@ module keymgr_ctrl
           state_d = StCtrlWipe;
         end else if (dis_state) begin
           state_d = StCtrlDisabled;
+          prng_en_dis_inv_set = 1'b1;
         end else if (adv_state) begin
           state_d = StCtrlCreatorRootKey;
         end
@@ -554,6 +576,7 @@ module keymgr_ctrl
           state_d = StCtrlWipe;
         end else if (dis_state) begin
           state_d = StCtrlDisabled;
+          prng_en_dis_inv_set = 1'b1;
         end else if (adv_state) begin
           state_d = StCtrlOwnerIntKey;
         end
@@ -573,6 +596,7 @@ module keymgr_ctrl
           state_d = StCtrlWipe;
         end else if (dis_state) begin
           state_d = StCtrlDisabled;
+          prng_en_dis_inv_set = 1'b1;
         end else if (adv_state) begin
           state_d = StCtrlOwnerKey;
         end
@@ -592,6 +616,7 @@ module keymgr_ctrl
           state_d = StCtrlWipe;
         end else if (adv_state || dis_state) begin
           state_d = StCtrlDisabled;
+          prng_en_dis_inv_set = 1'b1;
         end
       end
 
@@ -614,6 +639,7 @@ module keymgr_ctrl
         //    begin with (op_start_i == 0), in this case, don't wait and immediately transition
         if (!op_start_i) begin
           state_d = StCtrlInvalid;
+          prng_en_dis_inv_set = 1'b1;
         end
       end
 
diff --git a/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv
index 1d7c56522d110..5cb51ef2b5998 100644
--- a/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv
@@ -16,6 +16,7 @@ module keymgr_reseed_ctrl import keymgr_pkg::*; (
   // interface to keymgr_ctrl
   input reseed_req_i,
   output logic reseed_ack_o,
+  output logic reseed_done_o,
 
   // interface to software
   input [15:0] reseed_interval_i,
@@ -57,6 +58,7 @@ module keymgr_reseed_ctrl import keymgr_pkg::*; (
 
   assign seed_en_o = edn_ack;
   assign reseed_ack_o = reseed_req_i & edn_ack;
+  assign reseed_done_o = edn_done;
 
   prim_edn_req #(
     .OutWidth(LfsrWidth)
diff --git a/hw/ip/keymgr_dpe/rtl/keymgr_dpe.sv b/hw/ip/keymgr_dpe/rtl/keymgr_dpe.sv
index ecbc767ec979c..9a31f6a550069 100644
--- a/hw/ip/keymgr_dpe/rtl/keymgr_dpe.sv
+++ b/hw/ip/keymgr_dpe/rtl/keymgr_dpe.sv
@@ -179,6 +179,7 @@ module keymgr_dpe
   logic [LfsrWidth-1:0] seed;
   logic reseed_req;
   logic reseed_ack;
+  logic reseed_done;
   logic reseed_cnt_err;
 
   keymgr_reseed_ctrl u_reseed_ctrl (
@@ -188,6 +189,7 @@ module keymgr_dpe
     .rst_edn_ni,
     .reseed_req_i(reseed_req),
     .reseed_ack_o(reseed_ack),
+    .reseed_done_o(reseed_done),
     .reseed_interval_i(reg2hw.reseed_interval_shadowed.q),
     .edn_o,
     .edn_i,
@@ -292,6 +294,7 @@ module keymgr_dpe
     .sideload_fsm_err_i(sideload_fsm_err),
     .prng_reseed_req_o(reseed_req),
     .prng_reseed_ack_i(reseed_ack),
+    .prng_reseed_done_i(reseed_done),
     .prng_en_o(ctrl_lfsr_en),
     .entropy_i(ctrl_rand),
     .op_i(keymgr_dpe_ops_e'(reg2hw.control_shadowed.operation.q)),
diff --git a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv
index 8d045cdb4a801..e41bc72d67447 100644
--- a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv
+++ b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv
@@ -78,6 +78,7 @@ module keymgr_dpe_ctrl
 
   // prng control interface
   input [Shares-1:0][RandWidth-1:0] entropy_i,
+  input prng_reseed_done_i,
   input prng_reseed_ack_i,
   output logic prng_reseed_req_o,
   output logic prng_en_o
@@ -210,7 +211,24 @@ module keymgr_dpe_ctrl
   //  interaction between main fsm and prng
   ///////////////////////////
 
-  assign prng_en_o = random_req | fsm_at_disabled | fsm_at_invalid | wipe_req;
+  // Upon entering StCtrlDisabled or StCtrlInvalid, the PRNG is kept advancing until it has been
+  // reseeded twice (through the reseeding mechansism inside keymgr_reseed_ctrl.sv).
+  logic [1:0] prng_en_dis_inv_d, prng_en_dis_inv_q;
+  logic prng_en_dis_inv_set;
+
+  assign prng_en_dis_inv_d =
+      prng_en_dis_inv_set ? 2'b11 :
+      prng_reseed_done_i  ? {1'b0, prng_en_dis_inv_q[1]} : prng_en_dis_inv_q;
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      prng_en_dis_inv_q <= '0;
+    end else begin
+      prng_en_dis_inv_q <= prng_en_dis_inv_d;
+    end
+  end
+
+  assign prng_en_o = random_req | wipe_req | prng_en_dis_inv_q[0];
 
   //////////////////////////
   // Main Control FSM
@@ -411,7 +429,10 @@ module keymgr_dpe_ctrl
     // invalid operation issued
     invalid_op = 1'b0;
 
-    // enable prng toggling
+    // Don't request final PRNG updating and reseeding.
+    prng_en_dis_inv_set = 1'b0;
+
+    // Request PRNG reseeding.
     prng_reseed_req_o = 1'b0;
 
     // signal the cycle that loads UDS
@@ -431,6 +452,7 @@ module keymgr_dpe_ctrl
         // if there was a structural fault before anything then move to invalid directly
         if (inv_state) begin
           state_d = StCtrlDpeInvalid;
+          prng_en_dis_inv_set = 1'b1;
         end else if (advance_cmd) begin
           state_d = StCtrlDpeEntropyReseed;
         end
@@ -445,6 +467,7 @@ module keymgr_dpe_ctrl
         invalid_op = ~en_i;
         if (!en_i) begin
           state_d = StCtrlDpeInvalid;
+          prng_en_dis_inv_set = 1'b1;
         end else if (prng_reseed_ack_i) begin
           state_d = StCtrlDpeRandom;
         end
@@ -462,6 +485,7 @@ module keymgr_dpe_ctrl
         invalid_op = ~en_i;
         if (!en_i) begin
           state_d = StCtrlDpeInvalid;
+          prng_en_dis_inv_set = 1'b1;
         end else if (int'(cnt) == EntropyRounds - 1) begin
           random_ack = 1'b1;
           state_d = StCtrlDpeRootKey;
@@ -479,6 +503,7 @@ module keymgr_dpe_ctrl
         // Since we did not store the root key, we do not have to wipe it.
         if (!en_i | inv_state | ~root_key_i.valid) begin
           state_d = StCtrlDpeInvalid;
+          prng_en_dis_inv_set = 1'b1;
         end else begin
           state_d = StCtrlDpeAvailable;
         end
@@ -515,11 +540,13 @@ module keymgr_dpe_ctrl
         invalid_op = op_start_i;
 
         state_d = StCtrlDpeInvalid;
+        prng_en_dis_inv_set = 1'b1;
       end
 
       StCtrlDpeDisabling: begin
         op_req = op_start_i;
         state_d = StCtrlDpeDisabled;
+        prng_en_dis_inv_set = 1'b1;
       end
 
       // TODO(#384): Revisit allowing transactions during Disabled and Invalid.

PATCH_EOF
