#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/csrng/rtl/csrng.sv b/hw/ip/csrng/rtl/csrng.sv
index 9d6aafd766ebe..82549476bb722 100644
--- a/hw/ip/csrng/rtl/csrng.sv
+++ b/hw/ip/csrng/rtl/csrng.sv
@@ -148,8 +148,10 @@ module csrng
     `ASSERT_KNOWN(CsrngRspAckKnownO_A, csrng_cmd_o[i].csrng_rsp_ack)
     `ASSERT_KNOWN(CsrngRspStsKnownO_A, csrng_cmd_o[i].csrng_rsp_sts)
     `ASSERT_KNOWN(CsrngGenbitsValidKnownO_A, csrng_cmd_o[i].genbits_valid)
-    `ASSERT_KNOWN(CsrngGenbitsFipsKnownO_A, csrng_cmd_o[i].genbits_fips)
-    `ASSERT_KNOWN(CsrngGenbitsBusKnownO_A, csrng_cmd_o[i].genbits_bus)
+    `ASSERT_KNOWN_IF(CsrngGenbitsFipsKnownO_A, csrng_cmd_o[i].genbits_fips,
+        csrng_cmd_o[i].genbits_valid)
+    `ASSERT_KNOWN_IF(CsrngGenbitsBusKnownO_A, csrng_cmd_o[i].genbits_bus,
+        csrng_cmd_o[i].genbits_valid)
   end : gen_app_if_asserts
 
   // Alerts
diff --git a/hw/ip/csrng/rtl/csrng_cmd_stage.sv b/hw/ip/csrng/rtl/csrng_cmd_stage.sv
index 20403f37f3454..5650fefa59973 100644
--- a/hw/ip/csrng/rtl/csrng_cmd_stage.sv
+++ b/hw/ip/csrng/rtl/csrng_cmd_stage.sv
@@ -82,7 +82,6 @@ module csrng_cmd_stage import csrng_pkg::*; #(
   logic                    cmd_gen_cnt_last;
   logic                    cmd_final_ack;
   logic [GenBitsCntrWidth-1:0] cmd_gen_cnt; // max_number_of_bits_per_request = 2^13
-  logic                        genbits_fips;
 
   // Flops.
   logic                    cmd_ack_q, cmd_ack_d;
@@ -394,8 +393,7 @@ module csrng_cmd_stage import csrng_pkg::*; #(
   assign sfifo_genbits_pop = genbits_vld_o && genbits_rdy_i;
 
   assign genbits_vld_o = cs_enable_i && sfifo_genbits_not_empty;
-  assign {genbits_fips,genbits_bus_o} = sfifo_genbits_rdata;
-  assign genbits_fips_o = genbits_vld_o && genbits_fips;
+  assign {genbits_fips_o, genbits_bus_o} = sfifo_genbits_rdata;
 
 
   assign sfifo_genbits_err =
diff --git a/hw/ip/csrng/rtl/csrng_core.sv b/hw/ip/csrng/rtl/csrng_core.sv
index b3d3273a81136..50d3145b280e6 100644
--- a/hw/ip/csrng/rtl/csrng_core.sv
+++ b/hw/ip/csrng/rtl/csrng_core.sv
@@ -72,7 +72,7 @@ module csrng_core import csrng_pkg::*; #(
   localparam int MaxClen = 12;
   localparam int ADataDepthWidth = SeedLen/AppCmdWidth;
   localparam unsigned ADataDepthClog = $clog2(ADataDepthWidth)+1;
-  localparam int CsEnableCopies = 53;
+  localparam int CsEnableCopies = 51;
   localparam int LcHwDebugCopies = 1;
   localparam int Flag0Copies = 3;
 
@@ -968,7 +968,7 @@ module csrng_core import csrng_pkg::*; #(
     // genbits
     assign csrng_cmd_o[hai].genbits_valid = genbits_stage_vld[hai];
     assign csrng_cmd_o[hai].genbits_fips = genbits_stage_fips[hai];
-    assign csrng_cmd_o[hai].genbits_bus = genbits_stage_vld[hai] ? genbits_stage_bus[hai] : '0;
+    assign csrng_cmd_o[hai].genbits_bus = genbits_stage_bus[hai];
     assign genbits_stage_rdy[hai] = csrng_cmd_i[hai].genbits_ready;
   end : gen_app_if
 
@@ -1242,16 +1242,13 @@ module csrng_core import csrng_pkg::*; #(
 
   // Capture entropy from entropy_src
   assign entropy_src_seed_d =
-         ~cs_enable_fo[51] ? '0 :
-         cmd_req_dly_q ? '0 :                  // reset after every cmd
-         (cmd_entropy_avail && flag0_fo[1]) ? '0 : // special case where zero is used
-         cmd_entropy_avail ? (entropy_src_hw_if_i.es_bits ^ seed_diversification) :
+         flag0_fo[1] ? '0 : // special case where zero is used
+         cmd_entropy_req && cmd_entropy_avail ?
+            (entropy_src_hw_if_i.es_bits ^ seed_diversification) :
          entropy_src_seed_q;
   assign entropy_src_fips_d =
-         ~cs_enable_fo[52] ? '0 :
-         cmd_req_dly_q ? '0 :                  // reset after every cmd
-         (cmd_entropy_avail && flag0_fo[2]) ? '0 : // special case where zero is used
-         cmd_entropy_avail ? entropy_src_hw_if_i.es_fips :
+         flag0_fo[2] ? '0 : // special case where zero is used
+         cmd_entropy_req && cmd_entropy_avail ? entropy_src_hw_if_i.es_fips :
          entropy_src_fips_q;
 
   assign cmd_entropy = entropy_src_seed_q;

PATCH_EOF
