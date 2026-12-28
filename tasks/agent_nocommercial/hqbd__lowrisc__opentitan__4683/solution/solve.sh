#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index c1d94756c14cd..cecbd43a7d81e 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -261,7 +261,7 @@ module keymgr import keymgr_pkg::*; #(
   // Advance state operation input construction
   for (genvar i = KeyMgrStages; i < 2**StageWidth; i++) begin : gen_adv_matrix_fill
     assign adv_matrix[i] = {AdvLfsrCopies{lfsr[31:0]}};
-    assign adv_dvalid[i] = 1'b0;
+    assign adv_dvalid[i] = 1'b1;
   end
 
   // Advance to creator_root_key
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index 9cce5d973e09b..ca803b4584a6e 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -75,6 +75,7 @@ module keymgr_ctrl import keymgr_pkg::*;(
   logic [CntWidth-1:0] cnt;
   logic cnt_en;
   logic cnt_clr;
+  logic data_update;
   logic data_valid;
   logic op_accepted;
   logic invalid_op;
@@ -112,9 +113,11 @@ module keymgr_ctrl import keymgr_pkg::*;(
   assign sw_binding_unlock_o = adv_en_o & op_done_o & ~|error_o;
 
   // check incoming kmac data validity
-  // also check inputs used during compute
   assign data_valid = valid_data_chk(kmac_data_i[0]) & valid_data_chk(kmac_data_i[1])
-    & !kmac_input_invalid_i & !kmac_op_err;
+    & !kmac_op_err;
+
+  // only update data if input is valid and returning data is valid
+  assign data_update = data_valid & !kmac_input_invalid_i;
 
   // Unlike the key state, the working state can be safely reset.
   always_ff @(posedge clk_i or negedge rst_ni) begin
@@ -267,7 +270,7 @@ module keymgr_ctrl import keymgr_pkg::*;(
           key_state_d = kmac_data_i;
           state_d = StCtrlDisabled;
         end else if (op_done_o && advance_sel) begin
-          key_state_d = data_valid ? kmac_data_i : key_state_q;
+          key_state_d = data_update ? kmac_data_i : key_state_q;
           state_d = StCtrlCreatorRootKey;
         end else if (op_done_o) begin
           invalid_op = 1'b1;
@@ -292,7 +295,7 @@ module keymgr_ctrl import keymgr_pkg::*;(
           key_state_d = kmac_data_i;
           state_d = StCtrlDisabled;
         end else if (op_done_o && advance_sel) begin
-          key_state_d = data_valid ? kmac_data_i : key_state_q;
+          key_state_d = data_update ? kmac_data_i : key_state_q;
           state_d = StCtrlOwnerIntKey;
         end
       end
@@ -315,7 +318,7 @@ module keymgr_ctrl import keymgr_pkg::*;(
           key_state_d = kmac_data_i;
           state_d = StCtrlDisabled;
         end else if (op_done_o && advance_sel) begin
-          key_state_d = data_valid ? kmac_data_i : key_state_q;
+          key_state_d = data_update ? kmac_data_i : key_state_q;
           state_d = StCtrlOwnerKey;
         end
       end
@@ -423,7 +426,7 @@ module keymgr_ctrl import keymgr_pkg::*;(
   // never update the sw / hw outputs when operation is complete
   // TODO: This is a critical single point of failure, need to think deeply about how to
   // enhance this.
-  assign data_valid_o = op_done_o & op_accepted & data_valid & gen_sel;
+  assign data_valid_o = op_done_o & op_accepted & data_update & gen_sel;
 
   // data errors are not relevant when operation was not accepted.
   assign error_o[ErrInvalidOp]  = invalid_op;
diff --git a/hw/ip/keymgr/rtl/keymgr_kmac_if.sv b/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
index 167d443ca3106..a38c9e6900475 100644
--- a/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
+++ b/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
@@ -92,6 +92,7 @@ module keymgr_kmac_if import keymgr_pkg::*;(
   logic cnt_clr, cnt_set, cnt_en;
   logic start;
   logic [3:0] inputs_invalid_d, inputs_invalid_q;
+  logic clr_err;
 
   data_state_e state_q, state_d;
 
@@ -138,6 +139,7 @@ module keymgr_kmac_if import keymgr_pkg::*;(
     state_d = state_q;
     rounds  = '0;
 
+    clr_err = '0;
     fsm_error_o = '0;
     kmac_error_o = '0;
 
@@ -206,6 +208,8 @@ module keymgr_kmac_if import keymgr_pkg::*;(
 
         // wait for control side to ack done by waiting start de-assertion
         if (!start) begin
+          done_o = 1'b0;
+          clr_err = 1'b1;
           state_d = StIdle;
         end
       end
@@ -232,7 +236,7 @@ module keymgr_kmac_if import keymgr_pkg::*;(
   always_comb begin
     inputs_invalid_d = inputs_invalid_q;
 
-    if (start && done_o) begin
+    if (clr_err) begin
       inputs_invalid_d = '0;
     end else if (valid) begin
       inputs_invalid_d[OpAdvance]  = adv_en_i & (inputs_invalid_i[OpAdvance] |

PATCH_EOF
