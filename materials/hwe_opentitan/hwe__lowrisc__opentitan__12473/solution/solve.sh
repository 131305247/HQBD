#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_core.sv b/hw/ip/flash_ctrl/rtl/flash_phy_core.sv
index 05ecbe32e14ba..f1982d6e50d0d 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_core.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_core.sv
@@ -101,7 +101,7 @@ module flash_phy_core
   state_e state_q, state_d;
 
   // request signals to flash macro
-  logic [PhyOps-1:0] reqs;
+  logic [PhyLastOp-1:0] reqs;
 
   // host select for address
   logic host_sel;
@@ -236,7 +236,7 @@ module flash_phy_core
   // controller request can only win after the entire read pipeline
   // clears
   logic ctrl_req;
-  assign ctrl_req = req_i & rd_stage_idle & ~host_req &
+  assign ctrl_req = req_i & rd_stage_idle &
                     mubi4_test_false_strict(flash_disable[CtrlDisableIdx]);
 
   logic [1:0] data_tie_off [2];
@@ -244,24 +244,30 @@ module flash_phy_core
 
   // SEC_CM: PHY_ARBITER.CTRL.REDUN
   logic phy_req;
+  logic phy_rdy;
+
   prim_arbiter_tree_dup #(
     .N(2),
     .DW(2),
-    .EnDataPort('0)
+    .EnDataPort('0),
+    .FixedArb(1)
   ) u_host_arb (
     .clk_i,
     .rst_ni,
     .req_chk_i('0),
-    .req_i({host_req, ctrl_req}),
+    .req_i({ctrl_req, host_req}),
     .data_i(data_tie_off),
-    .gnt_o({host_req_rdy_o, ctrl_gnt}),
+    .gnt_o({ctrl_gnt, host_req_rdy_o}),
     .idx_o(),
     .valid_o(phy_req),
     .data_o(),
-    .ready_i(rd_stage_rdy),
+    .ready_i(phy_rdy),
     .err_o(arb_err_o)
   );
 
+  assign phy_rdy = phy_req & host_req ? rd_stage_rdy : rd_stage_idle;
+
+
   // if request happens at the same time as a host grant, increment count
   assign inc_arb_cnt = req_i & host_gnt;
 
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv b/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv
index eaffdfd7d2cc2..4603ec0e93a28 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv
@@ -84,14 +84,12 @@ package flash_phy_pkg;
 
   // Flash Operations Supported
   typedef enum logic [1:0] {
-    PhyRead      = 2'h0,
-    PhyProg      = 2'h1,
-    PhyPgErase   = 2'h2,
-    PhyBkErase   = 2'h3
+    PhyProg,
+    PhyPgErase,
+    PhyBkErase,
+    PhyLastOp
   } flash_phy_op_e;
 
-  localparam int PhyOps = 4;
-
   // Flash Operations Selected
   typedef enum logic [1:0] {
     None         = 2'h0,
diff --git a/hw/ip/prim/rtl/prim_arbiter_tree_dup.sv b/hw/ip/prim/rtl/prim_arbiter_tree_dup.sv
index 58d7abb5b42d9..8ed2a7c20dc09 100644
--- a/hw/ip/prim/rtl/prim_arbiter_tree_dup.sv
+++ b/hw/ip/prim/rtl/prim_arbiter_tree_dup.sv
@@ -20,6 +20,9 @@ module prim_arbiter_tree_dup #(
   // EnDataPort: {0, 1}, if 0, input data will be ignored
   parameter bit EnDataPort = 1,
 
+  // if arbiter has fixed priority
+  parameter bit FixedArb = 0,
+
   // Derived parameters
   localparam int IdxW = $clog2(N)
 ) (
@@ -77,22 +80,43 @@ module prim_arbiter_tree_dup #(
       );
     end
 
-    prim_arbiter_tree #(
-      .N(N),
-      .DW(DW),
-      .EnDataPort(EnDataPort)
-    ) u_arb (
-      .clk_i,
-      .rst_ni,
-      .req_chk_i,
-      .req_i(req_buf),
-      .data_i(data_buf),
-      .gnt_o(arb_output_buf[i].gnt),
-      .idx_o(arb_output_buf[i].idx),
-      .valid_o(arb_output_buf[i].valid),
-      .data_o(arb_output_buf[i].data),
-      .ready_i
-    );
+    if (FixedArb) begin : gen_fixed_arbiter
+      prim_arbiter_fixed  #(
+        .N(N),
+        .DW(DW),
+        .EnDataPort(EnDataPort)
+      ) u_arb (
+        .clk_i,
+        .rst_ni,
+        .req_i(req_buf),
+        .data_i(data_buf),
+        .gnt_o(arb_output_buf[i].gnt),
+        .idx_o(arb_output_buf[i].idx),
+        .valid_o(arb_output_buf[i].valid),
+        .data_o(arb_output_buf[i].data),
+        .ready_i
+      );
+      logic unused_req_chk;
+      assign unused_req_chk = req_chk_i;
+
+    end else begin : gen_rr_arbiter
+      prim_arbiter_tree #(
+        .N(N),
+        .DW(DW),
+        .EnDataPort(EnDataPort)
+      ) u_arb (
+        .clk_i,
+        .rst_ni,
+        .req_chk_i,
+        .req_i(req_buf),
+        .data_i(data_buf),
+        .gnt_o(arb_output_buf[i].gnt),
+        .idx_o(arb_output_buf[i].idx),
+        .valid_o(arb_output_buf[i].valid),
+        .data_o(arb_output_buf[i].data),
+        .ready_i
+      );
+    end
   end
 
   // the last buffered position is sent out

PATCH_EOF
