#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index 264d5ecc2d232..c91ce3f1aed06 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -153,11 +153,16 @@ module keymgr import keymgr_pkg::*; #(
   assign hw2reg.working_state.de = 1'b1;
 
   // key manager registers cannot be changed once an operation starts
+  logic op_set;
+  logic init_set;
+  assign op_set = reg2hw.control.start.q & op_done;
+  assign init_set = reg2hw.control.init.q & init_done;
+
   keymgr_cfg_en u_cfgen (
     .clk_i,
     .rst_ni,
     .en_i(lc_i.keymgr_en),
-    .set_i(op_done | init_done),
+    .set_i(op_set | init_set),
     .clr_i(reg2hw.control.start.q | reg2hw.control.init.q),
     .out_o(hw2reg.cfgen.d)
   );
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index 6cdf52e2a4ab3..0973ae926fdbf 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -148,13 +148,14 @@ module keymgr_ctrl import keymgr_pkg::*;(
     prng_en_o = 1'b0;
 
     op_done_o = 1'b0;
-    init_done_o = 1'b0;
+    init_done_o = 1'b1;
     wipe_key_o = 1'b0;
 
     unique case (state_q)
       // This state does not accept any command. Issuing any command
       // will cause an immediate error
       StReset: begin
+        init_done_o = 1'b0;
         // in reset state, don't enable entropy yet, since there are no users.
         // long term, this should be replaced by a req/ack with csrng
         prng_en_o = 1'b0;
@@ -174,6 +175,7 @@ module keymgr_ctrl import keymgr_pkg::*;(
 
       // This state does not accept any command.
       StRandom: begin
+        init_done_o = 1'b0;
         prng_en_o = 1'b1;
 
         // populate both shares with the same entropy
diff --git a/hw/ip/keymgr/rtl/keymgr_kmac_if.sv b/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
index 922a3df0f9b5f..414388a4b6a51 100644
--- a/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
+++ b/hw/ip/keymgr/rtl/keymgr_kmac_if.sv
@@ -246,7 +246,8 @@ module keymgr_kmac_if import keymgr_pkg::*;(
     end
   end
 
-  assign inputs_invalid_o = |inputs_invalid_q;
+  // immediately assert errors
+  assign inputs_invalid_o = |inputs_invalid_d;
 
   // The count is maintained as a downcount
   // so a subtract is necessary to send the right byte

PATCH_EOF
