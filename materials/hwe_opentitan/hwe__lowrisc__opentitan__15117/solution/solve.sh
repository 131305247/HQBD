#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/dv/sv/i2c_agent/i2c_if.sv b/hw/dv/sv/i2c_agent/i2c_if.sv
index b5dd1a4c05d29..e7021b8fcf2da 100644
--- a/hw/dv/sv/i2c_agent/i2c_if.sv
+++ b/hw/dv/sv/i2c_agent/i2c_if.sv
@@ -3,6 +3,7 @@
 // SPDX-License-Identifier: Apache-2.0
 
 import i2c_agent_pkg::*;
+import uvm_pkg::*;
 
 interface i2c_if;
   logic clk_i;
@@ -14,6 +15,8 @@ interface i2c_if;
   logic sda_i;
   logic sda_o;
 
+  string msg_id = "i2c_if";
+
   //---------------------------------
   // common tasks
   //---------------------------------
@@ -77,7 +80,7 @@ interface i2c_if;
   endtask: wait_for_host_stop_or_rstart
 
   task automatic wait_for_host_ack(ref timing_cfg_t tc);
-    @(negedge sda_i);
+    `uvm_info(msg_id, "Wait for host ack::Begin", UVM_HIGH)
     wait_for_dly(tc.tClockLow + tc.tSetupBit);
     forever begin
       @(posedge scl_i);
@@ -87,10 +90,11 @@ interface i2c_if;
       end
     end
     wait_for_dly(tc.tHoldBit);
+    `uvm_info(msg_id, "Wait for host ack::Ack received", UVM_HIGH)
   endtask: wait_for_host_ack
 
   task automatic wait_for_host_nack(ref timing_cfg_t tc);
-    @(negedge sda_i);
+    `uvm_info(msg_id, "Wait for host nack::Begin", UVM_HIGH)
     wait_for_dly(tc.tClockLow + tc.tSetupBit);
     forever begin
       @(posedge scl_i);
@@ -100,6 +104,7 @@ interface i2c_if;
       end
     end
     wait_for_dly(tc.tHoldBit);
+    `uvm_info(msg_id, "Wait for host nack::nack received", UVM_HIGH)
   endtask: wait_for_host_nack
 
   task automatic wait_for_host_ack_or_nack(timing_cfg_t tc,
@@ -144,9 +149,11 @@ interface i2c_if;
                                  input bit bit_i);
     sda_o = 1'b1;
     wait_for_dly(tc.tClockLow);
+    `uvm_info(msg_id, "device_send_bit::Drive bit", UVM_MEDIUM)
     sda_o = bit_i;
     wait_for_dly(tc.tSetupBit);
     @(posedge scl_i);
+    `uvm_info(msg_id, "device_send_bit::Value sampled ", UVM_MEDIUM)
     // flip sda_target2host during the clock pulse of scl_host2target causes sda_unstable irq
     sda_o = ~sda_o;
     wait_for_dly(tc.tSdaUnstable);
