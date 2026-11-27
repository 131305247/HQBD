#!/bin/bash
set -euo pipefail
cd /home/cva6
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/core/include/cv64a60ax_config_pkg.sv b/core/include/cv64a60ax_config_pkg.sv
index 1443d9edaa..e56bcfc8eb 100644
--- a/core/include/cv64a60ax_config_pkg.sv
+++ b/core/include/cv64a60ax_config_pkg.sv
@@ -26,6 +26,28 @@ package cva6_config_pkg;
   localparam CVA6ConfigDataUserWidth = 12;
 
 
+`ifndef __UVMA_AXI_MACROS_SV__
+  `define __UVMA_AXI_MACROS_SV__
+
+  `define IFNDEF_DEFINE(name,value) \
+    `ifndef name \
+      `define name value \
+  `endif
+
+  `define UVMA_AXI_ADDR_MAX_WIDTH   39
+  `define UVMA_AXI_DATA_MAX_WIDTH   128
+  `define UVMA_AXI_USER_MAX_WIDTH   12
+  `define UVMA_AXI_ID_MAX_WIDTH     4
+  // `IFNDEF_DEFINE(UVMA_AXI_STRB_MAX_WIDTH , 8   )
+
+  `define UVMA_AXI_MAX_NB_TXN_BURST  256
+  `define UVMA_AXI_LOOP_MAX_WIDTH    8  
+  `define UVMA_AXI_MMUSID_MAX_WIDTH  32 
+  `define UVMA_AXI_MMUSSID_MAX_WIDTH 20 
+
+`endif // __UVMA_AXI_MACROS_SV__
+
+
 localparam config_pkg::cva6_user_cfg_t cva6_cfg = '{
    XLEN: unsigned'(CVA6ConfigXlen),
    VLEN: unsigned'(64),
@@ -85,7 +107,7 @@ localparam config_pkg::cva6_user_cfg_t cva6_cfg = '{
    NrNonIdempotentRules: unsigned'(2),
    NonIdempotentAddrBase: 1024'({64'b0, 64'b0}),
    NonIdempotentLength: 1024'({64'b0, 64'b0}),
-   NrExecuteRegionRules: unsigned'(1),
+   NrExecuteRegionRules: unsigned'(6),
    ExecuteRegionAddrBase: 1024'({64'h1_0000_0000, 64'h8000_0000, 64'h300_0000, 64'h0, 64'h2000_0000, 64'h8_0000_0000}),
    ExecuteRegionLength: 1024'({64'h2_0000_0000, 64'h1_0000, 64'h1000, 64'h1_0000, 64'h2000_0000, 64'h7_FFFF_FFFF}),
    NrCachedRegionRules: unsigned'(2),

PATCH_EOF
