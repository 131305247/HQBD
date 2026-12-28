#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/entropy_src/data/entropy_src.hjson b/hw/ip/entropy_src/data/entropy_src.hjson
index d8f129ff3f541..cfbccde2b0de3 100644
--- a/hw/ip/entropy_src/data/entropy_src.hjson
+++ b/hw/ip/entropy_src/data/entropy_src.hjson
@@ -872,7 +872,7 @@
       hwaccess: "hro",
       regwen:   "REGWEN",
       fields: [
-        { bits: "31:0",
+        { bits: "15:0",
           name: "ALERT_THRESHOLD",
           desc: '''This is the threshold size that will signal an alert when
                    value is reached. A value of zero will disable alerts.
@@ -880,6 +880,12 @@
                 '''
           resval: "0x0002"
         }
+        { bits: "31:16",
+          name: "ALERT_THRESHOLD_INV",
+          desc: '''This should be set to the value above, but inverted.
+                '''
+          resval: "0xfffd"
+        }
       ]
     },
     { name:     "ALERT_SUMMARY_FAIL_COUNTS",
@@ -888,7 +894,7 @@
       hwaccess: "hwo",
       hqbdxt: "true",
       fields: [
-        { bits: "31:0",
+        { bits: "15:0",
           name: "ANY_FAIL_COUNT",
           desc: '''This field will hold a running count of
                    the total alert count, which is a sum of all of the other
diff --git a/hw/ip/entropy_src/rtl/entropy_src_core.sv b/hw/ip/entropy_src/rtl/entropy_src_core.sv
index e97648c09deaf..0098c96c8094a 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_core.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_core.sv
@@ -136,8 +136,10 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic                   any_fail_pulse;
   logic                   main_stage_pop;
   logic                   bypass_stage_pop;
-  logic [FullRegWidth-1:0] any_fail_count;
-  logic [FullRegWidth-1:0] alert_threshold;
+  logic [HalfRegWidth-1:0] any_fail_count;
+  logic                    alert_threshold_fail;
+  logic [HalfRegWidth-1:0] alert_threshold;
+  logic [HalfRegWidth-1:0] alert_threshold_inv;
   logic                     recov_alert_event;
   logic [Clog2ObserveFifoDepth:0] observe_fifo_thresh;
   logic                     observe_fifo_thresh_met;
@@ -338,6 +340,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic                     es_ack_sm_err;
   logic                     es_main_sm_err_sum;
   logic                     es_main_sm_err;
+  logic                     es_main_sm_alert;
   logic                     es_main_sm_idle;
   logic [7:0]               es_main_sm_state;
   logic                     fifo_write_err_sum;
@@ -374,6 +377,8 @@ module entropy_src_core import entropy_src_pkg::*; #(
   logic        ht_esbus_vld_dly2_q, ht_esbus_vld_dly2_d;
   logic        boot_bypass_q, boot_bypass_d;
   logic        ht_failed_q, ht_failed_d;
+  logic        ht_failed_pulse_q, ht_failed_pulse_d;
+  logic        ht_done_pulse_q, ht_done_pulse_d;
   logic [HalfRegWidth-1:0] window_cntr_q, window_cntr_d;
   logic                    sha3_msg_rdy_q, sha3_msg_rdy_d;
   logic                    sha3_err_q, sha3_err_d;
@@ -387,6 +392,8 @@ module entropy_src_core import entropy_src_pkg::*; #(
       lfsr_incr_dly_q       <= '0;
       boot_bypass_q         <= 1'b1;
       ht_failed_q           <= '0;
+      ht_failed_pulse_q     <= '0;
+      ht_done_pulse_q       <= '0;
       ht_esbus_dly_q        <= '0;
       ht_esbus_vld_dly_q    <= '0;
       ht_esbus_vld_dly2_q   <= '0;
@@ -401,6 +408,8 @@ module entropy_src_core import entropy_src_pkg::*; #(
       lfsr_incr_dly_q       <= lfsr_incr_dly_d;
       boot_bypass_q         <= boot_bypass_d;
       ht_failed_q           <= ht_failed_d;
+      ht_failed_pulse_q     <= ht_failed_pulse_d;
+      ht_done_pulse_q       <= ht_done_pulse_d;
       ht_esbus_dly_q        <= ht_esbus_dly_d;
       ht_esbus_vld_dly_q    <= ht_esbus_vld_dly_d;
       ht_esbus_vld_dly2_q   <= ht_esbus_vld_dly2_d;
@@ -834,7 +843,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (repcnt_fips_threshold_wr),
     .value_i             (repcnt_fips_threshold),
     .value_o             (repcnt_fips_threshold_oneway)
@@ -847,7 +856,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (repcnt_bypass_threshold_wr),
     .value_i             (repcnt_bypass_threshold),
     .value_o             (repcnt_bypass_threshold_oneway)
@@ -866,7 +875,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (repcnts_fips_threshold_wr),
     .value_i             (repcnts_fips_threshold),
     .value_o             (repcnts_fips_threshold_oneway)
@@ -879,7 +888,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (repcnts_bypass_threshold_wr),
     .value_i             (repcnts_bypass_threshold),
     .value_o             (repcnts_bypass_threshold_oneway)
@@ -899,7 +908,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (adaptp_hi_fips_threshold_wr),
     .value_i             (adaptp_hi_fips_threshold),
     .value_o             (adaptp_hi_fips_threshold_oneway)
@@ -912,7 +921,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (adaptp_hi_bypass_threshold_wr),
     .value_i             (adaptp_hi_bypass_threshold),
     .value_o             (adaptp_hi_bypass_threshold_oneway)
@@ -928,7 +937,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (adaptp_lo_fips_threshold_wr),
     .value_i             (adaptp_lo_fips_threshold),
     .value_o             (adaptp_lo_fips_threshold_oneway)
@@ -941,7 +950,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (adaptp_lo_bypass_threshold_wr),
     .value_i             (adaptp_lo_bypass_threshold),
     .value_o             (adaptp_lo_bypass_threshold_oneway)
@@ -961,7 +970,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (bucket_fips_threshold_wr),
     .value_i             (bucket_fips_threshold),
     .value_o             (bucket_fips_threshold_oneway)
@@ -974,7 +983,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (bucket_bypass_threshold_wr),
     .value_i             (bucket_bypass_threshold),
     .value_o             (bucket_bypass_threshold_oneway)
@@ -994,7 +1003,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (markov_hi_fips_threshold_wr),
     .value_i             (markov_hi_fips_threshold),
     .value_o             (markov_hi_fips_threshold_oneway)
@@ -1007,7 +1016,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (markov_hi_bypass_threshold_wr),
     .value_i             (markov_hi_bypass_threshold),
     .value_o             (markov_hi_bypass_threshold_oneway)
@@ -1023,7 +1032,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (markov_lo_fips_threshold_wr),
     .value_i             (markov_lo_fips_threshold),
     .value_o             (markov_lo_fips_threshold_oneway)
@@ -1036,7 +1045,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (markov_lo_bypass_threshold_wr),
     .value_i             (markov_lo_bypass_threshold),
     .value_o             (markov_lo_bypass_threshold_oneway)
@@ -1056,7 +1065,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (extht_hi_fips_threshold_wr),
     .value_i             (extht_hi_fips_threshold),
     .value_o             (extht_hi_fips_threshold_oneway)
@@ -1069,7 +1078,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (extht_hi_bypass_threshold_wr),
     .value_i             (extht_hi_bypass_threshold),
     .value_o             (extht_hi_bypass_threshold_oneway)
@@ -1086,7 +1095,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (extht_lo_fips_threshold_wr),
     .value_i             (extht_lo_fips_threshold),
     .value_o             (extht_lo_fips_threshold_oneway)
@@ -1099,7 +1108,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
     .clear_i             (1'b0),
-    .active_i            (!es_enable),
+    .active_i            (1'b1),
     .event_i             (extht_lo_bypass_threshold_wr),
     .value_i             (extht_lo_bypass_threshold),
     .value_o             (extht_lo_bypass_threshold_oneway)
@@ -1652,7 +1661,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
   assign alert_cntrs_clr = health_test_clr || rst_alert_cntr;
 
   entropy_src_cntr_reg #(
-    .RegWidth(FullRegWidth)
+    .RegWidth(HalfRegWidth)
   ) u_entropy_src_cntr_reg_any_alert_fails (
     .clk_i               (clk_i),
     .rst_ni              (rst_ni),
@@ -1673,19 +1682,30 @@ module entropy_src_core import entropy_src_pkg::*; #(
          markov_hi_fail_pulse ||markov_lo_fail_pulse ||
          extht_hi_fail_pulse || extht_lo_fail_pulse;
 
-
   assign ht_failed_d =
          (!es_enable) ? 1'b0 :
          sfifo_esfinal_push ? 1'b0 :
          (any_fail_pulse && health_test_done_pulse) ? 1'b1 :
          ht_failed_q;
 
+
+  // delay health pulse and fail pulse so that main_sm will
+  // get the correct threshold value comparisons
+  assign ht_done_pulse_d = health_test_done_pulse;
+  assign ht_failed_pulse_d = any_fail_pulse;
+
   assign hw2reg.alert_summary_fail_counts.d = any_fail_count;
 
   // signal an alert
-  assign alert_threshold = reg2hw.alert_threshold.q;
+  assign alert_threshold = reg2hw.alert_threshold.alert_threshold.q;
+  assign alert_threshold_inv = reg2hw.alert_threshold.alert_threshold_inv.q;
+
+  assign alert_threshold_fail =
+         ((any_fail_count >= ~alert_threshold_inv) && (~alert_threshold_inv != '0)) ||
+         (any_fail_count >= alert_threshold) && (alert_threshold != '0);
+
+  assign recov_alert_event = es_main_sm_alert;
 
-  assign recov_alert_event = (any_fail_count >= alert_threshold) && (alert_threshold != '0);
   assign recov_alert_o = recov_alert_event;
 
 
@@ -2022,8 +2042,9 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .clk_i                (clk_i),
     .rst_ni               (rst_ni),
     .enable_i             (es_enable),
-    .ht_done_pulse_i      (health_test_done_pulse),
-    .ht_fail_pulse_i      (any_fail_pulse),
+    .ht_done_pulse_i      (ht_done_pulse_q),
+    .ht_fail_pulse_i      (ht_failed_pulse_q),
+    .alert_thresh_fail_i  (alert_threshold_fail),
     .sfifo_esfinal_full_i (sfifo_esfinal_full),
     .rst_alert_cntr_o     (rst_alert_cntr),
     .bypass_mode_i        (es_bypass_mode),
@@ -2038,6 +2059,7 @@ module entropy_src_core import entropy_src_pkg::*; #(
     .sha3_done_o          (sha3_done),
     .cs_aes_halt_req_o    (cs_aes_halt_req),
     .cs_aes_halt_ack_i    (cs_aes_halt_i.cs_aes_halt_ack),
+    .main_sm_alert_o      (es_main_sm_alert),
     .main_sm_idle_o       (es_main_sm_idle),
     .main_sm_state_o      (es_main_sm_state),
     .main_sm_err_o        (es_main_sm_err)
diff --git a/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv b/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv
index 14f64a5cbf56f..52010fc3bcbc0 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_main_sm.sv
@@ -15,6 +15,7 @@ module entropy_src_main_sm #(
   input logic                   enable_i,
   input logic                   ht_done_pulse_i,
   input logic                   ht_fail_pulse_i,
+  input logic                   alert_thresh_fail_i,
   input logic                   sfifo_esfinal_full_i,
   output logic                  rst_alert_cntr_o,
   input logic                   bypass_mode_i,
@@ -29,44 +30,50 @@ module entropy_src_main_sm #(
   output logic                  sha3_done_o,
   output logic                  cs_aes_halt_req_o,
   input logic                   cs_aes_halt_ack_i,
+  output logic                  main_sm_alert_o,
   output logic                  main_sm_idle_o,
   output logic [StateWidth-1:0] main_sm_state_o,
   output logic                  main_sm_err_o
 );
-
 // Encoding generated with:
-// $ ./util/design/sparse-fsm-encode.py -d 3 -m 10 -n 8 \
-//      -s 1721366211 --language=sv
+// $ ./util/design/sparse-fsm-encode.py -d 3 -m 16 -n 8 \
+//      -s 4129751849 --language=sv
 //
 // Hamming distance histogram:
 //
 //  0: --
 //  1: --
 //  2: --
-//  3: ||||||||||| (24.44%)
-//  4: |||||||||||||||||||| (44.44%)
-//  5: |||||||||| (22.22%)
-//  6: ||| (6.67%)
-//  7: --
-//  8: | (2.22%)
+//  3: |||||||||||||||| (28.33%)
+//  4: |||||||||||||||||||| (35.00%)
+//  5: |||||||||||| (21.67%)
+//  6: |||||| (11.67%)
+//  7: | (3.33%)
+//  8: --
 //
 // Minimum Hamming distance: 3
-// Maximum Hamming distance: 8
-// Minimum Hamming weight: 2
-// Maximum Hamming weight: 5
+// Maximum Hamming distance: 7
+// Minimum Hamming weight: 1
+// Maximum Hamming weight: 6
 //
 
   typedef enum logic [StateWidth-1:0] {
-    Idle              = 8'b01110110, // idle
-    BootHTRunning     = 8'b01011011, // boot mode, wait for health test done pulse
-    BootPostHTChk     = 8'b00000111, // boot mode, wait for post health test packer not empty state
-    NormHTStart       = 8'b11100000, // normal mode, pulse the sha3 start input
-    NormHTRunning     = 8'b01001000, // normal mode, wait for health test done pulse
-    NormSha3CSReq     = 8'b10001001, // normal mode, request csrng arb to reduce power
-    NormSha3Process   = 8'b10010000, // normal mode, pulse the sha3 process input
-    NormSha3Valid     = 8'b01100011, // normal mode, wait for sha3 valid indication
-    NormSha3Done      = 8'b11001110, // normal mode, capture sha3 result, pulse done input
-    Error             = 8'b11010101  // illegal state reached and hang
+    Idle              = 8'b11000110, // idle
+    BootHTRunning     = 8'b10111001, // boot mode, wait for health test done pulse
+    BootPostHTChk     = 8'b10110110, // boot mode, wait for post health test packer not empty state
+    StartupHTStart    = 8'b10000101, // startup mode, pulse the sha3 start input
+    StartupPhase1     = 8'b01110100, // startup mode, look for first test pass/fail
+    StartupPass1      = 8'b00101110, // startup mode, look for first test pass/fail, done if pass
+    StartupFail1      = 8'b01000011, // startup mode, look for second fail, alert if fail
+    ContHTStart       = 8'b01011110, // continuous test mode, pulse the sha3 start input
+    ContHTRunning     = 8'b11110011, // continuous test mode, wait for health test done pulse
+    Sha3Prep          = 8'b10011111, // sha3 mode, request csrng arb to reduce power
+    Sha3Process       = 8'b11101000, // sha3 mode, pulse the sha3 process input
+    Sha3Valid         = 8'b10001010, // sha3 mode, wait for sha3 valid indication
+    Sha3Done          = 8'b00010000, // sha3 mode, capture sha3 result, pulse done input
+    Sha3Quiesce       = 8'b01101101, // sha3 mode, goto alert state or continuous check mode
+    AlertState        = 8'b01011001, // if some alert condition occurs, hang here until sw handles
+    Error             = 8'b00100001  // illegal state reached and hang
   } state_e;
 
   state_e state_d, state_q;
@@ -98,6 +105,7 @@ module entropy_src_main_sm #(
     sha3_process_o = 1'b0;
     sha3_done_o = 1'b0;
     cs_aes_halt_req_o = 1'b0;
+    main_sm_alert_o = 1'b0;
     main_sm_idle_o = 1'b0;
     main_sm_err_o = 1'b0;
     unique case (state_q)
@@ -107,7 +115,7 @@ module entropy_src_main_sm #(
           if (bypass_mode_i) begin
             state_d = BootHTRunning;
           end else begin
-            state_d = NormHTStart;
+            state_d = StartupHTStart;
           end
         end
       end
@@ -117,7 +125,11 @@ module entropy_src_main_sm #(
         end else begin
           if (ht_done_pulse_i) begin
             if (ht_fail_pulse_i) begin
-              state_d = Idle;
+              if (alert_thresh_fail_i) begin
+                state_d = AlertState;
+              end else begin
+                state_d = Idle;
+              end
             end else begin
               state_d = BootPostHTChk;
             end
@@ -133,44 +145,93 @@ module entropy_src_main_sm #(
             rst_alert_cntr_o = 1'b1;
             rst_bypass_mode_o = 1'b1;
             bypass_stage_pop_o = 1'b1;
-            state_d = Idle;
+            state_d = StartupHTStart;
+          end
+        end
+      end
+      StartupHTStart: begin
+        if (!enable_i || sfifo_esfinal_full_i) begin
+          state_d = Idle;
+        end else begin
+          sha3_start_o = 1'b1;
+          state_d = StartupPhase1;
+        end
+      end
+      StartupPhase1: begin
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          if (ht_done_pulse_i) begin
+            if (ht_fail_pulse_i) begin
+              state_d = StartupFail1;
+            end else begin
+              state_d = StartupPass1;
+            end
+          end
+        end
+      end
+      StartupPass1: begin
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          if (ht_done_pulse_i) begin
+            if (ht_fail_pulse_i) begin
+              state_d = StartupFail1;
+            end else begin
+              // Passed two consecutive tests
+              state_d = Sha3Prep;
+            end
           end
         end
       end
-      NormHTStart: begin
+      StartupFail1: begin
+        if (!enable_i) begin
+          state_d = Idle;
+        end else begin
+          if (ht_done_pulse_i) begin
+            if (ht_fail_pulse_i) begin
+              // Failed two consecutive tests
+              state_d = AlertState;
+            end else begin
+              state_d = StartupPass1;
+            end
+          end
+        end
+      end
+      ContHTStart: begin
         if (!enable_i || sfifo_esfinal_full_i) begin
           state_d = Idle;
         end else begin
           sha3_start_o = 1'b1;
-          state_d = NormHTRunning;
+          state_d = ContHTRunning;
         end
       end
-      NormHTRunning: begin
+      ContHTRunning: begin
         // pass or fail of HT is the same path
         if (ht_done_pulse_i || !enable_i) begin
-          state_d = NormSha3CSReq;
+          state_d = Sha3Prep;
         end
       end
-      NormSha3CSReq: begin
+      Sha3Prep: begin
         // for normal or halt cases, always prevent a power spike
         cs_aes_halt_req_o = 1'b1;
         if (cs_aes_halt_ack_i) begin
-          state_d = NormSha3Process;
+          state_d = Sha3Process;
         end
       end
-      NormSha3Process: begin
+      Sha3Process: begin
         cs_aes_halt_req_o = 1'b1;
         rst_alert_cntr_o = 1'b1;
         sha3_process_o = 1'b1;
-        state_d = NormSha3Valid;
+        state_d = Sha3Valid;
       end
-      NormSha3Valid: begin
+      Sha3Valid: begin
         cs_aes_halt_req_o = 1'b1;
         if (sha3_state_vld_i) begin
-          state_d = NormSha3Done;
+          state_d = Sha3Done;
         end
       end
-      NormSha3Done: begin
+      Sha3Done: begin
         if (!enable_i) begin
           sha3_done_o = 1'b1;
           state_d = Idle;
@@ -178,10 +239,25 @@ module entropy_src_main_sm #(
           if (main_stage_rdy_i) begin
             sha3_done_o = 1'b1;
             main_stage_pop_o = 1'b1;
-            state_d = Idle;
+            state_d = Sha3Quiesce;
           end
         end
       end
+      Sha3Quiesce: begin
+        if (!enable_i) begin
+          state_d = Idle;
+        end else if (alert_thresh_fail_i) begin
+          state_d = AlertState;
+        end else begin
+          state_d = ContHTStart;
+        end
+      end
+      AlertState: begin
+        main_sm_alert_o = 1'b1;
+        if (!enable_i) begin
+          state_d = Idle;
+        end
+      end
       Error: begin
         main_sm_err_o = 1'b1;
       end
diff --git a/hw/ip/entropy_src/rtl/entropy_src_reg_pkg.sv b/hw/ip/entropy_src/rtl/entropy_src_reg_pkg.sv
index 7cf18e4045738..e1933d1101467 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_reg_pkg.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_reg_pkg.sv
@@ -239,7 +239,12 @@ package entropy_src_reg_pkg;
   } entropy_src_reg2hw_extht_lo_thresholds_reg_t;
 
   typedef struct packed {
-    logic [31:0] q;
+    struct packed {
+      logic [15:0] q;
+    } alert_threshold;
+    struct packed {
+      logic [15:0] q;
+    } alert_threshold_inv;
   } entropy_src_reg2hw_alert_threshold_reg_t;
 
   typedef struct packed {
@@ -500,7 +505,7 @@ package entropy_src_reg_pkg;
   } entropy_src_hw2reg_extht_lo_total_fails_reg_t;
 
   typedef struct packed {
-    logic [31:0] d;
+    logic [15:0] d;
   } entropy_src_hw2reg_alert_summary_fail_counts_reg_t;
 
   typedef struct packed {
@@ -633,37 +638,37 @@ package entropy_src_reg_pkg;
 
   // HW -> register type
   typedef struct packed {
-    entropy_src_hw2reg_intr_state_reg_t intr_state; // [1039:1032]
-    entropy_src_hw2reg_regwen_reg_t regwen; // [1031:1031]
-    entropy_src_hw2reg_entropy_data_reg_t entropy_data; // [1030:999]
-    entropy_src_hw2reg_repcnt_thresholds_reg_t repcnt_thresholds; // [998:967]
-    entropy_src_hw2reg_repcnts_thresholds_reg_t repcnts_thresholds; // [966:935]
-    entropy_src_hw2reg_adaptp_hi_thresholds_reg_t adaptp_hi_thresholds; // [934:903]
-    entropy_src_hw2reg_adaptp_lo_thresholds_reg_t adaptp_lo_thresholds; // [902:871]
-    entropy_src_hw2reg_bucket_thresholds_reg_t bucket_thresholds; // [870:839]
-    entropy_src_hw2reg_markov_hi_thresholds_reg_t markov_hi_thresholds; // [838:807]
-    entropy_src_hw2reg_markov_lo_thresholds_reg_t markov_lo_thresholds; // [806:775]
-    entropy_src_hw2reg_extht_hi_thresholds_reg_t extht_hi_thresholds; // [774:743]
-    entropy_src_hw2reg_extht_lo_thresholds_reg_t extht_lo_thresholds; // [742:711]
-    entropy_src_hw2reg_repcnt_hi_watermarks_reg_t repcnt_hi_watermarks; // [710:679]
-    entropy_src_hw2reg_repcnts_hi_watermarks_reg_t repcnts_hi_watermarks; // [678:647]
-    entropy_src_hw2reg_adaptp_hi_watermarks_reg_t adaptp_hi_watermarks; // [646:615]
-    entropy_src_hw2reg_adaptp_lo_watermarks_reg_t adaptp_lo_watermarks; // [614:583]
-    entropy_src_hw2reg_extht_hi_watermarks_reg_t extht_hi_watermarks; // [582:551]
-    entropy_src_hw2reg_extht_lo_watermarks_reg_t extht_lo_watermarks; // [550:519]
-    entropy_src_hw2reg_bucket_hi_watermarks_reg_t bucket_hi_watermarks; // [518:487]
-    entropy_src_hw2reg_markov_hi_watermarks_reg_t markov_hi_watermarks; // [486:455]
-    entropy_src_hw2reg_markov_lo_watermarks_reg_t markov_lo_watermarks; // [454:423]
-    entropy_src_hw2reg_repcnt_total_fails_reg_t repcnt_total_fails; // [422:391]
-    entropy_src_hw2reg_repcnts_total_fails_reg_t repcnts_total_fails; // [390:359]
-    entropy_src_hw2reg_adaptp_hi_total_fails_reg_t adaptp_hi_total_fails; // [358:327]
-    entropy_src_hw2reg_adaptp_lo_total_fails_reg_t adaptp_lo_total_fails; // [326:295]
-    entropy_src_hw2reg_bucket_total_fails_reg_t bucket_total_fails; // [294:263]
-    entropy_src_hw2reg_markov_hi_total_fails_reg_t markov_hi_total_fails; // [262:231]
-    entropy_src_hw2reg_markov_lo_total_fails_reg_t markov_lo_total_fails; // [230:199]
-    entropy_src_hw2reg_extht_hi_total_fails_reg_t extht_hi_total_fails; // [198:167]
-    entropy_src_hw2reg_extht_lo_total_fails_reg_t extht_lo_total_fails; // [166:135]
-    entropy_src_hw2reg_alert_summary_fail_counts_reg_t alert_summary_fail_counts; // [134:103]
+    entropy_src_hw2reg_intr_state_reg_t intr_state; // [1023:1016]
+    entropy_src_hw2reg_regwen_reg_t regwen; // [1015:1015]
+    entropy_src_hw2reg_entropy_data_reg_t entropy_data; // [1014:983]
+    entropy_src_hw2reg_repcnt_thresholds_reg_t repcnt_thresholds; // [982:951]
+    entropy_src_hw2reg_repcnts_thresholds_reg_t repcnts_thresholds; // [950:919]
+    entropy_src_hw2reg_adaptp_hi_thresholds_reg_t adaptp_hi_thresholds; // [918:887]
+    entropy_src_hw2reg_adaptp_lo_thresholds_reg_t adaptp_lo_thresholds; // [886:855]
+    entropy_src_hw2reg_bucket_thresholds_reg_t bucket_thresholds; // [854:823]
+    entropy_src_hw2reg_markov_hi_thresholds_reg_t markov_hi_thresholds; // [822:791]
+    entropy_src_hw2reg_markov_lo_thresholds_reg_t markov_lo_thresholds; // [790:759]
+    entropy_src_hw2reg_extht_hi_thresholds_reg_t extht_hi_thresholds; // [758:727]
+    entropy_src_hw2reg_extht_lo_thresholds_reg_t extht_lo_thresholds; // [726:695]
+    entropy_src_hw2reg_repcnt_hi_watermarks_reg_t repcnt_hi_watermarks; // [694:663]
+    entropy_src_hw2reg_repcnts_hi_watermarks_reg_t repcnts_hi_watermarks; // [662:631]
+    entropy_src_hw2reg_adaptp_hi_watermarks_reg_t adaptp_hi_watermarks; // [630:599]
+    entropy_src_hw2reg_adaptp_lo_watermarks_reg_t adaptp_lo_watermarks; // [598:567]
+    entropy_src_hw2reg_extht_hi_watermarks_reg_t extht_hi_watermarks; // [566:535]
+    entropy_src_hw2reg_extht_lo_watermarks_reg_t extht_lo_watermarks; // [534:503]
+    entropy_src_hw2reg_bucket_hi_watermarks_reg_t bucket_hi_watermarks; // [502:471]
+    entropy_src_hw2reg_markov_hi_watermarks_reg_t markov_hi_watermarks; // [470:439]
+    entropy_src_hw2reg_markov_lo_watermarks_reg_t markov_lo_watermarks; // [438:407]
+    entropy_src_hw2reg_repcnt_total_fails_reg_t repcnt_total_fails; // [406:375]
+    entropy_src_hw2reg_repcnts_total_fails_reg_t repcnts_total_fails; // [374:343]
+    entropy_src_hw2reg_adaptp_hi_total_fails_reg_t adaptp_hi_total_fails; // [342:311]
+    entropy_src_hw2reg_adaptp_lo_total_fails_reg_t adaptp_lo_total_fails; // [310:279]
+    entropy_src_hw2reg_bucket_total_fails_reg_t bucket_total_fails; // [278:247]
+    entropy_src_hw2reg_markov_hi_total_fails_reg_t markov_hi_total_fails; // [246:215]
+    entropy_src_hw2reg_markov_lo_total_fails_reg_t markov_lo_total_fails; // [214:183]
+    entropy_src_hw2reg_extht_hi_total_fails_reg_t extht_hi_total_fails; // [182:151]
+    entropy_src_hw2reg_extht_lo_total_fails_reg_t extht_lo_total_fails; // [150:119]
+    entropy_src_hw2reg_alert_summary_fail_counts_reg_t alert_summary_fail_counts; // [118:103]
     entropy_src_hw2reg_alert_fail_counts_reg_t alert_fail_counts; // [102:75]
     entropy_src_hw2reg_extht_fail_counts_reg_t extht_fail_counts; // [74:67]
     entropy_src_hw2reg_fw_ov_rd_data_reg_t fw_ov_rd_data; // [66:35]
@@ -786,7 +791,7 @@ package entropy_src_reg_pkg;
   parameter logic [31:0] ENTROPY_SRC_MARKOV_LO_TOTAL_FAILS_RESVAL = 32'h 0;
   parameter logic [31:0] ENTROPY_SRC_EXTHT_HI_TOTAL_FAILS_RESVAL = 32'h 0;
   parameter logic [31:0] ENTROPY_SRC_EXTHT_LO_TOTAL_FAILS_RESVAL = 32'h 0;
-  parameter logic [31:0] ENTROPY_SRC_ALERT_SUMMARY_FAIL_COUNTS_RESVAL = 32'h 0;
+  parameter logic [15:0] ENTROPY_SRC_ALERT_SUMMARY_FAIL_COUNTS_RESVAL = 16'h 0;
   parameter logic [31:0] ENTROPY_SRC_ALERT_FAIL_COUNTS_RESVAL = 32'h 0;
   parameter logic [7:0] ENTROPY_SRC_EXTHT_FAIL_COUNTS_RESVAL = 8'h 0;
   parameter logic [31:0] ENTROPY_SRC_FW_OV_RD_DATA_RESVAL = 32'h 0;
@@ -888,7 +893,7 @@ package entropy_src_reg_pkg;
     4'b 1111, // index[36] ENTROPY_SRC_EXTHT_HI_TOTAL_FAILS
     4'b 1111, // index[37] ENTROPY_SRC_EXTHT_LO_TOTAL_FAILS
     4'b 1111, // index[38] ENTROPY_SRC_ALERT_THRESHOLD
-    4'b 1111, // index[39] ENTROPY_SRC_ALERT_SUMMARY_FAIL_COUNTS
+    4'b 0011, // index[39] ENTROPY_SRC_ALERT_SUMMARY_FAIL_COUNTS
     4'b 1111, // index[40] ENTROPY_SRC_ALERT_FAIL_COUNTS
     4'b 0001, // index[41] ENTROPY_SRC_EXTHT_FAIL_COUNTS
     4'b 0001, // index[42] ENTROPY_SRC_FW_OV_CONTROL
diff --git a/hw/ip/entropy_src/rtl/entropy_src_reg_top.sv b/hw/ip/entropy_src/rtl/entropy_src_reg_top.sv
index db07e3adcadb0..1ac876bda9fe9 100644
--- a/hw/ip/entropy_src/rtl/entropy_src_reg_top.sv
+++ b/hw/ip/entropy_src/rtl/entropy_src_reg_top.sv
@@ -273,10 +273,12 @@ module entropy_src_reg_top (
   logic extht_lo_total_fails_re;
   logic [31:0] extht_lo_total_fails_qs;
   logic alert_threshold_we;
-  logic [31:0] alert_threshold_qs;
-  logic [31:0] alert_threshold_wd;
+  logic [15:0] alert_threshold_alert_threshold_qs;
+  logic [15:0] alert_threshold_alert_threshold_wd;
+  logic [15:0] alert_threshold_alert_threshold_inv_qs;
+  logic [15:0] alert_threshold_alert_threshold_inv_wd;
   logic alert_summary_fail_counts_re;
-  logic [31:0] alert_summary_fail_counts_qs;
+  logic [15:0] alert_summary_fail_counts_qs;
   logic alert_fail_counts_re;
   logic [3:0] alert_fail_counts_repcnt_fail_count_qs;
   logic [3:0] alert_fail_counts_adaptp_hi_fail_count_qs;
@@ -1825,17 +1827,44 @@ module entropy_src_reg_top (
 
   // R[alert_threshold]: V(False)
 
+  //   F[alert_threshold]: 15:0
   prim_subreg #(
-    .DW      (32),
+    .DW      (16),
+    .SWACCESS("RW"),
+    .RESVAL  (16'h2)
+  ) u_alert_threshold_alert_threshold (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (alert_threshold_we & regwen_qs),
+    .wd     (alert_threshold_alert_threshold_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.alert_threshold.alert_threshold.q),
+
+    // to register interface (read)
+    .qs     (alert_threshold_alert_threshold_qs)
+  );
+
+
+  //   F[alert_threshold_inv]: 31:16
+  prim_subreg #(
+    .DW      (16),
     .SWACCESS("RW"),
-    .RESVAL  (32'h2)
-  ) u_alert_threshold (
+    .RESVAL  (16'hfffd)
+  ) u_alert_threshold_alert_threshold_inv (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
     .we     (alert_threshold_we & regwen_qs),
-    .wd     (alert_threshold_wd),
+    .wd     (alert_threshold_alert_threshold_inv_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -1843,17 +1872,17 @@ module entropy_src_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.alert_threshold.q),
+    .q      (reg2hw.alert_threshold.alert_threshold_inv.q),
 
     // to register interface (read)
-    .qs     (alert_threshold_qs)
+    .qs     (alert_threshold_alert_threshold_inv_qs)
   );
 
 
   // R[alert_summary_fail_counts]: V(True)
 
   prim_subreg_ext #(
-    .DW    (32)
+    .DW    (16)
   ) u_alert_summary_fail_counts (
     .re     (alert_summary_fail_counts_re),
     .we     (1'b0),
@@ -2761,7 +2790,9 @@ module entropy_src_reg_top (
   assign extht_lo_total_fails_re = addr_hit[37] & reg_re & !reg_error;
   assign alert_threshold_we = addr_hit[38] & reg_we & !reg_error;
 
-  assign alert_threshold_wd = reg_wdata[31:0];
+  assign alert_threshold_alert_threshold_wd = reg_wdata[15:0];
+
+  assign alert_threshold_alert_threshold_inv_wd = reg_wdata[31:16];
   assign alert_summary_fail_counts_re = addr_hit[39] & reg_re & !reg_error;
   assign alert_fail_counts_re = addr_hit[40] & reg_re & !reg_error;
   assign extht_fail_counts_re = addr_hit[41] & reg_re & !reg_error;
@@ -2984,11 +3015,12 @@ module entropy_src_reg_top (
       end
 
       addr_hit[38]: begin
-        reg_rdata_next[31:0] = alert_threshold_qs;
+        reg_rdata_next[15:0] = alert_threshold_alert_threshold_qs;
+        reg_rdata_next[31:16] = alert_threshold_alert_threshold_inv_qs;
       end
 
       addr_hit[39]: begin
-        reg_rdata_next[31:0] = alert_summary_fail_counts_qs;
+        reg_rdata_next[15:0] = alert_summary_fail_counts_qs;
       end
 
       addr_hit[40]: begin

PATCH_EOF
