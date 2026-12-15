#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/edn/doc/theory_of_operation.md b/hw/ip/edn/doc/theory_of_operation.md
index 701b010b3f955..51861cd0b5e98 100644
--- a/hw/ip/edn/doc/theory_of_operation.md
+++ b/hw/ip/edn/doc/theory_of_operation.md
@@ -76,6 +76,8 @@ Note that if BOOT_REQ_MODE is asserted the state machine will enter boot-time re
 To issue any new commands other than those stored in the generate or reseed FIFOs, it is important to disable auto request mode, by deasserting the `AUTO_REQ_MODE` field in the [`CTRL`](registers.md#ctrl) register.
 Firmware must then wait until the current command is completed by polling the [`MAIN_SM_STATE`](registers.md#main_sm_state) register.
 Once the state machine returns to the `Idle` or `SWPortMode` states, new firmware-driven commands can be passed to the CSRNG via the [`SW_CMD_REQ`](registers.md#sw_cmd_req) register.
+The generate and reseed FIFOs are reset under four circumstances.
+These circumstances are (a) when the EDN is disabled, (b) when the `SWPortMode` state is entered, (c) when the boot sequence has completed, or (d) when the EDN enters the `Idle` state after it finishes operation in auto mode.
 
 It should be noted that when in auto request mode, no status will be updated that is used for the software port operation once the `instantiate` command has completed.
 If some hang condition were to occur when in this mode, the main state machine debug register should be read to determine if a hang condition is present.
diff --git a/hw/ip/edn/dv/env/edn_env_cfg.sv b/hw/ip/edn/dv/env/edn_env_cfg.sv
index 3222d79ec5d77..ef53fd96a3e5e 100644
--- a/hw/ip/edn/dv/env/edn_env_cfg.sv
+++ b/hw/ip/edn/dv/env/edn_env_cfg.sv
@@ -27,6 +27,7 @@ class edn_env_cfg extends cip_base_env_cfg #(.RAL_T(edn_reg_block));
 
   bit abort_sw_cmd = 0;
   bit backdoor_disable = 1'b0;
+  bit base_vseq_edn_enabled = 1'b0;
 
   int min_auto_reseeds = 2;
 
diff --git a/hw/ip/edn/dv/env/edn_scoreboard.sv b/hw/ip/edn/dv/env/edn_scoreboard.sv
index 442ea81a58aee..da5b06ed6d4ea 100644
--- a/hw/ip/edn/dv/env/edn_scoreboard.sv
+++ b/hw/ip/edn/dv/env/edn_scoreboard.sv
@@ -44,6 +44,9 @@ class edn_scoreboard extends cip_base_scoreboard #(
   bit instantiated = 1'b0;
   // indicator bit, 1'b1 if in boot_req_mode and generate cmd has been sent
   bit boot_gen_cmd_sent = 1'b0;
+  // Indicator bit that equals 1'b1 if a backdoor disable has happened and
+  // the cmd FIFOs have been cleared.
+  bit backdoor_disable_fifo_clr = 1'b0;
   // counter to keep track of additional data
   int clen_cntr = 0;
   // EDN previous and current ctrl state
@@ -78,6 +81,15 @@ class edn_scoreboard extends cip_base_scoreboard #(
     super.connect_phase(phase);
   endfunction
 
+  function void check_fifo_clr_needed();
+    // Check if a backdoor disable has happened and the FIFOs haven't been cleared yet.
+    if (cfg.backdoor_disable && !backdoor_disable_fifo_clr) begin
+      backdoor_disable_fifo_clr = 1'b1;
+      reseed_cmd_q.delete();
+      generate_cmd_q.delete();
+    end
+  endfunction
+
   task run_phase(uvm_phase phase);
     super.run_phase(phase);
 
@@ -171,8 +183,10 @@ class edn_scoreboard extends cip_base_scoreboard #(
         edn_ctrl.boot_req_mode.q = `gmv(ral.ctrl.boot_req_mode);
         edn_ctrl.cmd_fifo_rst.q = `gmv(ral.ctrl.cmd_fifo_rst);
 
-        // reset fifos if cmd_fifo_rst is true
-        if (write && (edn_ctrl.cmd_fifo_rst.q == MuBi4True)) begin
+        // Reset fifos if cmd_fifo_rst is true or if EDN is being disabled.
+        if (write && (edn_ctrl.cmd_fifo_rst.q == MuBi4True ||
+                      (edn_ctrl.edn_enable.q == MuBi4False &&
+                       edn_ctrl_pre.edn_enable.q == MuBi4True))) begin
           reseed_cmd_q.delete();
           generate_cmd_q.delete();
         end
@@ -192,17 +206,20 @@ class edn_scoreboard extends cip_base_scoreboard #(
           if ((edn_ctrl_pre.edn_enable.q != MuBi4True) || (cfg.backdoor_disable)) begin
             clen_cntr = 0;
             reqs_between_reseeds_ctr = 32'b0;
-            cfg.backdoor_disable = 1'b0;
             instantiated = 1'b0;
             boot_gen_cmd_sent = 1'b0;
             sw_cmd_req_q.delete();
 
-            // clear auto mode fifos if Main_SM enters SW_Port_Mode
-            if (edn_ctrl.boot_req_mode.q != MuBi4True &&
-                edn_ctrl.auto_req_mode.q != MuBi4True) begin
+            // Clear the auto mode FIFOs if Main_SM enters SW_Port_Mode or if the EDN has been
+            // disabled via backdoor and the FIFOs haven't been cleared yet.
+            if ((edn_ctrl.boot_req_mode.q != MuBi4True && edn_ctrl.auto_req_mode.q != MuBi4True) ||
+                (cfg.backdoor_disable && !backdoor_disable_fifo_clr)) begin
               reseed_cmd_q.delete();
               generate_cmd_q.delete();
             end
+            // We can reset the indicator bits since the backdoor disable is now accounted for.
+            cfg.backdoor_disable = 1'b0;
+            backdoor_disable_fifo_clr = 1'b0;
 
           // If auto mode is being disabled wait for SM to enter Idle state and clear FIFOs
           end else if ((edn_ctrl.auto_req_mode.q != MuBi4True) &&
@@ -220,12 +237,6 @@ class edn_scoreboard extends cip_base_scoreboard #(
             join_none
           end
         end
-
-        // currently FIFOs aren't cleared when EDN is disabled.
-        // Uncomment based on decision in #19653
-        // reseed_cmd_q.delete();
-        // generate_cmd_q.delete();
-
       end
       "sw_cmd_req": begin
         // Only save sw commands if we are in a state that allows for sw commands
@@ -252,11 +263,13 @@ class edn_scoreboard extends cip_base_scoreboard #(
       end
       "generate_cmd": begin
         if (addr_phase_write) begin
+          check_fifo_clr_needed();
           generate_cmd_q.push_back(item.a_data);
         end
       end
       "reseed_cmd": begin
         if (addr_phase_write) begin
+          check_fifo_clr_needed();
           reseed_cmd_q.push_back(item.a_data);
         end
       end
diff --git a/hw/ip/edn/dv/env/seq_lib/edn_base_vseq.sv b/hw/ip/edn/dv/env/seq_lib/edn_base_vseq.sv
index 4171457df91cc..fdf712bf5237d 100644
--- a/hw/ip/edn/dv/env/seq_lib/edn_base_vseq.sv
+++ b/hw/ip/edn/dv/env/seq_lib/edn_base_vseq.sv
@@ -117,6 +117,8 @@ class edn_base_vseq extends cip_base_vseq #(
     ral.ctrl.boot_req_mode.set(cfg.boot_req_mode);
     ral.ctrl.auto_req_mode.set(cfg.auto_req_mode);
     csr_update(.csr(ral.ctrl));
+    // Signal that the EDN has been enabled for the first time.
+    cfg.base_vseq_edn_enabled = 1'b1;
 
     // If set_regwen is set, write random value to the EDN, and expect the write won't be taken.
     if (set_regwen) begin
diff --git a/hw/ip/edn/dv/env/seq_lib/edn_disable_auto_req_mode_vseq.sv b/hw/ip/edn/dv/env/seq_lib/edn_disable_auto_req_mode_vseq.sv
index a49237843a813..806ade77559bd 100644
--- a/hw/ip/edn/dv/env/seq_lib/edn_disable_auto_req_mode_vseq.sv
+++ b/hw/ip/edn/dv/env/seq_lib/edn_disable_auto_req_mode_vseq.sv
@@ -82,6 +82,8 @@ class edn_disable_auto_req_mode_vseq extends edn_base_vseq;
         bit unused;
         // Wait for EDN to come out of reset.
         wait(cfg.clk_rst_vif.rst_n);
+        // Wait for the EDN to be enabled.
+        wait(cfg.base_vseq_edn_enabled);
         // Disable EDN after a random number of cycles or in a random state.
         randomly_disable_edn();
         // Abort any open SW commands and wait for CSR accesses to complete, as simply killing their
@@ -91,10 +93,6 @@ class edn_disable_auto_req_mode_vseq extends edn_base_vseq;
         // Kill EDN initialization and endpoint requests if necessary.
         mbox_kill_edn_init.put(1'b1);
         mbox_kill_endpoint_reqs.put(1'b1);
-        // TODO: Remove the following lines resetting the FIFOs based on decision in #19653.
-        // Reset cmd FIFO to prevent FIFO from overflowing after re-enabling EDN.
-        csr_wr(.ptr(ral.ctrl.cmd_fifo_rst), .value(MuBi4True));
-        csr_wr(.ptr(ral.ctrl.cmd_fifo_rst), .value(MuBi4False));
         // Wait before re-enabling EDN.
         `uvm_info(`gfn, $sformatf("Waiting before re-enabling EDN"), UVM_LOW)
         cfg.clk_rst_vif.wait_n_clks($urandom_range(1, 1000));
diff --git a/hw/ip/edn/rtl/edn_main_sm.sv b/hw/ip/edn/rtl/edn_main_sm.sv
index 6f5679ca52608..92a4e11e1bae4 100644
--- a/hw/ip/edn/rtl/edn_main_sm.sv
+++ b/hw/ip/edn/rtl/edn_main_sm.sv
@@ -239,7 +239,7 @@ module edn_main_sm import edn_pkg::*; #(
       send_gencmd_o          = 1'b0;
       capt_rescmd_fifo_cnt_o = 1'b0;
       send_rescmd_o          = 1'b0;
-      main_sm_done_pulse_o   = 1'b0;
+      main_sm_done_pulse_o   = 1'b1;
     end
   end
 

PATCH_EOF