diff --git a/hw/ip/i2c/rtl/i2c_fsm.sv b/hw/ip/i2c/rtl/i2c_fsm.sv
index e01a241481969..546cf6ad6a717 100644
--- a/hw/ip/i2c/rtl/i2c_fsm.sv
+++ b/hw/ip/i2c/rtl/i2c_fsm.sv
@@ -132,8 +132,16 @@ module i2c_fsm (
 
   // Clock counter implementation
   typedef enum logic [3:0] {
-    tSetupStart, tHoldStart, tClockLow, tSetupBit, tClockPulse, tHoldBit,
-        tClockStart, tClockStop, tSetupStop, tHoldStop, tNoDelay
+    tSetupStart,
+    tHoldStart,
+    tClockStart,
+    tClockLow,
+    tClockPulse,
+    tHoldBit,
+    tClockStop,
+    tSetupStop,
+    tHoldStop,
+    tNoDelay
   } tcount_sel_e;
 
   tcount_sel_e tcount_sel;
@@ -145,8 +153,7 @@ module i2c_fsm (
         tSetupStart : tcount_d = 20'(t_r_i) + 20'(tsu_sta_i);
         tHoldStart  : tcount_d = 20'(t_f_i) + 20'(thd_sta_i);
         tClockStart : tcount_d = 20'(thd_dat_i);
-        tClockLow   : tcount_d = 20'(tlow_i) - 20'(t_r_i) - 20'(tsu_dat_i) - 20'(thd_dat_i);
-        tSetupBit   : tcount_d = 20'(t_r_i) + 20'(tsu_dat_i);
+        tClockLow   : tcount_d = 20'(tlow_i) - 20'(thd_dat_i);
         tClockPulse : tcount_d = 20'(t_r_i) + 20'(thigh_i) + 20'(t_f_i);
         tHoldBit    : tcount_d = 20'(t_f_i) + 20'(thd_dat_i);
         tClockStop  : tcount_d = 20'(t_f_i) + 20'(tlow_i) - 20'(thd_dat_i);
@@ -161,6 +168,8 @@ module i2c_fsm (
       tcount_d = tcount_q;  // pause timer if clock is stretched
     end
   end
+  logic unused_tsu;
+  assign unused_tsu = |tsu_dat_i;
 
   always_ff @ (posedge clk_i or negedge rst_ni) begin : clk_counter
     if (!rst_ni) begin
@@ -351,16 +360,21 @@ module i2c_fsm (
 
   // State definitions
   typedef enum logic [5:0] {
-    // Shared between all modes
-    Idle,
-    // Exclusive to host mode
-    PopFmtFifo, SetupStart, HoldStart, SetupStop, HoldStop,
-    ClockLow, SetupBit, ClockPulse, HoldBit,
-    ClockLowAck, SetupDevAck, ClockPulseAck, HoldDevAck,
-    ReadClockLow, ReadSetupBit, ReadClockPulse, ReadHoldBit,
-    HostClockLowAck, HostSetupBitAck, HostClockPulseAck, HostHoldBitAck,
+    Idle, PopFmtFifo,
+    // Host function starts a transaction
+    SetupStart, HoldStart,
+    // Host function stops a transaction
+    SetupStop, HoldStop,
+    // Host function transmits a bit to the external target
+    ClockLow, ClockPulse, HoldBit,
+    // Host function recevies an ack from the external target
+    ClockLowAck, ClockPulseAck, HoldDevAck,
+    // Host function reads a bit from the external target
+    ReadClockLow, ReadClockPulse, ReadHoldBit,
+    // Host function transmits an ack to the external target
+    HostClockLowAck, HostClockPulseAck, HostHoldBitAck,
+    // Below states are for target functionality only
     Active, ClockStart, ClockStop,
-    // Exclusive to device mode
     AcquireStart, AddrRead, AddrAckWait, AddrAckSetup, AddrAckPulse, AddrAckHold,
     TransmitWait, TransmitSetup, TransmitPulse, TransmitHold, TransmitAck,
     AcquireByte, AcquireAckWait, AcquireAckSetup, AcquireAckPulse, AcquireAckHold,
@@ -370,6 +384,45 @@ module i2c_fsm (
 
   state_e state_q, state_d;
 
+
+  // enable sda interference detection
+  // Detects when the controller releases sda to be pulled high, but the line
+  // is unexpectedly held low by another driver.
+  logic en_sda_interf_det;
+  logic [16:0] sda_rise_cnt;
+
+  // sda_rise_latency refers to the time between
+  // changing sda_o to 1 and sampling sda_i as 1.
+  // This value is a combination of the bus rise time and the
+  // input sychronization delay
+  logic [16:0] sda_rise_latency;
+  assign sda_rise_latency = t_r_i + 16'h2;
+
+  // When detection is enabled, count through the rise time.
+  // Once rise time count is reached, hold in place until disabled.
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      sda_rise_cnt <= '0;
+    end else if (!en_sda_interf_det && |sda_rise_cnt) begin
+      // When detection is disabled, 0 the count.
+      // Only 0 the count if the count is currently non-zero to avoid
+      // unnecessary toggling.
+      sda_rise_cnt <= '0;
+    end else if (en_sda_interf_det && sda_rise_cnt < sda_rise_latency) begin
+      sda_rise_cnt <= sda_rise_cnt + 1'b1;
+    end
+  end
+
+  // There are two conditions of sda interference:
+  // 1. When the host function is first enabled, but for some reason sda_i is already 0.
+  // 2. Any time the host function is trying to drive a 1 but it observes a 0 instead.
+  //
+  // When the count is reached, we are pass the rise time period.
+  // Now check for any inconsistency in the sda value.
+  assign event_sda_interference_o = (host_idle_o & host_enable_i & !sda_i) |
+                                    ((sda_rise_cnt == sda_rise_latency) & (sda_o & !sda_i));
+
+
   // Outputs for each state
   always_comb begin : state_outputs
     host_idle_o = 1'b1;
@@ -384,7 +437,6 @@ module i2c_fsm (
     acq_fifo_wdata_o = 10'b0;
     event_nak_o = 1'b0;
     event_scl_interference_o = 1'b0;
-    event_sda_interference_o = 1'b0;
     event_sda_unstable_o = 1'b0;
     event_stretch_timeout_o = 1'b0;
     event_trans_complete_o = 1'b0;
@@ -397,14 +449,12 @@ module i2c_fsm (
         host_idle_o = 1'b1;
         sda_temp = 1'b1;
         scl_temp = 1'b1;
-        if (host_enable_i && !sda_i) event_sda_interference_o = 1'b1;
       end
       // SetupStart: SDA and SCL are released
       SetupStart : begin
         host_idle_o = 1'b0;
         sda_temp = 1'b1;
         scl_temp = 1'b1;
-        if (!sda_i) event_sda_interference_o = 1'b1;
         if (restart) event_trans_complete_o = 1'b1;
       end
       // HoldStart: SDA is pulled low, SCL is released
@@ -419,19 +469,10 @@ module i2c_fsm (
         sda_temp = 1'b0;
         scl_temp = 1'b0;
       end
-      // ClockLow: SCL stays low, shift indexed bit onto SDA
       ClockLow : begin
         host_idle_o = 1'b0;
         sda_temp = fmt_byte_i[bit_index];
         scl_temp = 1'b0;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
-      end
-      // SetupBit: Shift indexed bit onto SDA, SCL stays low
-      SetupBit : begin
-        host_idle_o = 1'b0;
-        sda_temp = fmt_byte_i[bit_index];
-        scl_temp = 1'b0;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
       end
       // ClockPulse: SCL is released, SDA keeps the indexed bit value
       ClockPulse : begin
@@ -442,7 +483,6 @@ module i2c_fsm (
           event_stretch_timeout_o = 1'b1;
         end
         if (scl_i_q && !scl_i)  event_scl_interference_o = 1'b1;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
         if (sda_i_q != sda_i)   event_sda_unstable_o = 1'b1;
       end
       // HoldBit: SCL is pulled low
@@ -450,16 +490,9 @@ module i2c_fsm (
         host_idle_o = 1'b0;
         sda_temp = fmt_byte_i[bit_index];
         scl_temp = 1'b0;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
       end
-      // ClockLowAck: SCL and SDA are pulled low
+      // ClockLowAck: SCL pulled low, SDA is released
       ClockLowAck : begin
-        host_idle_o = 1'b0;
-        sda_temp = 1'b0;
-        scl_temp = 1'b0;
-      end
-      // SetupDevAck: SDA is released, waiting for target to pull it low
-      SetupDevAck : begin
         host_idle_o = 1'b0;
         sda_temp = 1'b1;
         scl_temp = 1'b0;
@@ -488,11 +521,6 @@ module i2c_fsm (
         sda_temp = 1'b1;
         scl_temp = 1'b0;
       end
-      // ReadSetupBit: Read indexed bit off SDA, SCL stays low
-      ReadSetupBit : begin
-        host_idle_o = 1'b0;
-        scl_temp = 1'b0;
-      end
       // ReadClockPulse: SCL is released, the indexed bit value is read off SDA
       ReadClockPulse : begin
         host_idle_o = 1'b0;
@@ -512,20 +540,16 @@ module i2c_fsm (
           rx_fifo_wvalid_o = 1'b1;      // assert that rx_fifo has valid data
         end
       end
-      // HostClockLowAck: SCL and SDA are pulled low
+      // HostClockLowAck: SCL pulled low, SDA is conditional
       HostClockLowAck : begin
         host_idle_o = 1'b0;
-        sda_temp = 1'b0;
         scl_temp = 1'b0;
-      end
-      // HostSetupBitAck: Shift Ack/Nack bit onto SDA
-      HostSetupBitAck : begin
-        host_idle_o = 1'b0;
+
+        // If it is the last byte of a read, send a NAK before the stop.
+        // Otherwise send the ack.
         if (fmt_flag_read_continue_i) sda_temp = 1'b0;
         else if (byte_index == 9'd1) sda_temp = 1'b1;
         else sda_temp = 1'b0;
-        scl_temp = 1'b0;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
       end
       // HostClockPulseAck: SCL is released
       HostClockPulseAck : begin
@@ -538,7 +562,6 @@ module i2c_fsm (
           event_stretch_timeout_o = 1'b1;
         end
         if (scl_i_q && !scl_i)  event_scl_interference_o = 1'b1;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
         if (sda_i_q != sda_i)   event_sda_unstable_o = 1'b1;
       end
       // HostHoldBitAck: SCL is pulled low
@@ -548,7 +571,6 @@ module i2c_fsm (
         else if (byte_index == 9'd1) sda_temp = 1'b1;
         else sda_temp = 1'b0;
         scl_temp = 1'b0;
-        if (sda_temp && !sda_i) event_sda_interference_o = 1'b1;
       end
       // ClockStop: SCL is pulled low, SDA stays low
       ClockStop : begin
@@ -567,7 +589,6 @@ module i2c_fsm (
         host_idle_o = 1'b0;
         sda_temp = 1'b1;
         scl_temp = 1'b1;
-        if (!sda_i) event_sda_interference_o = 1'b1;
         event_trans_complete_o = 1'b1;
       end
       // Active: continue while keeping SCL low
@@ -714,7 +735,6 @@ module i2c_fsm (
         acq_fifo_wdata_o = 10'b0;
         event_nak_o = 1'b0;
         event_scl_interference_o = 1'b0;
-        event_sda_interference_o = 1'b0;
         event_sda_unstable_o = 1'b0;
         event_stretch_timeout_o = 1'b0;
         event_trans_complete_o = 1'b0;
@@ -742,6 +762,7 @@ module i2c_fsm (
     input_byte_clr = 1'b0;
     addr_stop_tx = 1'b0;
     addr_stop_acq = 1'b0;
+    en_sda_interf_det = 1'b0;
 
     unique case (state_q)
       // Idle: initial state, SDA and SCL are released (high)
@@ -782,25 +803,19 @@ module i2c_fsm (
           tcount_sel = tClockLow;
         end
       end
-
       // ClockLow: SCL stays low, shift indexed bit onto SDA
       ClockLow : begin
-        if (tcount_q == 20'd1) begin
-          state_d = SetupBit;
-          load_tcount = 1'b1;
-          tcount_sel = tSetupBit;
-        end
-      end
-      // SetupBit: Shift indexed bit onto SDA, SCL stays low
-      SetupBit : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
           state_d = ClockPulse;
           load_tcount = 1'b1;
           tcount_sel = tClockPulse;
         end
       end
+
       // ClockPulse: SCL is released, SDA keeps the indexed bit value
       ClockPulse : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
           state_d = HoldBit;
           load_tcount = 1'b1;
@@ -809,7 +824,9 @@ module i2c_fsm (
       end
       // HoldBit: SCL is pulled low
       HoldBit : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
+          en_sda_interf_det = 1'b0;
           load_tcount = 1'b1;
           tcount_sel = tClockLow;
           if (bit_index == '0) begin
@@ -821,17 +838,9 @@ module i2c_fsm (
           end
         end
       end
-
-      // ClockLowAck: SCL and SDA are pulled low
+      // ClockLowAck: Target is allowed to drive ack back
+      // to host (dut)
       ClockLowAck : begin
-        if (tcount_q == 20'd1) begin
-          state_d = SetupDevAck;
-          load_tcount = 1'b1;
-          tcount_sel = tSetupBit;
-        end
-      end
-      // SetupDevAck: SDA is released, waiting for target to pull it low
-      SetupDevAck : begin
         if (tcount_q == 20'd1) begin
           state_d = ClockPulseAck;
           load_tcount = 1'b1;
@@ -860,17 +869,8 @@ module i2c_fsm (
           end
         end
       end
-
       // ReadClockLow: SCL is pulled low, SDA is released
       ReadClockLow : begin
-        if (tcount_q == 20'd1) begin
-          state_d = ReadSetupBit;
-          load_tcount = 1'b1;
-          tcount_sel = tSetupBit;
-        end
-      end
-      // ReadSetupBit: Shift indexed bit onto SDA, SCL stays low
-      ReadSetupBit : begin
         if (tcount_q == 20'd1) begin
           state_d = ReadClockPulse;
           load_tcount = 1'b1;
@@ -901,17 +901,10 @@ module i2c_fsm (
           end
         end
       end
-
-      // HostClockLowAck: SCL and SDA are pulled low
+      // HostClockLowAck: SCL is pulled low, SDA is conditional based on
+      // byte position
       HostClockLowAck : begin
-        if (tcount_q == 20'd1) begin
-          state_d = HostSetupBitAck;
-          load_tcount = 1'b1;
-          tcount_sel = tSetupBit;
-        end
-      end
-      // HostSetupBitAck: Shift Ack/Nack bit onto SDA
-      HostSetupBitAck : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
           state_d = HostClockPulseAck;
           load_tcount = 1'b1;
@@ -920,6 +913,7 @@ module i2c_fsm (
       end
       // HostClockPulseAck: SCL is released
       HostClockPulseAck : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
           state_d = HostHoldBitAck;
           load_tcount = 1'b1;
@@ -928,7 +922,9 @@ module i2c_fsm (
       end
       // HostHoldBitAck: SCL is pulled low
       HostHoldBitAck : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
+          en_sda_interf_det = 1'b0;
           if (byte_index == 9'd1) begin
             if (fmt_flag_stop_after_i) begin
               state_d = ClockStop;
@@ -967,7 +963,9 @@ module i2c_fsm (
       end
       // HoldStop: SDA and SCL are released
       HoldStop : begin
+        en_sda_interf_det = 1'b1;
         if (tcount_q == 20'd1) begin
+          en_sda_interf_det = 1'b0;
           if (!host_enable_i) begin
             state_d = Idle;
             load_tcount = 1'b1;

PATCH_EOF
