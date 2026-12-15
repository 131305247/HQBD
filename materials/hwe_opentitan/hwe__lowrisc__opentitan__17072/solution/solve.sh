#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
index 758518ef44f3b..c12dc4852905b 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
@@ -519,6 +519,7 @@ module flash_ctrl
     .tl_d2h_i(prog_tl_d2h),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .lc_en_i(lc_ctrl_pkg::mubi4_to_lc_inv(flash_disable[ProgFifoIdx])),
     .err_o(tl_prog_gate_intg_err)
   );
@@ -1308,6 +1309,7 @@ module flash_ctrl
     .tl_d2h_i(gate_tl_d2h),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .lc_en_i(host_enable),
     .err_o(tl_gate_intg_err)
   );
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
index 48848ec7f39a7..2a22b903b4279 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
@@ -520,6 +520,7 @@ module flash_ctrl
     .tl_d2h_i(prog_tl_d2h),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .lc_en_i(lc_ctrl_pkg::mubi4_to_lc_inv(flash_disable[ProgFifoIdx])),
     .err_o(tl_prog_gate_intg_err)
   );
@@ -1309,6 +1310,7 @@ module flash_ctrl
     .tl_d2h_i(gate_tl_d2h),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .lc_en_i(host_enable),
     .err_o(tl_gate_intg_err)
   );
diff --git a/hw/ip/otp_ctrl/rtl/otp_ctrl.sv b/hw/ip/otp_ctrl/rtl/otp_ctrl.sv
index 88f45a572a6f8..dcc4a7eabfc9b 100644
--- a/hw/ip/otp_ctrl/rtl/otp_ctrl.sv
+++ b/hw/ip/otp_ctrl/rtl/otp_ctrl.sv
@@ -752,6 +752,7 @@ module otp_ctrl
     .lc_en_i (lc_dft_en[0]),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .err_o   (intg_error[2])
   );
 
diff --git a/hw/ip/rv_dm/rtl/rv_dm.sv b/hw/ip/rv_dm/rtl/rv_dm.sv
index 6aabc75f75b27..1cd3da1bccf6a 100644
--- a/hw/ip/rv_dm/rtl/rv_dm.sv
+++ b/hw/ip/rv_dm/rtl/rv_dm.sv
@@ -242,7 +242,8 @@ module rv_dm
     .lc_en_i (lc_hw_debug_en[LcEnSba]),
     .err_o   (sba_gate_intg_error),
     .flush_req_i('0),
-    .flush_ack_o()
+    .flush_ack_o(),
+    .resp_pending_o()
   );
 
   tlul_adapter_host #(
@@ -374,6 +375,7 @@ module rv_dm
     .tl_d2h_i(mem_tl_win_d2h_gated),
     .flush_req_i(ndmreset_req),
     .flush_ack_o(ndmreset_req_qual),
+    .resp_pending_o(),
     .lc_en_i (lc_hw_debug_en[LcEnRom]),
     .err_o   (rom_gate_intg_error)
   );
diff --git a/hw/ip/sram_ctrl/rtl/sram_ctrl.sv b/hw/ip/sram_ctrl/rtl/sram_ctrl.sv
index 1e7fa60146a7d..86bca869fbdf9 100644
--- a/hw/ip/sram_ctrl/rtl/sram_ctrl.sv
+++ b/hw/ip/sram_ctrl/rtl/sram_ctrl.sv
@@ -261,13 +261,6 @@ module sram_ctrl
   assign key_req_pending_d = (key_req) ? 1'b1 :
                              (key_ack) ? 1'b0 : key_req_pending_q;
 
-  // The SRAM scrambling wrapper will not accept any transactions while
-  // the key req is pending or if we have escalated.
-  // Note that we're not using key_valid_q here, such that the SRAM can be used
-  // right after reset, where the keys are reset to the default netlist constant.
-  logic key_valid;
-  assign key_valid = ~(key_req_pending_q | reg2hw.status.escalated.q);
-
   // Clear this bit on local escalation.
   assign hw2reg.status.scr_key_valid.d   = key_ack & ~key_req & ~local_esc;
   assign hw2reg.status.scr_key_valid.de  = key_req | key_ack | local_esc;
