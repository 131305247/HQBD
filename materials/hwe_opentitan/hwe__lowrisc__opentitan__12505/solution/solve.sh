#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_device/rtl/spi_device_pkg.sv b/hw/ip/spi_device/rtl/spi_device_pkg.sv
index c56fe82b2c011..8440381a38bb7 100644
--- a/hw/ip/spi_device/rtl/spi_device_pkg.sv
+++ b/hw/ip/spi_device/rtl/spi_device_pkg.sv
@@ -16,7 +16,6 @@ package spi_device_pkg;
     // Passthrough includes SCK also. The sck_en is pad out enable not CG
     // enable. The CG is placed in SPI_DEVICE IP.
     logic       sck;
-    logic       sck_gate_en; // TBD: place for CG?
     logic       sck_en;
 
     // CSb should be pull-up pad. In passthrough mode, CSb is directly connected
@@ -38,7 +37,6 @@ package spi_device_pkg;
   parameter passthrough_req_t PASSTHROUGH_REQ_DEFAULT = '{
     passthrough_en: 1'b 0,
     sck:            1'b 0,
-    sck_gate_en:    1'b 0,
     sck_en:         1'b 0,
     csb:            1'b 1,
     csb_en:         1'b 0,
diff --git a/hw/ip/spi_device/rtl/spi_passthrough.sv b/hw/ip/spi_device/rtl/spi_passthrough.sv
index 25a078d3cccb9..1d166bc208a00 100644
--- a/hw/ip/spi_device/rtl/spi_passthrough.sv
+++ b/hw/ip/spi_device/rtl/spi_passthrough.sv
@@ -639,9 +639,19 @@ module spi_passthrough
     else         host_s_en_o <= host_s_en_inclk;
   end
 
-  assign passthrough_o.sck_gate_en = sck_gate_en;
-  assign passthrough_o.sck         = host_sck_i;
-  assign passthrough_o.sck_en      = 1'b 1;
+  logic pt_gated_sck;
+  prim_clock_gating #(
+    .NoFpgaGate    (1'b 0),
+    .FpgaBufGlobal (1'b 1) // Going outside of chip
+  ) u_pt_sck_cg (
+    .clk_i     (host_sck_i  ),
+    .en_i      (sck_gate_en ),
+    .test_en_i (1'b 0       ), // No FF connected to this gated SCK
+    .clk_o     (pt_gated_sck)
+  );
+
+  assign passthrough_o.sck    = pt_gated_sck;
+  assign passthrough_o.sck_en = 1'b 1;
 
   // CSb propagation:  csb_deassert signal should be an output of FF or latch to
   // make CSb glitch-free.
diff --git a/hw/ip/spi_host/dv/env/spi_passthrough_if.sv b/hw/ip/spi_host/dv/env/spi_passthrough_if.sv
index 8f84f3ddd6f20..25cc270ef613d 100644
--- a/hw/ip/spi_host/dv/env/spi_passthrough_if.sv
+++ b/hw/ip/spi_host/dv/env/spi_passthrough_if.sv
@@ -9,7 +9,6 @@ interface spi_passthrough_if
 
   bit       passthrough_en;
   bit       sck;
-  bit       sck_gate_en;
   bit       sck_en;
   bit       csb;
   bit       csb_en;
diff --git a/hw/ip/spi_host/rtl/spi_host.sv b/hw/ip/spi_host/rtl/spi_host.sv
index c8eecaadef4bf..56ea6ad3a4925 100644
--- a/hw/ip/spi_host/rtl/spi_host.sv
+++ b/hw/ip/spi_host/rtl/spi_host.sv
@@ -153,9 +153,6 @@ module spi_host
 
   end                   : gen_passthrough_ignore
 
-  logic unused_pt_sck_gate_en;
-  assign unused_pt_sck_gate_en = passthrough_i.sck_gate_en;
-
   assign passthrough_o.s = cio_sd_i;
   assign sd_i            = cio_sd_i;
 

PATCH_EOF
