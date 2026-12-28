#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rv_dm/rtl/rv_dm.sv b/hw/ip/rv_dm/rtl/rv_dm.sv
index faffb2b8833cc..fd07f31f4c23d 100644
--- a/hw/ip/rv_dm/rtl/rv_dm.sv
+++ b/hw/ip/rv_dm/rtl/rv_dm.sv
@@ -305,7 +305,10 @@ module rv_dm
 `ifndef DMIDirectTAP
   tlul_pkg::tl_h2d_t dmi_tl_h2d_gated;
   tlul_pkg::tl_d2h_t dmi_tl_d2h_gated;
-  tlul_lc_gate u_tlul_lc_gate_dmi (
+  tlul_lc_gate #(
+    // If the DMI side is gated, the spec requires the DM to return a valid all-zero response.
+    .ReturnBlankResp(1)
+  ) u_tlul_lc_gate_dmi (
     .clk_i,
     .rst_ni,
     .tl_h2d_i      (dmi_tl_h2d_i),
diff --git a/hw/ip/tlul/rtl/tlul_err_resp.sv b/hw/ip/tlul/rtl/tlul_err_resp.sv
index e79ad25ad87fa..80cc833c2a1dc 100644
--- a/hw/ip/tlul/rtl/tlul_err_resp.sv
+++ b/hw/ip/tlul/rtl/tlul_err_resp.sv
@@ -6,7 +6,11 @@
 // to requests to no correct address space. Responses are always one cycle
 // after request with no stalling unless response is stuck on the way out.
 
-module tlul_err_resp (
+module tlul_err_resp #(
+  // By default, we return a proper bus error. In some cases, we need to return a blank all-zero
+  // response without setting the error bit, and for those cases ReturnBlankResp can be set to 1.
+  parameter bit ReturnBlankResp = 0
+) (
   input                     clk_i,
   input                     rst_ni,
   input  tlul_pkg::tl_h2d_t tl_h_i,
@@ -50,15 +54,19 @@ module tlul_err_resp (
 
   assign tl_h_o_int.a_ready  = ~err_rsp_pending & ~(err_req_pending & ~tl_h_i.d_ready);
   assign tl_h_o_int.d_valid  = err_req_pending | err_rsp_pending;
-  assign tl_h_o_int.d_data   = (mubi4_test_true_strict(err_instr_type)) ? DataWhenInstrError :
+  if (ReturnBlankResp) begin : gen_zero_resp
+    assign tl_h_o_int.d_data = '0;
+  end else begin : gen_err_resp
+    assign tl_h_o_int.d_data = (mubi4_test_true_strict(err_instr_type)) ? DataWhenInstrError :
                                                                           DataWhenError;
+  end
   assign tl_h_o_int.d_source = err_source;
   assign tl_h_o_int.d_sink   = '0;
   assign tl_h_o_int.d_param  = '0;
   assign tl_h_o_int.d_size   = err_size;
   assign tl_h_o_int.d_opcode = (err_opcode == Get) ? AccessAckData : AccessAck;
   assign tl_h_o_int.d_user   = '0;
-  assign tl_h_o_int.d_error  = 1'b1;
+  assign tl_h_o_int.d_error  = ~ReturnBlankResp;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
diff --git a/hw/ip/tlul/rtl/tlul_lc_gate.sv b/hw/ip/tlul/rtl/tlul_lc_gate.sv
index d21f70032ad49..f230a8f472f81 100644
--- a/hw/ip/tlul/rtl/tlul_lc_gate.sv
+++ b/hw/ip/tlul/rtl/tlul_lc_gate.sv
@@ -19,7 +19,11 @@ module tlul_lc_gate
   // Number of LC gating muxes in each direction.
   // It is recommended to set this parameter to 2, which results
   // in a total of 4 gating muxes.
-  parameter int NumGatesPerDirection = 2
+  parameter int NumGatesPerDirection = 2,
+  // By default we return a TL-UL bus error response if the bus is gated. However, in some special
+  // cases we need to be able to return valid, all-zero responses instead (e.g. for the RV_DM). In
+  // those cases, ReturnBlankResp can be set to 1.
+  parameter bit ReturnBlankResp = 0
 ) (
   input clk_i,
   input rst_ni,
@@ -246,7 +250,9 @@ module tlul_lc_gate
     end
   end
 
-  tlul_err_resp u_tlul_err_resp (
+  tlul_err_resp #(
+    .ReturnBlankResp(ReturnBlankResp)
+  ) u_tlul_err_resp (
     .clk_i,
     .rst_ni,
     .tl_h_i(tl_h2d_error),

PATCH_EOF
