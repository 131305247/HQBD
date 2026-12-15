#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_device/data/spi_device.hjson b/hw/ip/spi_device/data/spi_device.hjson
index c231f684b74b4..6b605b2908f8a 100644
--- a/hw/ip/spi_device/data/spi_device.hjson
+++ b/hw/ip/spi_device/data/spi_device.hjson
@@ -517,7 +517,8 @@
       fields: [
         { bits: "0"
           name: "busy"
-          desc: "BUSY"
+          desc: '''BUSY signal is cleared when CSb is high. SW should read
+            back the register to confirm the value is cleared.'''
           swaccess: "rw0c"
           hwaccess: "hrw"
           tags: [
diff --git a/hw/ip/spi_device/doc/_index.md b/hw/ip/spi_device/doc/_index.md
index 13b279c64f0cd..833a01a1fef85 100644
--- a/hw/ip/spi_device/doc/_index.md
+++ b/hw/ip/spi_device/doc/_index.md
@@ -410,6 +410,13 @@ Except BUSY bit, other bits are controlled by SW.
 BUSY bit is set by HW when it receives any commands that are uploaded to the FIFOs.
 SW may clear BUSY bit when it completes the received commands (e.g Erase/ Program).
 
+If BUSY is set, SPI_DEVICE IP blocks the passhthrough interface in Passthrough mode.
+The blocking of the interface occurs in SPI transaction idle state (CSb == 1).
+However, due to the instrinsic delay of the CDC, CSb transition is delayed by 2 SYS_CLK cycles.
+It may introduce a corner case when the host system starts sending a SPI transaction while SW may clear the BUSY signal.
+In that case, the blocking and unblocking of the passthrough may happen while SPI is active.
+The HW behavior in this scenario is not determined.
+
 If the host sends the Write Status commands, the commands are not processed in this module.
 SW must configure the remaining command information entries to upload the Write Status commands to the FIFOs.
 
diff --git a/hw/ip/spi_device/rtl/spi_device.sv b/hw/ip/spi_device/rtl/spi_device.sv
index 142b3fd5c31cb..79204f32753b7 100644
--- a/hw/ip/spi_device/rtl/spi_device.sv
+++ b/hw/ip/spi_device/rtl/spi_device.sv
@@ -1514,6 +1514,22 @@ module spi_device
   /////////////////////
   // SPI Passthrough //
   /////////////////////
+
+  // Passthrough block
+  // signal: sys_csb_syncd -> sysclock 2FF CSb
+  // signal: sys_busy  -> output of u_status readstatus_d[0]
+  //              set by CSb deassertion pulse & BUSY(SCK)
+  //              clr by CSb = 1 & SW writing 0
+  //
+  // NOTE: there will be a gap between the actual assertion of CSb and the CSb
+  //   syncd event visible in the u_status BUSY logic (2FF @ SYS_CLK). So,
+  //   there's chance that the SW may clear the BUSY right at the CSb
+  //   assertion event. If that happens, passthrough block may set during SPI
+  //   transaction. The behavior of the SPI_DEVICE in this scenario is
+  //   undeterminstic.
+  logic  sys_passthrough_block;
+  assign sys_passthrough_block = readstatus_d[0];
+
   spi_passthrough u_passthrough (
     .clk_i     (clk_spi_in_buf),
     .rst_ni    (rst_spi_n),
@@ -1534,6 +1550,9 @@ module spi_device
 
     .spi_mode_i       (spi_mode),
 
+    // Control: BUSY block
+    .passthrough_block_i (sys_passthrough_block),
+
     // Host SPI
     .host_sck_i  (cio_sck_i),
     .host_csb_i  (cio_csb_i),
diff --git a/hw/ip/spi_device/rtl/spi_passthrough.sv b/hw/ip/spi_device/rtl/spi_passthrough.sv
index 9d9df3e8b7427..25a078d3cccb9 100644
--- a/hw/ip/spi_device/rtl/spi_passthrough.sv
+++ b/hw/ip/spi_device/rtl/spi_passthrough.sv
@@ -100,6 +100,11 @@ module spi_passthrough
 
   input spi_mode_e spi_mode_i,
 
+  // Control: Passthrough block
+  //   If passthrough_block_i is 1, the passthrough is turned off.
+  //   The signal should be changed when CSb is high (SPI inactive).
+  input passthrough_block_i,
+
   // Command Info structure
   input cmd_info_t [NumTotalCmdInfo-1:0] cmd_info_i,
 
@@ -644,7 +649,7 @@ module spi_passthrough
   assign passthrough_o.csb    = host_csb_i | csb_deassert_outclk ;
 
   // passthrough_en
-  assign passthrough_o.passthrough_en = is_active ;
+  assign passthrough_o.passthrough_en = is_active && !passthrough_block_i;
 
   // - END:   Passthrough Mux (!important) ------------------------------------
 

PATCH_EOF
