#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/lc_ctrl/data/lc_ctrl.hjson b/hw/ip/lc_ctrl/data/lc_ctrl.hjson
index d59ae76b2ab95..10ea01923ed17 100644
--- a/hw/ip/lc_ctrl/data/lc_ctrl.hjson
+++ b/hw/ip/lc_ctrl/data/lc_ctrl.hjson
@@ -394,7 +394,7 @@
           name: "OTP_ERROR"
           desc: '''
                 This bit is set to 1 if an error occurred during an OTP programming operation.
-                This error will move the life cycle state automatically to ESCALATE and raise a
+                This error will move the life cycle state automatically to POST_TRANSITION and raise a
                 fatal_prog_error alert.
                 '''
         }
@@ -403,7 +403,7 @@
           desc: '''
                 This bit is set to 1 if either the controller FSM state or the life cycle state is invalid or
                 has been corrupted as part of a tampering attempt. This error will move the life cycle state
-                automatically to ESCALATE and raise a fatal_state_error alert.
+                automatically to INVALID and raise a fatal_state_error alert.
                 '''
         }
         { bits: "8"
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
index 1863a6e7639a1..7e82f07bac52f 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
@@ -164,6 +164,7 @@ module lc_ctrl_fsm
     otp_prog_error_o      = 1'b0;
     flash_rma_error_o     = 1'b0;
     trans_success_o       = 1'b0;
+    state_invalid_error_o = 1'b0;
 
     // Status indication going to power manager.
     init_done_o = 1'b1;
@@ -395,14 +396,23 @@ module lc_ctrl_fsm
       ScrapSt,
       PostTransSt: ;
 
-      EscalateSt,
+
+      EscalateSt: begin
+        // During an escalation it is okay to de-assert token_hash_req without receivng ACK.
+        token_hash_req_chk_o = 1'b0;
+      end
+
       InvalidSt: begin
         // During an escalation it is okay to de-assert token_hash_req without receivng ACK.
         token_hash_req_chk_o = 1'b0;
+        state_invalid_error_o = 1'b1;
       end
       ///////////////////////////////////////////////////////////////////
       // Go to terminal error state if we get here.
-      default: fsm_state_d = InvalidSt;
+      default: begin
+        fsm_state_d = InvalidSt;
+        state_invalid_error_o = 1'b1;
+      end
       ///////////////////////////////////////////////////////////////////
     endcase
 
@@ -412,6 +422,7 @@ module lc_ctrl_fsm
     // with different error sources - need to reduce this to one bit here.
     if (|state_invalid_error) begin
       fsm_state_d = InvalidSt;
+      state_invalid_error_o = 1'b1;
     end else if (esc_scrap_state0_i || esc_scrap_state1_i) begin
       fsm_state_d = EscalateSt;
     end
@@ -519,9 +530,6 @@ module lc_ctrl_fsm
     .state_invalid_error_o (state_invalid_error)
   );
 
-  // Output logically reduced version.
-  assign state_invalid_error_o = |state_invalid_error;
-
   // LC transition checker logic and next state generation.
   lc_ctrl_state_transition u_lc_ctrl_state_transition (
     .lc_state_i            ( lc_state_q     ),

PATCH_EOF
