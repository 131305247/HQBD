#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/edn/dv/edn_sim_cfg.hjson b/hw/ip/edn/dv/edn_sim_cfg.hjson
index c3011d3029c4d..23b5c9d784272 100644
--- a/hw/ip/edn/dv/edn_sim_cfg.hjson
+++ b/hw/ip/edn/dv/edn_sim_cfg.hjson
@@ -95,6 +95,7 @@
       name: edn_alert
       uvm_test: edn_alert_test
       uvm_test_seq: edn_alert_vseq
+      reseed: 200
     }
 
     {
diff --git a/hw/ip/edn/dv/env/seq_lib/edn_alert_vseq.sv b/hw/ip/edn/dv/env/seq_lib/edn_alert_vseq.sv
index f5c785fbccc0b..2c73f11780a1a 100644
--- a/hw/ip/edn/dv/env/seq_lib/edn_alert_vseq.sv
+++ b/hw/ip/edn/dv/env/seq_lib/edn_alert_vseq.sv
@@ -31,12 +31,22 @@ class edn_alert_vseq extends edn_base_vseq;
   endtask
 
   task test_edn_cs_hw_sts_alert();
-    string state_path;
+    string state_path, state_path_current, state_path_next;
     state_e exp_state;
     bit [31:0] exp_cmd_sts;
     bit send_generate;
-    bit state_reached_during_cs_handshake;
-    state_path = cfg.edn_vif.sm_err_path("edn_main_sm_next");
+    bit ack_err_during_hs = 1'b0;
+    bit ack_err_before_hs = 1'b0;
+    bit ack_err_after_hs = 1'b0;
+    bit valid_d;
+    bit valid, ready;
+    bit [31:0] hw_cmd_sts_prev;
+    bit [CMD_TYPE_SIZE-1:0] cmd_type_prev;
+    bit auto_mode_prev;
+    bit precise;
+    csrng_pkg::acmd_e exp_cmd_type;
+    state_path_current = cfg.edn_vif.sm_err_path("edn_main_sm");
+    state_path_next = cfg.edn_vif.sm_err_path("edn_main_sm_next");
     // Re-randomize config without invalid mubi values and without clearing the FIFOs.
     cfg.use_invalid_mubi  = 0;
     cfg.cmd_fifo_rst_pct  = 0;
@@ -44,6 +54,10 @@ class edn_alert_vseq extends edn_base_vseq;
 
     `DV_CHECK_STD_RANDOMIZE_WITH_FATAL(endpoint_port,
                                        endpoint_port inside { [0:cfg.num_endpoints - 1] };)
+    `DV_CHECK_STD_RANDOMIZE_FATAL(precise)
+    // When triggering ack errors precisely, trigger on the next state. The agent used for
+    // triggering the ack error has a latency of one clock cycle.
+    state_path = precise ? state_path_next : state_path_current;
 
     m_endpoint_pull_seq = push_pull_host_seq#(edn_pkg::FIPS_ENDPOINT_BUS_WIDTH)::type_id::
         create("m_endpoint_pull_seq");
@@ -78,7 +92,7 @@ class edn_alert_vseq extends edn_base_vseq;
     fork
       `DV_SPINWAIT(
         `uvm_info(`gfn, $sformatf("Waiting for main_sm to reach state %s",
-                                  exp_state.name()), UVM_HIGH)
+                                  exp_state.name()), UVM_MEDIUM)
         forever begin
           uvm_hdl_data_t val;
           state_e act_state;
@@ -87,17 +101,71 @@ class edn_alert_vseq extends edn_base_vseq;
           act_state = state_e'(val);
           if (act_state == exp_state) break;
         end
-        `uvm_info(`gfn, $sformatf("State reached"), UVM_HIGH)
+        `uvm_info(`gfn, $sformatf("State %s reached", exp_state.name()), UVM_MEDIUM)
+        // In case, we're waiting for a valid/ready handshake or if we're about to start a new
+        // handshake, wait for the handshake to complete before forcing an ack error. Otherwise,
+        // the valid/ready handshake may overwrite the just recorded rsp_sts_err.
+        if (!uvm_hdl_read("tb.dut.u_edn_core.cs_cmd_req_vld_out_d", valid_d)) begin
+          `uvm_fatal(`gfn, "failed to read u_edn_core.cs_cmd_req_vld_out_d");
+        end
+        if (!uvm_hdl_read("tb.dut.csrng_cmd_o.csrng_req_valid", valid)) begin
+          `uvm_fatal(`gfn, "failed to read csrng_cmd_o.csrng_req_valid");
+        end
+        if (!uvm_hdl_read("tb.dut.csrng_cmd_i.csrng_req_ready", ready)) begin
+          `uvm_fatal(`gfn, "failed to read csrng_cmd_i.csrng_req_ready");
+        end
+        `uvm_info(`gfn, $sformatf("Triggering ack error precisely? %d", precise), UVM_MEDIUM)
+        if (!precise) begin
+          // The err ack isn't inserted precisely in the expected state as we want to wait for
+          // outstanding handshakes to finish first.
+          if (valid || valid_d) begin
+            `uvm_info(`gfn, "Waiting for outstandind valid/ready handshake to finish first",
+                UVM_MEDIUM)
+            forever begin
+              if (!uvm_hdl_read("tb.dut.csrng_cmd_o.csrng_req_valid", valid) ||
+                  !uvm_hdl_read("tb.dut.csrng_cmd_i.csrng_req_ready", ready)) begin
+                `uvm_fatal(`gfn, "failed to read valid/ready");
+              end
+              if (valid && ready) begin
+                break;
+              end else begin
+                cfg.clk_rst_vif.wait_n_clks(1);
+              end
+            end
+            ack_err_after_hs = 1'b1;
+          end else begin
+            `uvm_info(`gfn, "No outstandind valid/ready handshake", UVM_MEDIUM)
+            ack_err_before_hs = 1'b1;
+          end
+        end else begin
+          // We insert the err ack precisely now.
+          ack_err_after_hs = valid && ready;
+          ack_err_before_hs = ack_err_after_hs ? 1'b0 : 1'b1;
+        end
+        // Back up the previous value of hw_cmd_sts for the prediction.
+        csr_rd(.ptr(ral.hw_cmd_sts), .value(hw_cmd_sts_prev), .backdoor(1));
+        cmd_type_prev = hw_cmd_sts_prev[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type];
+        auto_mode_prev = hw_cmd_sts_prev[hw_cmd_auto_mode];
         // The next acknowledgement should return an error status.
         cfg.m_csrng_agent_cfg.rsp_sts_err = cfg.which_cmd_sts_err;
         cfg.m_csrng_agent_cfg.cmd_zero_delays = 1;
         cfg.m_csrng_agent_cfg.cmd_force_ack = 1;
-        cfg.clk_rst_vif.wait_n_clks(2);
-        // If the state was reached during the handshake,
-        // the hw_cmd_type in hw_cmd_sts should not have been recorded yet.
-        state_reached_during_cs_handshake =
-            cfg.m_csrng_agent_cfg.vif.mon_cb.cmd_req.csrng_req_valid &&
-            cfg.m_csrng_agent_cfg.vif.mon_cb.cmd_rsp.csrng_req_ready;
+        cfg.clk_rst_vif.wait_n_clks(1);
+        if (precise) begin
+          if (!uvm_hdl_read("tb.dut.csrng_cmd_o.csrng_req_valid", valid) ||
+              !uvm_hdl_read("tb.dut.csrng_cmd_i.csrng_req_ready", ready)) begin
+            `uvm_fatal(`gfn, "failed to read valid/ready");
+          end
+          ack_err_during_hs = valid && ready;
+          ack_err_before_hs = ack_err_during_hs ? 1'b0 : ack_err_before_hs;
+        end
+        // Reintroduce delays for CSRNG acknowledgements and stop forcing the acknowledgement.
+        cfg.m_csrng_agent_cfg.cmd_zero_delays = 0;
+        cfg.m_csrng_agent_cfg.cmd_force_ack = 0;
+        // From now on we want the CSRNG status responses to be valid again.
+        cfg.m_csrng_agent_cfg.rsp_sts_err = csrng_pkg::CMD_STS_SUCCESS;
+        `uvm_info(`gfn, $sformatf("before %d, during %d, after %d",
+            ack_err_before_hs, ack_err_during_hs, ack_err_after_hs), UVM_MEDIUM)
       )
     join_none
 
@@ -139,64 +207,84 @@ class edn_alert_vseq extends edn_base_vseq;
     // If the expected state is AutoLoadIns or AutoFirstAckWait we are expecting a SW command
     // status failure instead of a HW command status failure.
     if (exp_state inside {AutoLoadIns, AutoFirstAckWait}) begin
+      `uvm_info(`gfn, "Backdoor polling sw_cmd_sts for error", UVM_MEDIUM)
       csr_spinwait(.ptr(ral.sw_cmd_sts.cmd_sts), .exp_data(cfg.which_cmd_sts_err), .backdoor(1'b1));
       exp_cmd_sts[hw_cmd_sts+CMD_STS_SIZE-1:hw_cmd_sts] = csrng_pkg::CMD_STS_SUCCESS;
       exp_cmd_sts[hw_cmd_ack] = 1'b0;
     end else begin
+      `uvm_info(`gfn, "Backdoor polling hw_cmd_sts for error", UVM_MEDIUM)
       csr_spinwait(.ptr(ral.hw_cmd_sts.cmd_sts), .exp_data(cfg.which_cmd_sts_err), .backdoor(1'b1));
       exp_cmd_sts[hw_cmd_sts+CMD_STS_SIZE-1:hw_cmd_sts] = cfg.which_cmd_sts_err;
       exp_cmd_sts[hw_cmd_ack] = 1'b1;
     end
     cfg.clk_rst_vif.wait_clks(10);
+
     // Expect the csrng_ack_err bit to be set in the recov_alert_sts register.
+    `uvm_info(`gfn, "Checking recov_alert_sts for error", UVM_MEDIUM)
     exp_recov_alert_sts = 32'b0;
     exp_recov_alert_sts[csrng_ack_err] = 1;
     csr_rd_check(.ptr(ral.recov_alert_sts), .compare_value(exp_recov_alert_sts));
+
     // Check the hw_cmd_sts.
+    `uvm_info(`gfn, "Checking hw_cmd_sts for error", UVM_MEDIUM)
     exp_cmd_sts[hw_cmd_boot_mode] =
-        (exp_state == BootLoadIns)       ? 1'b0 :
-        (exp_state == BootInsAckWait) && !state_reached_during_cs_handshake ? 1'b0 :
-        (cfg.boot_req_mode == MuBi4True) ? 1'b1 : 1'b0;
+        (exp_state == BootLoadIns)                                    ? 1'b0 :
+        (exp_state == BootInsAckWait) && precise && ack_err_before_hs ? 1'b0 :
+        (cfg.boot_req_mode == MuBi4True)                              ? 1'b1 : 1'b0;
     exp_cmd_sts[hw_cmd_auto_mode] =
-        (exp_state inside {AutoLoadIns, AutoFirstAckWait, AutoDispatch, AutoCaptGenCnt}) ? 1'b0 :
-        (exp_state == AutoSendGenCmd) && !state_reached_during_cs_handshake ? 1'b0 :
-        (cfg.auto_req_mode == MuBi4True) ? 1'b1 : 1'b0;
+        // auto_mode_q is set upon the first Generate in auto mode.
+        (exp_state inside {AutoLoadIns, AutoFirstAckWait, AutoDispatch}) ? 1'b0           :
+        (exp_state == AutoCaptGenCnt) && precise && ack_err_before_hs    ? auto_mode_prev :
+        (exp_state == AutoSendGenCmd) && precise && ack_err_before_hs    ? auto_mode_prev :
+        // Boot mode takes precedence over auto mode.
+        (cfg.auto_req_mode == MuBi4True) &&
+            (cfg.boot_req_mode == MuBi4False)                            ? 1'b1           : 1'b0;
 
     unique case (exp_state)
-      BootLoadIns, AutoLoadIns, AutoFirstAckWait, AutoDispatch, AutoCaptGenCnt: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] = csrng_pkg::INV;
+      BootLoadIns: begin
+        // The Instantiate command in boot mode isn't actually sent out in this state.
+        exp_cmd_type = csrng_pkg::INV;
       end
       BootInsAckWait: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] =
-            state_reached_during_cs_handshake ? csrng_pkg::INS : csrng_pkg::INV;
+        exp_cmd_type = precise && ack_err_before_hs ? csrng_pkg::INV : csrng_pkg::INS;
       end
-      BootLoadGen: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] = csrng_pkg::INS;
+      AutoLoadIns,
+      AutoFirstAckWait,
+      AutoDispatch: begin
+        // The Instantiate command in auto mode is software driven.
+        exp_cmd_type = csrng_pkg::INV;
       end
+      BootLoadGen,
       BootGenAckWait: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] =
-            state_reached_during_cs_handshake ? csrng_pkg::GEN : csrng_pkg::INS;
+        exp_cmd_type = ack_err_during_hs || ack_err_after_hs ? csrng_pkg::GEN : cmd_type_prev;
       end
-      BootPulse, BootDone, BootLoadUni, AutoAckWait, AutoCaptReseedCnt: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] = csrng_pkg::GEN;
+      BootPulse,
+      BootDone: begin
+        exp_cmd_type = csrng_pkg::GEN;
       end
+      AutoCaptGenCnt,
       AutoSendGenCmd: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] =
-            state_reached_during_cs_handshake ? csrng_pkg::GEN : csrng_pkg::INV;
+        exp_cmd_type = ack_err_during_hs || ack_err_after_hs ? csrng_pkg::GEN : cmd_type_prev;
       end
+      AutoCaptReseedCnt,
       AutoSendReseedCmd: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] =
-            state_reached_during_cs_handshake ? csrng_pkg::RES : csrng_pkg::GEN;
+        exp_cmd_type = ack_err_during_hs || ack_err_after_hs ? csrng_pkg::RES : cmd_type_prev;
+      end
+      AutoAckWait: begin
+        exp_cmd_type = precise && ack_err_after_hs ? csrng_pkg::GEN : cmd_type_prev;
+      end
+      BootLoadUni: begin
+        // The Uninstantiate command in boot mode isn't actually sent out in this state.
+        exp_cmd_type = csrng_pkg::GEN;
       end
       BootUniAckWait: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] =
-            state_reached_during_cs_handshake ? csrng_pkg::UNI : csrng_pkg::GEN;
+        exp_cmd_type = precise && ack_err_before_hs ? csrng_pkg::GEN : csrng_pkg::UNI;
       end
       default: begin
-        exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] = csrng_pkg::INV;
+        exp_cmd_type = csrng_pkg::INV;
       end
     endcase
-
+    exp_cmd_sts[hw_cmd_type+CMD_TYPE_SIZE-1:hw_cmd_type] = {exp_cmd_type};
     csr_rd_check(.ptr(ral.hw_cmd_sts), .compare_value(exp_cmd_sts));
     // If coverage is enabled, record the values of the hw_cmd_sts register.
     if (cfg.en_cov) begin
@@ -206,8 +294,10 @@ class edn_alert_vseq extends edn_base_vseq;
           .cmd_ack(exp_cmd_sts[hw_cmd_ack]),
           .acmd(csrng_pkg::acmd_e'(exp_cmd_sts[hw_cmd_type+:CMD_TYPE_SIZE])));
     end
+
     // Check the sw_cmd_sts. If the expected state is AutoLoadIns or AutoFirstAckWait
     // we are expecting a SW command status failure instead of a HW command status failure.
+    `uvm_info(`gfn, "Checking sw_cmd_sts for error", UVM_MEDIUM)
     exp_cmd_sts = '0;
     if (exp_state inside {AutoLoadIns, AutoFirstAckWait}) begin
       exp_cmd_sts[sw_cmd_sts+CMD_STS_SIZE-1:sw_cmd_sts] = cfg.which_cmd_sts_err;
@@ -218,19 +308,18 @@ class edn_alert_vseq extends edn_base_vseq;
     exp_cmd_sts[sw_cmd_rdy] = 1'b0;
     exp_cmd_sts[sw_cmd_reg_rdy] = 1'b0;
     csr_rd_check(.ptr(ral.sw_cmd_sts), .compare_value(exp_cmd_sts));
+
     // Check if the current main SM state is RejectCsrngEntropy.
+    `uvm_info(`gfn, "Checking main SM state for RejectCsrngEntropy", UVM_MEDIUM)
     csr_rd_check(.ptr(ral.main_sm_state), .compare_value(edn_pkg::RejectCsrngEntropy));
-    // Reintroduce delays for CSRNG acknowledgements and stop forcing the acknowledgement.
-    cfg.m_csrng_agent_cfg.cmd_zero_delays = 0;
-    cfg.m_csrng_agent_cfg.cmd_force_ack = 0;
+
     // See if we can request some data if the generate has been issued.
     if (send_generate) begin
       m_endpoint_pull_seq.num_trans =
           csrng_pkg::GENBITS_BUS_WIDTH/edn_pkg::ENDPOINT_BUS_WIDTH;
       m_endpoint_pull_seq.start(p_sequencer.endpoint_sequencer_h[endpoint_port]);
     end
-    // From now on we want the CSRNG status responses to be valid again.
-    cfg.m_csrng_agent_cfg.rsp_sts_err = csrng_pkg::CMD_STS_SUCCESS;
+
     // Force the genbits valid signal to high and verify that the EDN does not accept
     // any further genbits.
     `DV_SPINWAIT_EXIT(`DV_CHECK(uvm_hdl_force(cfg.edn_vif.genbits_valid_path(), 1'b1));
@@ -242,6 +331,7 @@ class edn_alert_vseq extends edn_base_vseq;
     // Clear the genbits user data to prepare for the next test.
     cfg.m_csrng_agent_cfg.m_genbits_push_agent_cfg.clear_h_user_data();
     // Disable the EDN to prepare for the next test.
+    `uvm_info(`gfn, "Disabling EDN for the next test", UVM_MEDIUM)
     value = {prim_mubi_pkg::MuBi4False,  // edn_enable
              prim_mubi_pkg::MuBi4False,  // boot_req_mode
              prim_mubi_pkg::MuBi4False,  // auto_req_mode
diff --git a/hw/ip/edn/rtl/edn_core.sv b/hw/ip/edn/rtl/edn_core.sv
index 3c2ed80506745..d3bf02c9772a8 100644
--- a/hw/ip/edn/rtl/edn_core.sv
+++ b/hw/ip/edn/rtl/edn_core.sv
@@ -103,6 +103,7 @@ module edn_core import edn_pkg::*;
   logic                    send_gencmd, send_gencmd_gated;
   logic                    cs_cmd_handshake, gencmd_handshake, rescmd_handshake;
   logic                    cs_hw_cmd_handshake;
+  logic                    cs_hw_cmd_handshake_1st;
   logic                    main_sm_idle;
   logic                    cmd_sent;
   logic                    boot_wr_ins_cmd;
@@ -201,6 +202,7 @@ module edn_core import edn_pkg::*;
   logic                               cs_cmd_req_vld_q, cs_cmd_req_vld_d;
   logic [31:0]                        cs_cmd_req_out_q, cs_cmd_req_out_d;
   logic                               cs_cmd_req_vld_out_q, cs_cmd_req_vld_out_d;
+  logic                               cs_cmd_req_vld_hold_q, cs_cmd_req_vld_hold_d;
   logic [RescmdFifoIdxWidth-1:0]      cmd_fifo_cnt_q, cmd_fifo_cnt_d;
   logic                               csrng_fips_q, csrng_fips_d;
   logic [NumEndPoints-1:0]            edn_fips_q, edn_fips_d;
@@ -215,6 +217,7 @@ module edn_core import edn_pkg::*;
                                       auto_mode_q, auto_mode_d;
   logic [3:0]                         cmd_type_q, cmd_type_d;
   logic                               cmd_reg_rdy_d, cmd_reg_rdy_q;
+  logic                               cmd_hdr_busy_d, cmd_hdr_busy_q;
 
   always_ff @(posedge clk_i or negedge rst_ni)
     if (!rst_ni) begin
@@ -222,6 +225,7 @@ module edn_core import edn_pkg::*;
       cs_cmd_req_vld_q  <= '0;
       cs_cmd_req_out_q  <= '0;
       cs_cmd_req_vld_out_q  <= '0;
+      cs_cmd_req_vld_hold_q <= '0;
       cmd_fifo_cnt_q <= '0;
       csrng_fips_q <= '0;
       edn_fips_q <= '0;
@@ -235,11 +239,13 @@ module edn_core import edn_pkg::*;
       auto_mode_q   <= '0;
       cmd_type_q   <= {1'b0, csrng_pkg::INV};
       cmd_reg_rdy_q   <= '0;
+      cmd_hdr_busy_q <= 1'b0;
     end else begin
       cs_cmd_req_q  <= cs_cmd_req_d;
       cs_cmd_req_vld_q  <= cs_cmd_req_vld_d;
       cs_cmd_req_out_q <= cs_cmd_req_out_d;
       cs_cmd_req_vld_out_q <= cs_cmd_req_vld_out_d;
+      cs_cmd_req_vld_hold_q <= cs_cmd_req_vld_hold_d;
       cmd_fifo_cnt_q <= cmd_fifo_cnt_d;
       csrng_fips_q <= csrng_fips_d;
       edn_fips_q <= edn_fips_d;
@@ -254,6 +260,7 @@ module edn_core import edn_pkg::*;
       auto_mode_q   <= auto_mode_d;
       cmd_type_q   <= cmd_type_d;
       cmd_reg_rdy_q   <= cmd_reg_rdy_d;
+      cmd_hdr_busy_q <= cmd_hdr_busy_d;
     end
 
   //--------------------------------------------
@@ -531,8 +538,15 @@ module edn_core import edn_pkg::*;
          (cs_cmd_req_vld_q && !cs_cmd_handshake) ? cs_cmd_req_q :
          cs_cmd_req_out_q;
 
+  // Hold the valid until completing the valid/ready handshake. This is required to not violate
+  // the valid/ready protocol in case of acknowledgement errors received from CSRNG.
+  assign cs_cmd_req_vld_hold_d =
+         (!edn_enable_fo[CsrngCmdReqValidOut]) ? 1'b0 :
+         (cs_cmd_req_vld_hold_q || cs_cmd_req_vld_out_q) && !csrng_cmd_i.csrng_req_ready;
+
   // The cs_cmd_req_vld_out register handles the valid signal that is sent along with
-  // cs_cmd_req_out.
+  // cs_cmd_req_out. Unless EDN is disabled, the valid must not be dropped before seeing the
+  // ready.
   assign cs_cmd_req_vld_out_d =
          (!edn_enable_fo[CsrngCmdReqValidOut]) ? '0 :
          cmd_sent ? '0 :
@@ -541,7 +555,8 @@ module edn_core import edn_pkg::*;
          cs_cmd_req_vld_q && !cs_cmd_handshake;
 
   // drive outputs
-  assign csrng_cmd_o.csrng_req_valid = cs_cmd_req_vld_out_q && !reject_csrng_entropy;
+  assign csrng_cmd_o.csrng_req_valid =
+         (cs_cmd_req_vld_out_q && !reject_csrng_entropy) || cs_cmd_req_vld_hold_q;
   assign csrng_cmd_o.csrng_req_bus = cs_cmd_req_out_q;
 
   // Accept a new command only if no command is currently being written to SW_CMD_REQ
@@ -597,44 +612,56 @@ module edn_core import edn_pkg::*;
   assign main_sm_idle = (edn_main_sm_state == Idle);
   assign cs_hw_cmd_handshake = !sw_cmd_mode && csrng_cmd_o.csrng_req_valid &&
                                csrng_cmd_i.csrng_req_ready;
+  assign cs_hw_cmd_handshake_1st = cs_hw_cmd_handshake &&
+                                   ((send_rescmd || capt_rescmd_fifo_cnt ||
+                                     send_gencmd || capt_gencmd_fifo_cnt) ? cmd_hdr_busy_q : 1'b1);
+
   // Set the boot_mode field to one when boot mode is entered and to zero when it is left.
   assign hw2reg.hw_cmd_sts.boot_mode.de = 1'b1;
   assign hw2reg.hw_cmd_sts.boot_mode.d = boot_mode_d;
   assign boot_mode_d = main_sm_done_pulse || main_sm_idle ? 1'b0 :
                        boot_send_ins_cmd && cs_hw_cmd_handshake ? 1'b1 :
                        boot_mode_q;
-  // Set the auto_mode field to one when auto mode is entered and to zero when it is left.
+  // Set the auto_mode field to one when auto mode is entered and to zero when it is left. In case
+  // the first handshake in automode leads to an error, we still set the auto_mode field to know
+  // that the error happened upon entering auto mode.
   assign hw2reg.hw_cmd_sts.auto_mode.de = 1'b1;
   assign hw2reg.hw_cmd_sts.auto_mode.d = auto_mode_d;
   assign auto_mode_d = main_sm_done_pulse || main_sm_idle ? 1'b0 :
                        auto_req_mode_busy && cs_hw_cmd_handshake ? 1'b1 :
                        auto_mode_q;
   // Record the cmd_sts signal each time a hardware command is acknowledged.
-  // Reset it each time a new hardware command is issued.
+  // Reset it each time a new hardware command is issued. In case we saw an error previously,
+  // keep status returned with the error.
   assign hw2reg.hw_cmd_sts.cmd_sts.de = 1'b1;
   assign hw2reg.hw_cmd_sts.cmd_sts.d = csrng_hw_cmd_sts_d;
   assign csrng_hw_cmd_sts_d =
          !edn_enable_fo[HwCmdSts] ? csrng_pkg::CMD_STS_SUCCESS :
          csrng_cmd_i.csrng_rsp_ack && !sw_cmd_mode &&
             !reject_csrng_entropy ? csrng_cmd_i.csrng_rsp_sts :
+         reject_csrng_entropy ? csrng_hw_cmd_sts_q :
          cs_hw_cmd_handshake ? csrng_pkg::CMD_STS_SUCCESS :
          csrng_hw_cmd_sts_q;
   // Set the cmd_ack signal to high whenever a hardware command is acknowledged and set it
-  // to low whenever a new hardware command is issued to the CSRNG.
+  // to low whenever a new hardware command is issued to the CSRNG. Don't clear it in case we saw
+  // an error previously.
   assign hw2reg.hw_cmd_sts.cmd_ack.de = 1'b1;
   assign hw2reg.hw_cmd_sts.cmd_ack.d = csrng_hw_cmd_ack_d;
   assign csrng_hw_cmd_ack_d =
          !edn_enable_fo[HwCmdSts] ? 1'b0 :
          csrng_cmd_i.csrng_rsp_ack && !sw_cmd_mode && !reject_csrng_entropy ? 1'b1 :
+         reject_csrng_entropy ? csrng_hw_cmd_ack_q :
          cs_hw_cmd_handshake ? 1'b0 :
          csrng_hw_cmd_ack_q;
   // Set the cmd_type to the application command type value of the hardware controlled
-  // command issued last.
+  // command issued last. Only the command header but not the additional data matters.
+  // Don't update it in case we saw an error previously.
   assign hw2reg.hw_cmd_sts.cmd_type.de = 1'b1;
   assign hw2reg.hw_cmd_sts.cmd_type.d = cmd_type_d;
   assign cmd_type_d =
          !edn_enable_fo[HwCmdSts] ? {1'b0, csrng_pkg::INV} :
-         cs_hw_cmd_handshake ? cs_cmd_req_out_q[3:0] : cmd_type_q;
+         reject_csrng_entropy ? cmd_type_q :
+         cs_hw_cmd_handshake_1st ? cs_cmd_req_out_q[3:0] : cmd_type_q;
 
   // rescmd fifo
   // SEC_CM: FIFO.CTR.REDUN
@@ -797,6 +824,12 @@ module edn_core import edn_pkg::*;
   assign cmd_sent = (cmd_fifo_cnt_q == RescmdFifoIdxWidth'(1)) &&
                     (gencmd_handshake || rescmd_handshake);
 
+  // Track whether we're currently sending the command header of a hardware Reseed or Generate
+  // command.
+  assign cmd_hdr_busy_d =
+      capt_gencmd_fifo_cnt || capt_rescmd_fifo_cnt ? 1'b1 :
+      cs_hw_cmd_handshake                          ? 1'b0 : cmd_hdr_busy_q;
+
   // SEC_CM: CONFIG.MUBI
   mubi4_t mubi_boot_req_mode;
   assign mubi_boot_req_mode = mubi4_t'(reg2hw.ctrl.boot_req_mode.q);
@@ -966,9 +999,11 @@ module edn_core import edn_pkg::*;
   // Do not accept new genbits into the CSRNG interface genbits FIFO if we are in the alert state
   // due to a CSRNG status error response.
   `ASSERT(CsErrAcceptNoEntropy_A, reject_csrng_entropy |-> packer_cs_push == 0)
-  // Do not issue new commands to the CSRNG if we are in the alert state
-  // due to a CSRNG status error response.
-  `ASSERT(CsErrIssueNoCommands_A, reject_csrng_entropy |-> csrng_cmd_o.csrng_req_valid == 0)
+  // Do not issue new commands to the CSRNG if we are in the alert state due to a CSRNG status
+  // error response. The only exception is if we need to hold the valid to complete a started
+  // handshake.
+  `ASSERT(CsErrIssueNoCommands_A, reject_csrng_entropy |->
+      csrng_cmd_o.csrng_req_valid == 0 || cs_cmd_req_vld_hold_q == 1'b1)
 
   //--------------------------------------------
   // unused signals

PATCH_EOF
