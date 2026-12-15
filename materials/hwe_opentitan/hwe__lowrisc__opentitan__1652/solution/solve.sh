#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/prim/rtl/prim_esc_sender.sv b/hw/ip/prim/rtl/prim_esc_sender.sv
index 16107e6dc43da..82f1e56ab3f3d 100644
--- a/hw/ip/prim/rtl/prim_esc_sender.sv
+++ b/hw/ip/prim/rtl/prim_esc_sender.sv
@@ -70,7 +70,7 @@ module prim_esc_sender import prim_pkg::*; (
 
   // ping enable is 1 cycle pulse
   // escalation pulse is always longer than 2 cycles
-  assign esc_tx_o.esc_p = esc_en_i | esc_en_q | ( ping_en_d & ~ping_en_q);
+  assign esc_tx_o.esc_p = esc_en_i | esc_en_q | (ping_en_d & ~ping_en_q);
   assign esc_tx_o.esc_n = ~esc_tx_o.esc_p;
 
   //////////////
@@ -105,7 +105,7 @@ module prim_esc_sender import prim_pkg::*; (
       // check whether response is 0
       CheckEscRespLo: begin
         state_d      = CheckEscRespHi;
-        if (!esc_en_i || resp) begin
+        if (!esc_tx_o.esc_p || resp) begin
           state_d = Idle;
           integ_fail_o = sigint_detected | resp;
         end
@@ -113,7 +113,7 @@ module prim_esc_sender import prim_pkg::*; (
       // check whether response is 1
       CheckEscRespHi: begin
         state_d = CheckEscRespLo;
-        if (!esc_en_i || !resp) begin
+        if (!esc_tx_o.esc_p || !resp) begin
           state_d = Idle;
           integ_fail_o = sigint_detected | ~resp;
         end
@@ -229,6 +229,17 @@ module prim_esc_sender import prim_pkg::*; (
       (state_q == Idle && resp))
   // unexpected response
   `ASSERT(SigIntCheck3_A, state_q == Idle && resp |-> integ_fail_o)
+  // signal_int_backward_check
+  `ASSERT(SigIntBackCheck_A, integ_fail_o |-> (esc_rx_i.resp_p == esc_rx_i.resp_n) ||
+      (esc_rx_i.resp_p && !(state_q == CheckEscRespHi)) ||
+      (!esc_rx_i.resp_p && !(state_q == CheckEscRespLo)))
+  // state machine CheckEscRespLo and Hi as they are ideal resp signals
+  `ASSERT(StateEscRespHiCheck_A, state_q == CheckEscRespLo && esc_tx_o.esc_p && !integ_fail_o |=>
+      state_q == CheckEscRespHi)
+  `ASSERT(StateEscRespLoCheck_A, state_q == CheckEscRespHi && esc_tx_o.esc_p && !integ_fail_o |=>
+      state_q == CheckEscRespLo)
+  `ASSERT(StateEscRespHiBackCheck_A, state_q == CheckEscRespHi |-> $past(esc_tx_o.esc_p))
+  `ASSERT(StateEscRespLoBackCheck_A, state_q == CheckEscRespLo |-> $past(esc_tx_o.esc_p))
   // check that escalation signal is at least 2 cycles high
   `ASSERT(EscCheck_A, esc_en_i |-> esc_tx_o.esc_p [*2] )
   // escalation / ping collision

PATCH_EOF
