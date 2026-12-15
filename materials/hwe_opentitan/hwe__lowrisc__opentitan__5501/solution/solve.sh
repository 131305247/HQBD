#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/otp_ctrl/rtl/otp_ctrl_lfsr_timer.sv b/hw/ip/otp_ctrl/rtl/otp_ctrl_lfsr_timer.sv
index 79707296e07cf..1b57725110514 100644
--- a/hw/ip/otp_ctrl/rtl/otp_ctrl_lfsr_timer.sv
+++ b/hw/ip/otp_ctrl/rtl/otp_ctrl_lfsr_timer.sv
@@ -208,7 +208,7 @@ module otp_ctrl_lfsr_timer
     set_all_cnsty_reqs = '0;
 
     // Status signals going to CSRs and error logic.
-    chk_timeout_d = 1'b0;
+    chk_timeout_d = chk_timeout_q;
     chk_pending_o = cnsty_chk_trig_q || integ_chk_trig_q;
     fsm_err_o = 1'b0;
 
@@ -283,6 +283,9 @@ module otp_ctrl_lfsr_timer
       ///////////////////////////////////////////////////////////////////
       // Terminal error state. This raises an alert.
       ErrorSt: begin
+        // Continuously clear pending checks.
+        clr_integ_chk_trig = 1'b1;
+        clr_cnsty_chk_trig = 1'b1;
         if (!chk_timeout_q) begin
           fsm_err_o = 1'b1;
         end
diff --git a/hw/ip/otp_ctrl/rtl/otp_ctrl_part_buf.sv b/hw/ip/otp_ctrl/rtl/otp_ctrl_part_buf.sv
index e131c4fc08b8b..da2b2966c5546 100644
--- a/hw/ip/otp_ctrl/rtl/otp_ctrl_part_buf.sv
+++ b/hw/ip/otp_ctrl/rtl/otp_ctrl_part_buf.sv
@@ -322,6 +322,8 @@ module otp_ctrl_part_buf
           if (!(otp_err_e'(otp_err_i) inside {NoError, MacroEccCorrError})) begin
             state_d = ErrorSt;
             error_d = otp_err_e'(otp_err_i);
+            // The check has finished and found an error.
+            cnsty_chk_ack_o = 1'b1;
           end else begin
             // Check whether we need to compare the digest or the full partition
             // contents here.
@@ -334,6 +336,8 @@ module otp_ctrl_part_buf
               end else begin
                 state_d = ErrorSt;
                 error_d = CheckFailError;
+                // The check has finished and found an error.
+                cnsty_chk_ack_o = 1'b1;
               end
             end else begin
               // Check whether the read data corresponds with the data buffered in regs.
@@ -352,6 +356,8 @@ module otp_ctrl_part_buf
               end else begin
                 state_d = ErrorSt;
                 error_d = CheckFailError;
+                // The check has finished and found an error.
+                cnsty_chk_ack_o = 1'b1;
               end
             end
             // Signal ECC soft errors, but do not go into terminal error state.
@@ -500,6 +506,8 @@ module otp_ctrl_part_buf
           end else begin
             state_d = ErrorSt;
             error_d = CheckFailError;
+            // The check has finished and found an error.
+            integ_chk_ack_o = 1'b1;
           end
         end
       end
@@ -512,6 +520,10 @@ module otp_ctrl_part_buf
         if (!error_q) begin
           error_d = FsmStateError;
         end
+        // If we are in error state, we cannot execute the checks anymore.
+        // Hence the acknowledgements are returned immediately.
+        cnsty_chk_ack_o = 1'b1;
+        integ_chk_ack_o = 1'b1;
       end
       ///////////////////////////////////////////////////////////////////
       // We should never get here. If we do (e.g. via a malicious

PATCH_EOF
