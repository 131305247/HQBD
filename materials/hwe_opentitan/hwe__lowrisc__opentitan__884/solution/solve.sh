#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_top.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_top.sv
index 6b52812e82de6..247e18ee16466 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_top.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_top.sv
@@ -67,10 +67,10 @@ module flash_ctrl_reg_top (
     .HRspPass   (1'b1),
     .DReqPass   ({3{1'b1}}),
     .DRspPass   ({3{1'b1}}),
-    .HReqDepth  (4'h1),
-    .HRspDepth  (4'h1),
-    .DReqDepth  ({3{4'h1}}),
-    .DRspDepth  ({3{4'h1}})
+    .HReqDepth  (4'h0),
+    .HRspDepth  (4'h0),
+    .DReqDepth  ({3{4'h0}}),
+    .DRspDepth  ({3{4'h0}})
   ) u_socket (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/hmac/rtl/hmac_reg_top.sv b/hw/ip/hmac/rtl/hmac_reg_top.sv
index 23ff20507b328..d72bb4a124e00 100644
--- a/hw/ip/hmac/rtl/hmac_reg_top.sv
+++ b/hw/ip/hmac/rtl/hmac_reg_top.sv
@@ -65,10 +65,10 @@ module hmac_reg_top (
     .HRspPass   (1'b1),
     .DReqPass   ({2{1'b1}}),
     .DRspPass   ({2{1'b1}}),
-    .HReqDepth  (4'h1),
-    .HRspDepth  (4'h1),
-    .DReqDepth  ({2{4'h1}}),
-    .DRspDepth  ({2{4'h1}})
+    .HReqDepth  (4'h0),
+    .HRspDepth  (4'h0),
+    .DReqDepth  ({2{4'h0}}),
+    .DRspDepth  ({2{4'h0}})
   ) u_socket (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/spi_device/rtl/spi_device_reg_top.sv b/hw/ip/spi_device/rtl/spi_device_reg_top.sv
index f7f1893845827..016232b10c814 100644
--- a/hw/ip/spi_device/rtl/spi_device_reg_top.sv
+++ b/hw/ip/spi_device/rtl/spi_device_reg_top.sv
@@ -65,10 +65,10 @@ module spi_device_reg_top (
     .HRspPass   (1'b1),
     .DReqPass   ({2{1'b1}}),
     .DRspPass   ({2{1'b1}}),
-    .HReqDepth  (4'h1),
-    .HRspDepth  (4'h1),
-    .DReqDepth  ({2{4'h1}}),
-    .DRspDepth  ({2{4'h1}})
+    .HReqDepth  (4'h0),
+    .HRspDepth  (4'h0),
+    .DReqDepth  ({2{4'h0}}),
+    .DRspDepth  ({2{4'h0}})
   ) u_socket (
     .clk_i,
     .rst_ni,
diff --git a/util/reggen/reg_top.sv.tpl b/util/reggen/reg_top.sv.tpl
index 0cebd04c0e810..21d6bff1efa1c 100644
--- a/util/reggen/reg_top.sv.tpl
+++ b/util/reggen/reg_top.sv.tpl
@@ -84,10 +84,10 @@ module ${block.name}_reg_top ${print_param(params)}(
     .HRspPass   (1'b1),
     .DReqPass   ({${num_dsp}{1'b1}}),
     .DRspPass   ({${num_dsp}{1'b1}}),
-    .HReqDepth  (4'h1),
-    .HRspDepth  (4'h1),
-    .DReqDepth  ({${num_dsp}{4'h1}}),
-    .DRspDepth  ({${num_dsp}{4'h1}})
+    .HReqDepth  (4'h0),
+    .HRspDepth  (4'h0),
+    .DReqDepth  ({${num_dsp}{4'h0}}),
+    .DRspDepth  ({${num_dsp}{4'h0}})
   ) u_socket (
     .clk_i,
     .rst_ni,

PATCH_EOF
