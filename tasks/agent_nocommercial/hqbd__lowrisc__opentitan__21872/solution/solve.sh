#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/adc_ctrl/data/adc_ctrl.hjson b/hw/ip/adc_ctrl/data/adc_ctrl.hjson
index f4551f06c233a..603cb90b973e1 100644
--- a/hw/ip/adc_ctrl/data/adc_ctrl.hjson
+++ b/hw/ip/adc_ctrl/data/adc_ctrl.hjson
@@ -45,8 +45,9 @@
     }
   ],
   interrupt_list: [
-    { name: "match_done",
-      desc: "ADC match or measurement event done",
+    { name: "match_pending",
+      desc: "ADC match or measurement event has occurred",
+      type: "status"
     }
   ],
   alert_list: [
diff --git a/hw/ip/adc_ctrl/doc/interfaces.md b/hw/ip/adc_ctrl/doc/interfaces.md
index 1f3b17a4f276e..3fb3f695ac784 100644
--- a/hw/ip/adc_ctrl/doc/interfaces.md
+++ b/hw/ip/adc_ctrl/doc/interfaces.md
@@ -18,9 +18,9 @@ Referring to the [Comportable guideline for peripheral device functionality](htt
 
 ## Interrupts
 
-| Interrupt Name   | Type   | Description                         |
-|:-----------------|:-------|:------------------------------------|
-| match_done       | Event  | ADC match or measurement event done |
+| Interrupt Name   | Type   | Description                                 |
+|:-----------------|:-------|:--------------------------------------------|
+| match_pending    | Status | ADC match or measurement event has occurred |
 
 ## Security Alerts
 
diff --git a/hw/ip/adc_ctrl/doc/registers.md b/hw/ip/adc_ctrl/doc/registers.md
index d41b94b42549a..67bed6f9f5447 100644
--- a/hw/ip/adc_ctrl/doc/registers.md
+++ b/hw/ip/adc_ctrl/doc/registers.md
@@ -47,13 +47,13 @@ Interrupt State Register
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "match_done", "bits": 1, "attr": ["rw1c"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 120}}
+{"reg": [{"name": "match_pending", "bits": 1, "attr": ["ro"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 150}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name       | Description                         |
-|:------:|:------:|:-------:|:-----------|:------------------------------------|
-|  31:1  |        |         |            | Reserved                            |
-|   0    |  rw1c  |   0x0   | match_done | ADC match or measurement event done |
+|  Bits  |  Type  |  Reset  | Name          | Description                                 |
+|:------:|:------:|:-------:|:--------------|:--------------------------------------------|
+|  31:1  |        |         |               | Reserved                                    |
+|   0    |   ro   |   0x0   | match_pending | ADC match or measurement event has occurred |
 
 ## INTR_ENABLE
 Interrupt Enable Register
@@ -64,13 +64,13 @@ Interrupt Enable Register
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "match_done", "bits": 1, "attr": ["rw"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 120}}
+{"reg": [{"name": "match_pending", "bits": 1, "attr": ["rw"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 150}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name       | Description                                                          |
-|:------:|:------:|:-------:|:-----------|:---------------------------------------------------------------------|
-|  31:1  |        |         |            | Reserved                                                             |
-|   0    |   rw   |   0x0   | match_done | Enable interrupt when [`INTR_STATE.match_done`](#intr_state) is set. |
+|  Bits  |  Type  |  Reset  | Name          | Description                                                             |
+|:------:|:------:|:-------:|:--------------|:------------------------------------------------------------------------|
+|  31:1  |        |         |               | Reserved                                                                |
+|   0    |   rw   |   0x0   | match_pending | Enable interrupt when [`INTR_STATE.match_pending`](#intr_state) is set. |
 
 ## INTR_TEST
 Interrupt Test Register
@@ -81,13 +81,13 @@ Interrupt Test Register
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "match_done", "bits": 1, "attr": ["wo"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 120}}
+{"reg": [{"name": "match_pending", "bits": 1, "attr": ["wo"], "rotate": -90}, {"bits": 31}], "config": {"lanes": 1, "fontsize": 10, "vspace": 150}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name       | Description                                                   |
-|:------:|:------:|:-------:|:-----------|:--------------------------------------------------------------|
-|  31:1  |        |         |            | Reserved                                                      |
-|   0    |   wo   |   0x0   | match_done | Write 1 to force [`INTR_STATE.match_done`](#intr_state) to 1. |
+|  Bits  |  Type  |  Reset  | Name          | Description                                                      |
+|:------:|:------:|:-------:|:--------------|:-----------------------------------------------------------------|
+|  31:1  |        |         |               | Reserved                                                         |
+|   0    |   wo   |   0x0   | match_pending | Write 1 to force [`INTR_STATE.match_pending`](#intr_state) to 1. |
 
 ## ALERT_TEST
 Alert Test Register
diff --git a/hw/ip/adc_ctrl/dv/env/adc_ctrl_scoreboard.sv b/hw/ip/adc_ctrl/dv/env/adc_ctrl_scoreboard.sv
index 42dbd901bb2bb..7f52fdc791fd7 100644
--- a/hw/ip/adc_ctrl/dv/env/adc_ctrl_scoreboard.sv
+++ b/hw/ip/adc_ctrl/dv/env/adc_ctrl_scoreboard.sv
@@ -36,14 +36,12 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
   protected bit m_debounced;
   // Expected adc_intr_status (1 bit per filter + transition IRQ + oneshot mode)
   protected bit [ADC_CTRL_NUM_FILTERS + 1 : 0] m_expected_adc_intr_status;
-  // Expected intr_state register
-  protected bit m_expected_intr_state;
+  // Expected intr_test register
+  protected bit m_expected_intr_test;
   // Write to filter_status
   protected event m_filter_status_wr_ev;
   // Write to adc_intr_status
   protected event m_adc_intr_status_wr_ev;
-  // Write to intr_state
-  protected event m_intr_state_wr_ev;
   // Expected wakeup line
   protected bit m_expected_wakeup;
   // Write to adc_fsm_reset
@@ -57,7 +55,7 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
   // Whether the FSM transitioned from LP to NP mode.
   protected bit m_lp_to_np_transition = 0;
   // Debug cable index in interupt registers
-  protected int unsigned m_match_done_index;
+  protected int unsigned m_match_pending_index;
 
   `uvm_component_utils(adc_ctrl_scoreboard)
 
@@ -80,7 +78,7 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
 
   function void connect_phase(uvm_phase phase);
     super.connect_phase(phase);
-    m_match_done_index = cfg.ral.intr_state.match_done.get_lsb_pos();
+    m_match_pending_index = cfg.ral.intr_state.match_pending.get_lsb_pos();
   endfunction
 
   task run_phase(uvm_phase phase);
@@ -110,11 +108,12 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
       m_interrupt = cfg.intr_vif.sample_pin(ADC_CTRL_INTERRUPT_INDEX);
       // Compare against expected every change of interrupt line
       if (cfg.en_scb) begin
-        intr_en = ral.intr_enable.match_done.get_mirrored_value();
+        intr_en = ral.intr_enable.match_pending.get_mirrored_value();
         `uvm_info(`gfn, $sformatf(
                   "monitor_intr_proc: interrupt pin change m_interrupt=%b", m_interrupt),
                   UVM_MEDIUM)
-        `DV_CHECK_EQ(m_interrupt, (m_expected_intr_state & intr_en))
+        `DV_CHECK_EQ(m_interrupt,
+            ((m_expected_intr_test || |m_expected_adc_intr_status) && intr_en))
         if (cfg.en_cov) begin
           // Sample interrupt pin coverage for interrupt pins
           cov.intr_pins_cg.sample(ADC_CTRL_INTERRUPT_INDEX, m_interrupt);
@@ -227,30 +226,26 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
     case (csr.get_name())
       // add individual case item for each csr
       "intr_state": begin
-        bit intr_en = ral.intr_enable.match_done.get_mirrored_value();
+        bit intr_en = ral.intr_enable.match_pending.get_mirrored_value();
         do_read_check = 1;
-        if (addr_phase_write) begin
-          ->m_intr_state_wr_ev;
-          // Implement W1C
-          m_expected_intr_state &= !get_field_val(cfg.ral.intr_state.match_done, item.a_data);
-        end
         if (addr_phase_read) begin
-          `DV_CHECK(csr.predict(.value(m_expected_intr_state), .kind(UVM_PREDICT_READ)))
+          `DV_CHECK(csr.predict(.value(m_expected_intr_test || |m_expected_adc_intr_status),
+                                .kind(UVM_PREDICT_READ)))
         end
         if (cfg.en_cov && data_phase_read) begin
-          cov.intr_cg.sample(m_match_done_index, intr_en, get_field_val(
-                             cfg.ral.intr_state.match_done, item.a_data));
+          cov.intr_cg.sample(m_match_pending_index, intr_en, get_field_val(
+                             cfg.ral.intr_state.match_pending, item.a_data));
         end
       end
       "intr_test": begin
         // Model intr_test functionality
-        bit intr_test_val = get_field_val(cfg.ral.intr_test.match_done, item.a_data);
-        bit intr_en = ral.intr_enable.match_done.get_mirrored_value();
+        bit intr_test_val = get_field_val(cfg.ral.intr_test.match_pending, item.a_data);
+        bit intr_en = ral.intr_enable.match_pending.get_mirrored_value();
         if (addr_phase_write) begin
-          m_expected_intr_state |= intr_test_val;
+          m_expected_intr_test = intr_test_val;
           if (cfg.en_cov) begin
-            cov.intr_test_cg.sample(m_match_done_index, intr_test_val, intr_en,
-                                    m_expected_intr_state);
+            cov.intr_test_cg.sample(m_match_pending_index, intr_test_val, intr_en,
+                                    m_expected_intr_test || |m_expected_adc_intr_status);
           end
         end
       end
@@ -532,7 +527,6 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
     // One hot interrupt is one bit above the transition interrupt
     if (cfg.testmode inside {AdcCtrlTestmodeOneShot}) begin
       m_expected_adc_intr_status[ADC_CTRL_NUM_FILTERS+1] = cfg.adc_intr_ctl[ADC_CTRL_NUM_FILTERS+1];
-      m_expected_intr_state |= cfg.adc_intr_ctl[ADC_CTRL_NUM_FILTERS+1];
     end
 
     // Delay for edge detection
@@ -561,8 +555,7 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
             // Capture matches
             m_debounced = 1;
             m_expected_filter_status |= m_match;
-            m_expected_adc_intr_status |= m_match & cfg.adc_intr_ctl;
-            m_expected_intr_state |= (|(m_match & cfg.adc_intr_ctl));
+            m_expected_adc_intr_status |= m_match & cfg.adc_intr_ctl[ADC_CTRL_NUM_FILTERS-1:0];
 
             // Update interrupt ADC values
             foreach (m_adc_latest_values[channel]) begin
@@ -620,7 +613,6 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
             // The associated interrupt is located one bit above the last filter index.
             m_expected_adc_intr_status[ADC_CTRL_NUM_FILTERS] |=
                 cfg.adc_intr_ctl[ADC_CTRL_NUM_FILTERS];
-            m_expected_intr_state |= cfg.adc_intr_ctl[ADC_CTRL_NUM_FILTERS];
             // Decode expected wakeup - allow dynamic control
             m_expected_wakeup |= cfg.ral.adc_wakeup_ctl.trans_en.get_mirrored_value();
             m_lp_counter = 0;
@@ -652,7 +644,7 @@ class adc_ctrl_scoreboard extends cip_base_scoreboard #(
     m_debounced = 0;
     m_expected_filter_status = 0;
     m_expected_adc_intr_status = 0;
-    m_expected_intr_state = 0;
+    m_expected_intr_test = 0;
     m_adc_ctrl_en = 0;
     m_lp_mode = 0;
     m_lp_to_np_transition = 0;
diff --git a/hw/ip/adc_ctrl/rtl/adc_ctrl.sv b/hw/ip/adc_ctrl/rtl/adc_ctrl.sv
index 512dcf1e38418..5d40f97569b8c 100644
--- a/hw/ip/adc_ctrl/rtl/adc_ctrl.sv
+++ b/hw/ip/adc_ctrl/rtl/adc_ctrl.sv
@@ -34,7 +34,7 @@ module adc_ctrl
   input  ast_pkg::adc_ast_rsp_t adc_i,
 
   // Interrupt indicates a matching or measurement is done
-  output logic intr_match_done_o,
+  output logic intr_match_pending_o,
 
   // Pwrmgr interface
   // Debug cable is detected; wake up the chip in normal sleep and deep sleep mode
@@ -90,14 +90,14 @@ module adc_ctrl
     .adc_intr_status_o(hw2reg.adc_intr_status),
     .aon_filter_status_o(hw2reg.filter_status),
     .wkup_req_o,
-    .intr_o(intr_match_done_o),
+    .intr_o(intr_match_pending_o),
     .adc_i(adc_i),
     .adc_o(adc_o),
     .aon_fsm_state_o(hw2reg.adc_fsm_state.d)
   );
 
   // All outputs should be known value after reset
-  `ASSERT_KNOWN(IntrKnown, intr_match_done_o)
+  `ASSERT_KNOWN(IntrKnown, intr_match_pending_o)
   `ASSERT_KNOWN(WakeKnown, wkup_req_o)
   `ASSERT_KNOWN(TlODValidKnown, tl_o.d_valid)
   `ASSERT_KNOWN(TlOAReadyKnown, tl_o.a_ready)
diff --git a/hw/ip/adc_ctrl/rtl/adc_ctrl_intr.sv b/hw/ip/adc_ctrl/rtl/adc_ctrl_intr.sv
index eb73ec983df5e..26226cff3b5f1 100644
--- a/hw/ip/adc_ctrl/rtl/adc_ctrl_intr.sv
+++ b/hw/ip/adc_ctrl/rtl/adc_ctrl_intr.sv
@@ -89,36 +89,35 @@ module adc_ctrl_intr
     .dst_ack_i(dst_ack)
   );
 
-  // To write into interrupt status register. Note that we're also adding the non-AON interrupt
-  // source cfg_oneshot_done_i at this point.
-  logic [1+NumAonIntrEvents-1:0] intr_events;
-
   // Note that aon_req_hold is a value held in an async domain.
   // aon_req_hold's value should not change until handshake is completed by `prim_sync_reqack`.
   // There is no reason to use `prim_sync_reqack` in this case because that module passes
   // through data only when the direction is src->dst.
-  assign intr_events = {cfg_oneshot_done_i, {NumAonIntrEvents{dst_ack}} & aon_req_hold_q} &
-                       {cfg_oneshot_done_en_i, cfg_intr_trans_en_i, cfg_intr_en_i};
-
-  assign adc_intr_status_o.match.de = |intr_events[7:0];
-  assign adc_intr_status_o.trans.de = intr_events[8];
-  assign adc_intr_status_o.oneshot.de = intr_events[9];
-
-  // since interrupt events are pulsed, when successive events arrive we need to make sure to
-  // hold the previously latched values
-  assign adc_intr_status_o.match.d = intr_events[7:0] | adc_intr_status_i.match.q;
-
-  logic unused_sigs;
-  assign unused_sigs = ^{adc_intr_status_i.oneshot.q,
-                         adc_intr_status_i.trans.q};
+  assign adc_intr_status_o.trans.de = cfg_intr_trans_en_i && dst_ack && aon_req_hold_q[8];
   assign adc_intr_status_o.trans.d = 1'b1;
+  // Since interrupt events are pulsed, when successive events arrive we need to make sure to
+  // hold the previously latched values
+  logic [NumAdcFilter-1:0] match_events;
+  assign match_events = cfg_intr_en_i & {NumAdcFilter{dst_ack}} & aon_req_hold_q[NumAdcFilter-1:0];
+  assign adc_intr_status_o.match.de = |match_events;
+  assign adc_intr_status_o.match.d = match_events | adc_intr_status_i.match.q;
+  // Note that we're also adding the non-AON interrupt source cfg_oneshot_done_i at this point.
+  assign adc_intr_status_o.oneshot.de = cfg_oneshot_done_i && cfg_oneshot_done_en_i;
   assign adc_intr_status_o.oneshot.d = 1'b1;
 
+  logic status_irq_value;
+  assign status_irq_value = |{adc_intr_status_i.oneshot.q,
+                              adc_intr_status_i.trans.q,
+                              adc_intr_status_i.match.q};
+
   // instantiate interrupt hardware primitive
-  prim_intr_hw #(.Width(1)) i_adc_ctrl_intr_o (
+  prim_intr_hw #(
+    .Width(1),
+    .IntrT("Status")
+  ) i_adc_ctrl_intr_o (
     .clk_i(clk_i),
     .rst_ni(rst_ni),
-    .event_intr_i           (|intr_events),
+    .event_intr_i           (status_irq_value),
     .reg2hw_intr_enable_q_i (intr_enable_i.q),
     .reg2hw_intr_test_q_i   (intr_test_i.q),
     .reg2hw_intr_test_qe_i  (intr_test_i.qe),
diff --git a/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_pkg.sv b/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_pkg.sv
index 24528bdbeec85..357c301051e14 100644
--- a/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_pkg.sv
+++ b/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_pkg.sv
@@ -259,7 +259,7 @@ package adc_ctrl_reg_pkg;
 
   // Reset values for hqbdxt registers and their fields
   parameter logic [0:0] ADC_CTRL_INTR_TEST_RESVAL = 1'h 0;
-  parameter logic [0:0] ADC_CTRL_INTR_TEST_MATCH_DONE_RESVAL = 1'h 0;
+  parameter logic [0:0] ADC_CTRL_INTR_TEST_MATCH_PENDING_RESVAL = 1'h 0;
   parameter logic [0:0] ADC_CTRL_ALERT_TEST_RESVAL = 1'h 0;
   parameter logic [0:0] ADC_CTRL_ALERT_TEST_FATAL_FAULT_RESVAL = 1'h 0;
   parameter logic [4:0] ADC_CTRL_ADC_FSM_STATE_RESVAL = 5'h 0;
diff --git a/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_top.sv b/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_top.sv
index d112cd5c442d7..e35fd77ddac6e 100644
--- a/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_top.sv
+++ b/hw/ip/adc_ctrl/rtl/adc_ctrl_reg_top.sv
@@ -123,9 +123,7 @@ module adc_ctrl_reg_top (
   // Define SW related signals
   // Format: <reg>_<field>_{wd|we|qs}
   //        or <reg>_{wd|we|qs} if field == 1 or 0
-  logic intr_state_we;
   logic intr_state_qs;
-  logic intr_state_wd;
   logic intr_enable_we;
   logic intr_enable_qs;
   logic intr_enable_wd;
@@ -1356,7 +1354,7 @@ module adc_ctrl_reg_top (
   // R[intr_state]: V(False)
   prim_subreg #(
     .DW      (1),
-    .SwAccess(prim_subreg_pkg::SwAccessW1C),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
     .RESVAL  (1'h0),
     .Mubi    (1'b0)
   ) u_intr_state (
@@ -1364,8 +1362,8 @@ module adc_ctrl_reg_top (
     .rst_ni  (rst_ni),
 
     // from register interface
-    .we     (intr_state_we),
-    .wd     (intr_state_wd),
+    .we     (1'b0),
+    .wd     ('0),
 
     // from internal hardware
     .de     (hw2reg.intr_state.de),
@@ -4050,9 +4048,6 @@ module adc_ctrl_reg_top (
   end
 
   // Generate write-enables
-  assign intr_state_we = addr_hit[0] & reg_we & !reg_error;
-
-  assign intr_state_wd = reg_wdata[0];
   assign intr_enable_we = addr_hit[1] & reg_we & !reg_error;
 
   assign intr_enable_wd = reg_wdata[0];
@@ -4180,7 +4175,7 @@ module adc_ctrl_reg_top (
   // Assign write-enables to checker logic vector.
   always_comb begin
     reg_we_check = '0;
-    reg_we_check[0] = intr_state_we;
+    reg_we_check[0] = 1'b0;
     reg_we_check[1] = intr_enable_we;
     reg_we_check[2] = intr_test_we;
     reg_we_check[3] = alert_test_we;
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 462e7ed064ca3..4fd7157eb1cc4 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -14287,11 +14287,11 @@
       default_val: false
     }
     {
-      name: adc_ctrl_aon_match_done
+      name: adc_ctrl_aon_match_pending
       width: 1
       type: interrupt
       module_name: adc_ctrl_aon
-      intr_type: IntrType.Event
+      intr_type: IntrType.Status
       default_val: false
     }
     {
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index 4c805c33c587b..fe2840270b137 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -489,7 +489,7 @@ module top_earlgrey #(
   logic intr_usbdev_av_setup_empty;
   logic intr_pwrmgr_aon_wakeup;
   logic intr_sysrst_ctrl_aon_event_detected;
-  logic intr_adc_ctrl_aon_match_done;
+  logic intr_adc_ctrl_aon_match_pending;
   logic intr_aon_timer_aon_wkup_timer_expired;
   logic intr_aon_timer_aon_wdog_timer_bark;
   logic intr_sensor_ctrl_aon_io_status_change;
@@ -1871,7 +1871,7 @@ module top_earlgrey #(
   ) u_adc_ctrl_aon (
 
       // Interrupt
-      .intr_match_done_o (intr_adc_ctrl_aon_match_done),
+      .intr_match_pending_o (intr_adc_ctrl_aon_match_pending),
       // [28]: fatal_fault
       .alert_tx_o  ( alert_tx[28:28] ),
       .alert_rx_i  ( alert_rx[28:28] ),
@@ -2661,7 +2661,7 @@ module top_earlgrey #(
       intr_sensor_ctrl_aon_io_status_change, // IDs [154 +: 1]
       intr_aon_timer_aon_wdog_timer_bark, // IDs [153 +: 1]
       intr_aon_timer_aon_wkup_timer_expired, // IDs [152 +: 1]
-      intr_adc_ctrl_aon_match_done, // IDs [151 +: 1]
+      intr_adc_ctrl_aon_match_pending, // IDs [151 +: 1]
       intr_sysrst_ctrl_aon_event_detected, // IDs [150 +: 1]
       intr_pwrmgr_aon_wakeup, // IDs [149 +: 1]
       intr_usbdev_av_setup_empty, // IDs [148 +: 1]
diff --git a/hw/top_earlgrey/sw/autogen/chip/top_earlgrey.rs b/hw/top_earlgrey/sw/autogen/chip/top_earlgrey.rs
index 42895729eea79..de03493dd1067 100644
--- a/hw/top_earlgrey/sw/autogen/chip/top_earlgrey.rs
+++ b/hw/top_earlgrey/sw/autogen/chip/top_earlgrey.rs
@@ -1165,8 +1165,8 @@ pub enum PlicIrqId {
     PwrmgrAonWakeup = 149,
     /// sysrst_ctrl_aon_event_detected
     SysrstCtrlAonEventDetected = 150,
-    /// adc_ctrl_aon_match_done
-    AdcCtrlAonMatchDone = 151,
+    /// adc_ctrl_aon_match_pending
+    AdcCtrlAonMatchPending = 151,
     /// aon_timer_aon_wkup_timer_expired
     AonTimerAonWkupTimerExpired = 152,
     /// aon_timer_aon_wdog_timer_bark
@@ -1384,7 +1384,7 @@ impl TryFrom<u32> for PlicIrqId {
             148 => Ok(Self::UsbdevAvSetupEmpty),
             149 => Ok(Self::PwrmgrAonWakeup),
             150 => Ok(Self::SysrstCtrlAonEventDetected),
-            151 => Ok(Self::AdcCtrlAonMatchDone),
+            151 => Ok(Self::AdcCtrlAonMatchPending),
             152 => Ok(Self::AonTimerAonWkupTimerExpired),
             153 => Ok(Self::AonTimerAonWdogTimerBark),
             154 => Ok(Self::SensorCtrlAonIoStatusChange),
@@ -2042,7 +2042,7 @@ pub const PLIC_INTERRUPT_FOR_PERIPHERAL: [PlicPeripheral; 182] = [
     PlicPeripheral::PwrmgrAon,
     // SysrstCtrlAonEventDetected -> PlicPeripheral::SysrstCtrlAon
     PlicPeripheral::SysrstCtrlAon,
-    // AdcCtrlAonMatchDone -> PlicPeripheral::AdcCtrlAon
+    // AdcCtrlAonMatchPending -> PlicPeripheral::AdcCtrlAon
     PlicPeripheral::AdcCtrlAon,
     // AonTimerAonWkupTimerExpired -> PlicPeripheral::AonTimerAon
     PlicPeripheral::AonTimerAon,
diff --git a/hw/top_earlgrey/sw/autogen/top_earlgrey.c b/hw/top_earlgrey/sw/autogen/top_earlgrey.c
index e8a88e4031b70..14880c1f42012 100644
--- a/hw/top_earlgrey/sw/autogen/top_earlgrey.c
+++ b/hw/top_earlgrey/sw/autogen/top_earlgrey.c
@@ -163,7 +163,7 @@ const top_earlgrey_plic_peripheral_t
   [kTopEarlgreyPlicIrqIdUsbdevAvSetupEmpty] = kTopEarlgreyPlicPeripheralUsbdev,
   [kTopEarlgreyPlicIrqIdPwrmgrAonWakeup] = kTopEarlgreyPlicPeripheralPwrmgrAon,
   [kTopEarlgreyPlicIrqIdSysrstCtrlAonEventDetected] = kTopEarlgreyPlicPeripheralSysrstCtrlAon,
-  [kTopEarlgreyPlicIrqIdAdcCtrlAonMatchDone] = kTopEarlgreyPlicPeripheralAdcCtrlAon,
+  [kTopEarlgreyPlicIrqIdAdcCtrlAonMatchPending] = kTopEarlgreyPlicPeripheralAdcCtrlAon,
   [kTopEarlgreyPlicIrqIdAonTimerAonWkupTimerExpired] = kTopEarlgreyPlicPeripheralAonTimerAon,
   [kTopEarlgreyPlicIrqIdAonTimerAonWdogTimerBark] = kTopEarlgreyPlicPeripheralAonTimerAon,
   [kTopEarlgreyPlicIrqIdSensorCtrlAonIoStatusChange] = kTopEarlgreyPlicPeripheralSensorCtrlAon,
diff --git a/hw/top_earlgrey/sw/autogen/top_earlgrey.h b/hw/top_earlgrey/sw/autogen/top_earlgrey.h
index 5f0d64c74cd6f..2802b1d262bdd 100644
--- a/hw/top_earlgrey/sw/autogen/top_earlgrey.h
+++ b/hw/top_earlgrey/sw/autogen/top_earlgrey.h
@@ -1166,7 +1166,7 @@ typedef enum top_earlgrey_plic_irq_id {
   kTopEarlgreyPlicIrqIdUsbdevAvSetupEmpty = 148, /**< usbdev_av_setup_empty */
   kTopEarlgreyPlicIrqIdPwrmgrAonWakeup = 149, /**< pwrmgr_aon_wakeup */
   kTopEarlgreyPlicIrqIdSysrstCtrlAonEventDetected = 150, /**< sysrst_ctrl_aon_event_detected */
-  kTopEarlgreyPlicIrqIdAdcCtrlAonMatchDone = 151, /**< adc_ctrl_aon_match_done */
+  kTopEarlgreyPlicIrqIdAdcCtrlAonMatchPending = 151, /**< adc_ctrl_aon_match_pending */
   kTopEarlgreyPlicIrqIdAonTimerAonWkupTimerExpired = 152, /**< aon_timer_aon_wkup_timer_expired */
   kTopEarlgreyPlicIrqIdAonTimerAonWdogTimerBark = 153, /**< aon_timer_aon_wdog_timer_bark */
   kTopEarlgreyPlicIrqIdSensorCtrlAonIoStatusChange = 154, /**< sensor_ctrl_aon_io_status_change */
diff --git a/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.c b/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.c
index 3e984b2e0f394..e9a26d0e4c439 100644
--- a/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.c
+++ b/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.c
@@ -54,8 +54,8 @@ dif_result_t dif_adc_ctrl_alert_force(const dif_adc_ctrl_t *adc_ctrl,
 static bool adc_ctrl_get_irq_bit_index(dif_adc_ctrl_irq_t irq,
                                        bitfield_bit32_index_t *index_out) {
   switch (irq) {
-    case kDifAdcCtrlIrqMatchDone:
-      *index_out = ADC_CTRL_INTR_COMMON_MATCH_DONE_BIT;
+    case kDifAdcCtrlIrqMatchPending:
+      *index_out = ADC_CTRL_INTR_COMMON_MATCH_PENDING_BIT;
       break;
     default:
       return false;
@@ -65,14 +65,15 @@ static bool adc_ctrl_get_irq_bit_index(dif_adc_ctrl_irq_t irq,
 }
 
 static dif_irq_type_t irq_types[] = {
-    kDifIrqTypeEvent,
+    kDifIrqTypeStatus,
 };
 
 OT_WARN_UNUSED_RESULT
 dif_result_t dif_adc_ctrl_irq_get_type(const dif_adc_ctrl_t *adc_ctrl,
                                        dif_adc_ctrl_irq_t irq,
                                        dif_irq_type_t *type) {
-  if (adc_ctrl == NULL || type == NULL || irq == kDifAdcCtrlIrqMatchDone + 1) {
+  if (adc_ctrl == NULL || type == NULL ||
+      irq == kDifAdcCtrlIrqMatchPending + 1) {
     return kDifBadArg;
   }
 
diff --git a/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.h b/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.h
index e2d8d070b734a..62d5607d85efb 100644
--- a/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.h
+++ b/sw/device/lib/dif/autogen/dif_adc_ctrl_autogen.h
@@ -78,9 +78,9 @@ dif_result_t dif_adc_ctrl_alert_force(const dif_adc_ctrl_t *adc_ctrl,
  */
 typedef enum dif_adc_ctrl_irq {
   /**
-   * ADC match or measurement event done
+   * ADC match or measurement event has occurred
    */
-  kDifAdcCtrlIrqMatchDone = 0,
+  kDifAdcCtrlIrqMatchPending = 0,
 } dif_adc_ctrl_irq_t;
 
 /**

PATCH_EOF
