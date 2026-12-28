#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/data/keymgr.hjson b/hw/ip/keymgr/data/keymgr.hjson
index 33f90381a0fd8..4ef6d183afbfb 100644
--- a/hw/ip/keymgr/data/keymgr.hjson
+++ b/hw/ip/keymgr/data/keymgr.hjson
@@ -709,7 +709,7 @@
           name: "VAL",
           resval: "0x100"
           desc: '''
-            Number of key manager cycles before the entropy is reseeded
+            Number of internal PRNG updates before a reseed is requested.
           '''
         },
       ]
diff --git a/hw/ip/keymgr/doc/registers.md b/hw/ip/keymgr/doc/registers.md
index e9bb347d7e8a4..93ad291774e48 100644
--- a/hw/ip/keymgr/doc/registers.md
+++ b/hw/ip/keymgr/doc/registers.md
@@ -306,10 +306,10 @@ Reseed interval for key manager entropy reseed
 {"reg": [{"name": "VAL", "bits": 16, "attr": ["rw"], "rotate": 0}, {"bits": 16}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name   | Description                                                 |
-|:------:|:------:|:-------:|:-------|:------------------------------------------------------------|
-| 31:16  |        |         |        | Reserved                                                    |
-|  15:0  |   rw   |  0x100  | VAL    | Number of key manager cycles before the entropy is reseeded |
+|  Bits  |  Type  |  Reset  | Name   | Description                                                   |
+|:------:|:------:|:-------:|:-------|:--------------------------------------------------------------|
+| 31:16  |        |         |        | Reserved                                                      |
+|  15:0  |   rw   |  0x100  | VAL    | Number of internal PRNG updates before a reseed is requested. |
 
 ## SW_BINDING_REGWEN
 Register write enable for SOFTWARE_BINDING
diff --git a/hw/ip/keymgr/dv/env/keymgr_if.sv b/hw/ip/keymgr/dv/env/keymgr_if.sv
index 62fc907b89727..edb3bcce25a4a 100644
--- a/hw/ip/keymgr/dv/env/keymgr_if.sv
+++ b/hw/ip/keymgr/dv/env/keymgr_if.sv
@@ -37,6 +37,9 @@ interface keymgr_if(input clk, input rst_n);
   // connect EDN for assertion check
   wire edn_clk, edn_rst_n, edn_req, edn_ack;
 
+  // connect to PRNG to track PRNG updates for EDN assertion
+  wire lfsr_en;
+
   // keymgr_en is async, create a sync one for use in scb
   lc_ctrl_pkg::lc_tx_t keymgr_en_sync1, keymgr_en_sync2;
 
@@ -71,12 +74,15 @@ interface keymgr_if(input clk, input rst_n);
   // keymgr will request edn twice for 64 bit data each time, use this to indicate if it's first or
   // second req. 0: wait for 1st req, 1: for 2nd
   bit edn_req_cnt;
+  bit edn_wait_cnt_incr;
+  bit edn_wait_cnt_clr;
   int edn_wait_cnt;
   int edn_interval;
   // synchronize req/ack from async domain
   bit edn_req_sync;
   bit edn_req_ack_sync;
   bit edn_req_ack_sync_done;
+  bit edn_req_ack_sync_done_qq;
 
   // If we need to wait for internal signal to be certain value, we may not be able to get that
   // when the sim is close to end. Define a cnt and MaxWaitCycle to avoid sim hang
@@ -89,7 +95,7 @@ interface keymgr_if(input clk, input rst_n);
 
   string msg_id = "keymgr_if";
 
-  int edn_tolerance_cycs = 20;
+  int edn_tolerance_upd = 20;
 
   task automatic init(bit rand_otp_key, bit invalid_otp_key);
     // Keymgr only latches OTP key once, so this scb does not support change OTP key on the
@@ -314,8 +320,8 @@ interface keymgr_if(input clk, input rst_n);
     otbn_sideload_status <= SideLoadClear;
   endfunction
 
-  function automatic void update_edn_toleranc_cycs(int edn_clk, int main_clk);
-    if ((main_clk/edn_clk) * 10 > edn_tolerance_cycs) edn_tolerance_cycs = (main_clk/edn_clk) * 10;
+  function automatic void update_edn_tolerance_upd(int edn_clk, int main_clk);
+    if ((main_clk/edn_clk) * 10 > edn_tolerance_upd) edn_tolerance_upd = (main_clk/edn_clk) * 10;
   endfunction
 
   logic valid_done_window;
@@ -608,13 +614,27 @@ interface keymgr_if(input clk, input rst_n);
     end
   end
 
+  always_ff @(posedge clk or negedge rst_n) begin
+    if (!rst_n) begin
+      edn_req_ack_sync_done_qq <= 1'b0;
+    end else begin
+      edn_req_ack_sync_done_qq <= edn_req_ack_sync_done;
+    end
+  end
+
+  // Increment the counter for PRNG updates happening unless we're waiting for EDN.
+  assign edn_wait_cnt_incr = lfsr_en && (!edn_req_sync || (edn_req_sync && edn_req_ack_sync));
+
+  // Clear the counter upon rising edges of the synchronized req_ack_done signal.
+  assign edn_wait_cnt_clr = edn_req_ack_sync_done & !edn_req_ack_sync_done_qq;
+
   always @(posedge clk or negedge rst_n) begin
     if (!rst_n) begin
       edn_wait_cnt <= 0;
-    end else if (!edn_req_sync) begin
-      edn_wait_cnt <= edn_wait_cnt + 1;
-    end else begin
+    end else if (edn_wait_cnt_clr) begin
       edn_wait_cnt <= 0;
+    end else if (edn_wait_cnt_incr) begin
+      edn_wait_cnt <= edn_wait_cnt + 1;
     end
   end
 
@@ -630,16 +650,16 @@ interface keymgr_if(input clk, input rst_n);
     end
   end
 
-  // consider async handshaking and a few cycles to start the req. allow no more than
-  // `edn_tolerance_cycs` tolerance error on the cnt.
-  // `edn_tolerance_cycs` default value is 20, but if the frequency difference between edn and main
+  // consider async handshaking and a few PRNG update requests to start the req. allow no more than
+  // `edn_tolerance_upd` tolerance error on the cnt.
+  // `edn_tolerance_upd` default value is 20, but if the frequency difference between edn and main
   // clock is too big, the testbench will scale it up to a larger value.
   `ASSERT(CheckEdn1stReq, $rose(edn_req_sync) && edn_req_cnt == 0 && start_edn_req |->
-          (edn_wait_cnt > edn_interval) && (edn_wait_cnt - edn_interval < edn_tolerance_cycs),
+          (edn_wait_cnt >= edn_interval) && (edn_wait_cnt - edn_interval < edn_tolerance_upd),
           clk, !rst_n || !en_chk)
 
   `ASSERT(CheckEdn2ndReq, $rose(edn_req_sync) && edn_req_cnt == 1 |->
-          edn_wait_cnt < edn_tolerance_cycs,
+          edn_wait_cnt < edn_tolerance_upd,
           clk, !rst_n || !en_chk)
 
   `undef ASSERT_IFF_KEYMGR_LEGAL
diff --git a/hw/ip/keymgr/dv/env/seq_lib/keymgr_base_vseq.sv b/hw/ip/keymgr/dv/env/seq_lib/keymgr_base_vseq.sv
index 7d41f14c55fbd..26267e1e3f60e 100644
--- a/hw/ip/keymgr/dv/env/seq_lib/keymgr_base_vseq.sv
+++ b/hw/ip/keymgr/dv/env/seq_lib/keymgr_base_vseq.sv
@@ -56,7 +56,7 @@ class keymgr_base_vseq extends cip_base_vseq #(
   virtual task dut_init(string reset_kind = "HARD");
     super.dut_init();
 
-    cfg.keymgr_vif.update_edn_toleranc_cycs(cfg.edn_clk_freq_mhz, cfg.clk_freq_mhz);
+    cfg.keymgr_vif.update_edn_tolerance_upd(cfg.edn_clk_freq_mhz, cfg.clk_freq_mhz);
     op_before_enable_keymgr();
 
     cfg.keymgr_vif.init(do_rand_otp_key, do_invalid_otp_key);
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index 2955090d49c48..4364b8b11d170 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -180,6 +180,7 @@ module keymgr
   // The second case is less sensitive and is applied directly.  If the inputs
   // have more bits than the lfsr output, the lfsr value is simply replicated
 
+  logic lfsr_en;
   logic seed_en;
   logic [LfsrWidth-1:0] seed;
   logic reseed_req;
@@ -196,6 +197,7 @@ module keymgr
     .reseed_interval_i(reg2hw.reseed_interval_shadowed.q),
     .edn_o,
     .edn_i,
+    .lfsr_en_i(lfsr_en),
     .seed_en_o(seed_en),
     .seed_o(seed),
     .cnt_err_o(reseed_cnt_err)
@@ -203,6 +205,7 @@ module keymgr
 
   logic [63:0] lfsr;
   logic ctrl_lfsr_en, data_lfsr_en, sideload_lfsr_en;
+  assign lfsr_en = ctrl_lfsr_en | data_lfsr_en | sideload_lfsr_en;
 
   prim_lfsr #(
     .LfsrDw(LfsrWidth),
@@ -214,13 +217,8 @@ module keymgr
   ) u_lfsr (
     .clk_i,
     .rst_ni,
-    .lfsr_en_i(ctrl_lfsr_en | data_lfsr_en | sideload_lfsr_en),
-    // The seed update is skipped if there is an ongoing keymgr transaction.
-    // This is not really done for any functional purpose but more to simplify
-    // DV. When an invalid operation is selected, the keymgr just starts transmitting
-    // whatever is at the prng output, however, this may cause a dv protocol violation
-    // if a reseed happens to coincide.
-    .seed_en_i(seed_en & ~reg2hw.start.q),
+    .lfsr_en_i(lfsr_en),
+    .seed_en_i(seed_en),
     .seed_i(seed),
     .entropy_i('0),
     .state_o(lfsr)
diff --git a/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv
index 4e30e1c6a1bc3..bf90dca813e9c 100644
--- a/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_reseed_ctrl.sv
@@ -25,6 +25,7 @@ module keymgr_reseed_ctrl import keymgr_pkg::*; (
   input edn_pkg::edn_rsp_t edn_i,
 
   // interface to lfsr
+  input  logic lfsr_en_i,
   output logic seed_en_o,
   output logic [LfsrWidth-1:0] seed_o,
 
@@ -97,7 +98,7 @@ module keymgr_reseed_ctrl import keymgr_pkg::*; (
     .clr_i(edn_done),
     .set_i('0),
     .set_cnt_i('0),
-    .incr_en_i(cnt_en),
+    .incr_en_i(cnt_en & lfsr_en_i),
     .decr_en_i(1'b0),
     .step_i(16'h1),
     .commit_i(1'b1),

PATCH_EOF
