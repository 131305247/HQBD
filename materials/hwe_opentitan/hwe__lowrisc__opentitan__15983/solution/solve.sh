#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv b/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
index e680c06c44bda..b79494d51ca12 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
@@ -193,7 +193,7 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
       strap_sampled <= 1'b0;
-    end else if (&rst_lc_req_q || &rst_sys_req_q) begin
+    end else if (&rst_sys_req_q) begin
       strap_sampled <= 1'b0;
     end else if (strap_o) begin
       strap_sampled <= 1'b1;
@@ -348,6 +348,11 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
         end
       end
 
+      FastPwrStateStrap: begin
+        strap_o = ~strap_sampled;
+        state_d =  FastPwrStateRomCheck;
+      end
+
       FastPwrStateRomCheck: begin
         // zero outgoing low power indication
         low_power_d = '0;
@@ -358,11 +363,6 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
         end
       end
 
-      FastPwrStateStrap: begin
-        strap_o = ~strap_sampled;
-        state_d =  FastPwrStateRomCheck;
-      end
-
       FastPwrStateActive: begin
         // only in active state, allow processor to execute
         fetch_en_d = lc_ctrl_pkg::On;

PATCH_EOF