@@ -318,7 +311,7 @@ module sram_ctrl
                    sram_otp_key_i.seed_valid} ),
     .data_o     ( {key_d,
                    nonce_d,
-                   key_seed_valid}          )
+                   key_seed_valid} )
   );
 
   logic unused_csr_sigs;
@@ -388,6 +381,7 @@ module sram_ctrl
   // SRAM TL-UL Access Gate //
   ////////////////////////////
 
+  logic tl_gate_resp_pending;
   tlul_pkg::tl_h2d_t ram_tl_in_gated;
   tlul_pkg::tl_d2h_t ram_tl_out_gated;
 
@@ -403,6 +397,7 @@ module sram_ctrl
     .tl_d2h_i(ram_tl_out_gated),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(tl_gate_resp_pending),
     .lc_en_i (lc_tlul_gate_en),
     .err_o   (bus_integ_error[2])
   );
@@ -458,6 +453,19 @@ module sram_ctrl
   assign sram_wdata      = (init_req) ? lfsr_out_integ    : tlul_wdata;
   assign sram_wmask      = (init_req) ? {DataWidth{1'b1}} : tlul_wmask;
 
+  // The SRAM scrambling wrapper will not accept any transactions while the
+  // key req is pending or if we have escalated. Note that we're not using
+  // the scr_key_valid CSR here, such that the SRAM can be used right after
+  // reset, where the keys are reset to the default netlist constant.
+  //
+  // If we have escalated, but there is a pending request in the TL gate, we
+  // may have a pending read-modify-write transaction in the SRAM adapter. In
+  // that case we let a write proceed, since the TL gate won't accept any new
+  // transactions and the SRAM keys have been clobbered already.
+  logic key_valid;
+  assign key_valid = (key_req_pending_q)         ? 1'b0 :
+                     (reg2hw.status.escalated.q) ? (tl_gate_resp_pending & tlul_we) : 1'b1;
+
   // SEC_CM: MEM.SCRAMBLE, ADDR.SCRAMBLE
   prim_ram_1p_scr #(
     .Width(DataWidth),
diff --git a/hw/ip/tlul/rtl/tlul_lc_gate.sv b/hw/ip/tlul/rtl/tlul_lc_gate.sv
index e4fd348e898a2..f5496b622c976 100644
--- a/hw/ip/tlul/rtl/tlul_lc_gate.sv
+++ b/hw/ip/tlul/rtl/tlul_lc_gate.sv
@@ -33,6 +33,9 @@ module tlul_lc_gate
   input flush_req_i,
   output logic flush_ack_o,
 
+  // Indicates whether there are pending responses on the device side.
+  output logic resp_pending_o,
+
   // LC control signal
   input  lc_tx_t  lc_en_i,
   output logic err_o
@@ -163,18 +166,24 @@ module tlul_lc_gate
     err_en = Off;
     err_o = '0;
     flush_ack_o = '0;
+    resp_pending_o = 1'b0;
 
     unique case (state_q)
       StActive: begin
         if (lc_tx_test_false_loose(lc_en_i) || flush_req_i) begin
           state_d = StOutstanding;
         end
+        if (outstanding_txn != '0) begin
+          resp_pending_o = 1'b1;
+        end
       end
 
       StOutstanding: begin
         block_cmd = 1'b1;
         if (outstanding_txn == '0) begin
           state_d = lc_tx_test_false_loose(lc_en_i) ? StError : StFlush;
+        end else begin
+          resp_pending_o = 1'b1;
         end
       end
 
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
index ebda910a0099d..48fb303a1ae05 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
@@ -526,6 +526,7 @@ module flash_ctrl
     .tl_d2h_i(prog_tl_d2h),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .lc_en_i(lc_ctrl_pkg::mubi4_to_lc_inv(flash_disable[ProgFifoIdx])),
     .err_o(tl_prog_gate_intg_err)
   );
@@ -1315,6 +1316,7 @@ module flash_ctrl
     .tl_d2h_i(gate_tl_d2h),
     .flush_req_i('0),
     .flush_ack_o(),
+    .resp_pending_o(),
     .lc_en_i(host_enable),
     .err_o(tl_gate_intg_err)
   );

PATCH_EOF
