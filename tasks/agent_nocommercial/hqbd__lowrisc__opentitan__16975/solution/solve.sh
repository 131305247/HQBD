#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_device/rtl/spi_device.sv b/hw/ip/spi_device/rtl/spi_device.sv
index a83ccc43162bc..83c7df3508b43 100644
--- a/hw/ip/spi_device/rtl/spi_device.sv
+++ b/hw/ip/spi_device/rtl/spi_device.sv
@@ -1781,6 +1781,8 @@ module spi_device
     .clk_out_i (clk_spi_out_buf),
 
     // Configurations
+    .cfg_cpol_i (cpol),
+
     .cfg_cmd_filter_i (cmd_filter),
 
     .cfg_addr_mask_i  (addr_swap_mask),
@@ -1800,6 +1802,7 @@ module spi_device
 
     // Host SPI
     .host_sck_i  (cio_sck_i),
+    .host_isck_i (sck_n    ), // inverted cio_sck_i
     .host_csb_i  (cio_csb_i),
     .host_s_i    (cio_sd_i),
     .host_s_o    (passthrough_sd),
diff --git a/hw/ip/spi_device/rtl/spi_passthrough.sv b/hw/ip/spi_device/rtl/spi_passthrough.sv
index 556bc071a205e..cf2fa502b701f 100644
--- a/hw/ip/spi_device/rtl/spi_passthrough.sv
+++ b/hw/ip/spi_device/rtl/spi_passthrough.sv
@@ -80,6 +80,14 @@ module spi_passthrough
 
   // Configurations
   //
+  // Clock polarity
+  //
+  // CFG.CPOL informs the logic if the host sends inverted SCK or not. If
+  // CFG.CPOL is set, the filtering logic needs to account for the inverted
+  // clock. The logic gates the `host_inverted_sck_i` then sends out the
+  // inverted clock rather than `host_sck_i`.
+  input cfg_cpol_i,
+
   // command filter information is given as 256bit register. It is subject to be
   // changed if command config is stored in DPSRAM. If that is supported, the
   // command config is valid at the 6th command cycle and given only 8 bits.
@@ -114,6 +122,7 @@ module spi_passthrough
   // and cmdparse, but passthrough has to implement its own s2p and cmdparse to
   // support the A/B binary scheme.
   input              host_sck_i,
+  input              host_isck_i, // inverted SCK for CPOL:=1 case
   input              host_csb_i,
   input        [3:0] host_s_i,
   output logic [3:0] host_s_o,    // clk_out_i domain
@@ -622,7 +631,7 @@ module spi_passthrough
     else         host_s_en_o <= host_s_en_inclk;
   end
 
-  logic pt_gated_sck;
+  logic pt_gated_sck, pt_gated_isck, pt_gated_isck_inv;
   prim_clock_gating #(
     .NoFpgaGate    (1'b 0),
     .FpgaBufGlobal (1'b 1) // Going outside of chip
@@ -632,8 +641,18 @@ module spi_passthrough
     .test_en_i (1'b 0       ), // No FF connected to this gated SCK
     .clk_o     (pt_gated_sck)
   );
+  prim_clock_gating #(
+    .NoFpgaGate    (1'b 0),
+    .FpgaBufGlobal (1'b 1)  // Going outside of chip
+  ) u_pt_isck_cg (
+    .clk_i     (host_isck_i  ),
+    .en_i      (sck_gate_en  ),
+    .test_en_i (1'b 0        ), // No FF connected to this gated SCK
+    .clk_o     (pt_gated_isck)
+  );
+  assign pt_gated_isck_inv = ~pt_gated_isck;
 
-  assign passthrough_o.sck    = pt_gated_sck;
+  assign passthrough_o.sck    = (cfg_cpol_i) ? pt_gated_isck_inv : pt_gated_sck;
   assign passthrough_o.sck_en = 1'b 1;
 
   // CSb propagation:  csb_deassert signal should be an output of FF or latch to

PATCH_EOF
