#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/pwrmgr/dv/sva/pwrmgr_rstmgr_bind.sv b/hw/ip/pwrmgr/dv/sva/pwrmgr_rstmgr_bind.sv
index a8182430bb813..05b6d6c27c7e9 100644
--- a/hw/ip/pwrmgr/dv/sva/pwrmgr_rstmgr_bind.sv
+++ b/hw/ip/pwrmgr/dv/sva/pwrmgr_rstmgr_bind.sv
@@ -17,7 +17,7 @@ module pwrmgr_rstmgr_bind;
     .reset_en(reg2hw.reset_en),
     .sw_rst_req_i(prim_mubi_pkg::mubi4_test_true_strict(sw_rst_req_i)),
     .main_rst_req_i(!rst_main_ni),
-    .esc_rst_req_i(esc_rst_req),
+    .esc_rst_req_i(esc_rst_req_q),
     // The outputs from pwrmgr.
     .rst_lc_req(pwr_rst_o.rst_lc_req),
     .rst_sys_req(pwr_rst_o.rst_sys_req),
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr.sv b/hw/ip/pwrmgr/rtl/pwrmgr.sv
index e0506a4745138..e23ad4669a085 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr.sv
@@ -104,19 +104,27 @@ module pwrmgr
     .clk_o(rst_esc_n)
   );
 
-  logic esc_rst_req;
-
+  logic esc_rst_req_d, esc_rst_req_q;
   prim_esc_receiver #(
     .N_ESC_SEV   (alert_handler_reg_pkg::N_ESC_SEV),
     .PING_CNT_DW (alert_handler_reg_pkg::PING_CNT_DW)
   ) u_esc_rx (
     .clk_i(clk_esc),
     .rst_ni(rst_esc_n),
-    .esc_req_o(esc_rst_req),
+    .esc_req_o(esc_rst_req_d),
     .esc_rx_o(esc_rst_rx_o),
     .esc_tx_i(esc_rst_tx_i)
   );
 
+  always_ff @(posedge clk_esc or negedge rst_esc_n) begin
+    if (!rst_esc_n) begin
+      esc_rst_req_q <= '0;
+    end else if (esc_rst_req_d) begin
+      // once latched, do not clear until reset
+      esc_rst_req_q <= 1'b1;
+    end
+  end
+
   localparam int EscTimeOutCnt = 128;
   logic esc_timeout;
   // SEC_CM: ESC_RX.CLK.BKGN_CHK, ESC_RX.CLK.LOCAL_ESC
@@ -144,7 +152,7 @@ module pwrmgr
   assign peri_reqs_raw.rstreqs[NumRstReqs-1:0] = rstreqs_i;
   assign peri_reqs_raw.rstreqs[ResetMainPwrIdx] = slow_rst_req;
   // SEC_CM: ESC_RX.CLK.LOCAL_ESC, CTRL_FLOW.GLOBAL_ESC
-  assign peri_reqs_raw.rstreqs[ResetEscIdx] = esc_rst_req | esc_timeout;
+  assign peri_reqs_raw.rstreqs[ResetEscIdx] = esc_rst_req_q | esc_timeout;
 
   ////////////////////////////
   ///  Software reset request
diff --git a/hw/top_earlgrey/dv/sva/top_earlgrey_bind.sv b/hw/top_earlgrey/dv/sva/top_earlgrey_bind.sv
index bb1121e5d2440..f5f765844a3b8 100644
--- a/hw/top_earlgrey/dv/sva/top_earlgrey_bind.sv
+++ b/hw/top_earlgrey/dv/sva/top_earlgrey_bind.sv
@@ -16,7 +16,7 @@ module top_earlgrey_bind;
     .reset_en(u_pwrmgr_aon.reg2hw.reset_en),
     .sw_rst_req_i(prim_mubi_pkg::mubi4_test_true_strict(u_pwrmgr_aon.sw_rst_req_i)),
     .main_rst_req_i(!u_pwrmgr_aon.rst_main_ni),
-    .esc_rst_req_i(u_pwrmgr_aon.esc_rst_req),
+    .esc_rst_req_i(u_pwrmgr_aon.esc_rst_req_q),
     // The outputs from pwrmgr.
     .rst_lc_req(u_pwrmgr_aon.pwr_rst_o.rst_lc_req),
     .rst_sys_req(u_pwrmgr_aon.pwr_rst_o.rst_sys_req),

PATCH_EOF
