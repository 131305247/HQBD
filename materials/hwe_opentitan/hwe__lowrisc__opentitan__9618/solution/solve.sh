#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/dv/sv/alert_esc_agent/alert_receiver_driver.sv b/hw/dv/sv/alert_esc_agent/alert_receiver_driver.sv
index 38b227110379a..315eab2840fdf 100644
--- a/hw/dv/sv/alert_esc_agent/alert_receiver_driver.sv
+++ b/hw/dv/sv/alert_esc_agent/alert_receiver_driver.sv
@@ -187,12 +187,10 @@ class alert_receiver_driver extends alert_esc_base_driver;
     `DV_SPINWAIT_EXIT(
         // Drive alert init signal integrity error handshake.
         repeat ($urandom_range(1, 10)) @(cfg.vif.receiver_cb);
-        cfg.vif.alert_rx_int.ping_n <= 1'b0;
-        wait (cfg.vif.receiver_cb.alert_tx.alert_p == cfg.vif.receiver_cb.alert_tx.alert_n);
         cfg.vif.alert_rx_int.ack_n <= 1'b0;
+        wait (cfg.vif.receiver_cb.alert_tx.alert_p == cfg.vif.receiver_cb.alert_tx.alert_n);
         repeat ($urandom_range(1, 10)) @(cfg.vif.receiver_cb);
         cfg.vif.alert_rx_int.ack_n  <= 1'b1;
-        cfg.vif.alert_rx_int.ping_n <= 1'b1;
         wait (cfg.vif.receiver_cb.alert_tx.alert_p != cfg.vif.receiver_cb.alert_tx.alert_n);
         under_reset = 0;,
         @(negedge cfg.vif.rst_n);)
diff --git a/hw/dv/sv/alert_esc_agent/alert_sender_driver.sv b/hw/dv/sv/alert_esc_agent/alert_sender_driver.sv
index c723b358408bc..4a10bb10b6774 100644
--- a/hw/dv/sv/alert_esc_agent/alert_sender_driver.sv
+++ b/hw/dv/sv/alert_esc_agent/alert_sender_driver.sv
@@ -242,9 +242,9 @@ class alert_sender_driver extends alert_esc_base_driver;
     fork begin
       fork
         begin
-          wait (cfg.vif.alert_rx.ping_p == cfg.vif.alert_rx.ping_n);
+          wait (cfg.vif.alert_rx.ack_p == cfg.vif.alert_rx.ack_n);
           cfg.vif.alert_tx_int.alert_n <= 1'b0;
-          wait (cfg.vif.alert_rx.ping_p != cfg.vif.alert_rx.ping_n);
+          wait (cfg.vif.alert_rx.ack_p != cfg.vif.alert_rx.ack_n);
           cfg.vif.alert_tx_int.alert_n <= 1'b1;
           under_reset = 0;
         end
diff --git a/hw/ip/prim/rtl/prim_alert_receiver.sv b/hw/ip/prim/rtl/prim_alert_receiver.sv
index b4f7f7fb40b76..5c1330ba85dfc 100644
--- a/hw/ip/prim/rtl/prim_alert_receiver.sv
+++ b/hw/ip/prim/rtl/prim_alert_receiver.sv
@@ -101,14 +101,14 @@ module prim_alert_receiver
 
   // signal ping request upon positive transition on ping_req_i
   // signalling is performed by a level change event on the diff output
-  assign ping_req_d  = ping_req_i;
+  assign ping_req_d  = ping_req_i && !(state_q inside {InitReq, InitAckWait});
   assign ping_rise   = ping_req_i && !ping_req_q;
   assign ping_tog_pd = (send_init) ? 1'b0         :
                        (ping_rise) ? ~ping_tog_pq : ping_tog_pq;
 
   // in-band reset is performed by sending out an integrity error on purpose.
-  assign ack_dn      = (send_init) ? ack_pd      : ~ack_pd;
-  assign ping_tog_dn = (send_init) ? ping_tog_pd : ~ping_tog_pd;
+  assign ack_dn      = (send_init) ? ack_pd : ~ack_pd;
+  assign ping_tog_dn = ~ping_tog_pd;
 
   // This prevents further tool optimizations of the differential signal.
   prim_sec_anchor_flop #(
@@ -270,7 +270,7 @@ module prim_alert_receiver
   // check encoding of outgoing diffpairs. note that during init, the outgoing diffpairs are
   // supposed to be incorrectly encoded on purpose.
   // shift sequence two cycles to the right to avoid reset effects.
-  `ASSERT(PingDiffOk_A, ##2 $past(send_init) ^ alert_rx_o.ping_p ^ alert_rx_o.ping_n)
+  `ASSERT(PingDiffOk_A, alert_rx_o.ping_p ^ alert_rx_o.ping_n)
   `ASSERT(AckDiffOk_A, ##2 $past(send_init) ^ alert_rx_o.ack_p ^ alert_rx_o.ack_n)
   `ASSERT(InitReq_A, mubi4_test_true_strict(init_trig_i) &&
           !(state_q inside {InitReq, InitAckWait}) |=> send_init)

PATCH_EOF
