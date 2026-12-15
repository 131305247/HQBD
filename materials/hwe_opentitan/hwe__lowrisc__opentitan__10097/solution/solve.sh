#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_device/rtl/spi_device.sv b/hw/ip/spi_device/rtl/spi_device.sv
index b5600db24586b..fa0bdc2243ab2 100644
--- a/hw/ip/spi_device/rtl/spi_device.sv
+++ b/hw/ip/spi_device/rtl/spi_device.sv
@@ -140,6 +140,19 @@ module spi_device
   sram_l2m_t sys_sram_l2m [SysSramEnd]; // FW, CMDFIFO, ADDRFIFO
   sram_m2l_t sys_sram_m2l [SysSramEnd];
 
+  // Arbiter among Upload CmdFifo/AddrFifo & FW access
+  logic [SysSramEnd-1:0] sys_sram_req                ;
+  logic [SysSramEnd-1:0] sys_sram_gnt                ;
+  logic                  sys_sram_fw_gnt             ;
+  logic [SramAw-1:0]     sys_sram_addr   [SysSramEnd];
+  logic [SysSramEnd-1:0] sys_sram_write              ;
+  logic [SramDw-1:0]     sys_sram_wdata  [SysSramEnd];
+  logic [SramDw-1:0]     sys_sram_wmask  [SysSramEnd];
+  logic [SysSramEnd-1:0] sys_sram_rvalid             ;
+  logic [SramDw-1:0]     sys_sram_rdata  [SysSramEnd];
+  logic [1:0]            sys_sram_rerror [SysSramEnd];
+
+
   logic       cmdfifo_rvalid, cmdfifo_rready;
   logic [7:0] cmdfifo_rdata;
   logic       cmdfifo_notempty;
@@ -1389,9 +1402,11 @@ module spi_device
 
     .sys_cmdfifo_sram_o (sys_sram_l2m[SysSramCmdFifo]),
     .sys_cmdfifo_sram_i (sys_sram_m2l[SysSramCmdFifo]),
+    .sys_cmdfifo_gnt_i  (sys_sram_gnt[SysSramCmdFifo]),
 
     .sys_addrfifo_sram_o (sys_sram_l2m[SysSramAddrFifo]),
     .sys_addrfifo_sram_i (sys_sram_m2l[SysSramAddrFifo]),
+    .sys_addrfifo_gnt_i  (sys_sram_gnt[SysSramAddrFifo]),
 
     // SYS clock FIFO interface
     .sys_cmdfifo_rvalid_o (cmdfifo_rvalid),
@@ -1670,18 +1685,6 @@ module spi_device
   ////////////////////
   // Common modules //
   ////////////////////
-  // Arbiter among Upload CmdFifo/AddrFifo & FW access
-  logic [SysSramEnd-1:0] sys_sram_req                ;
-  logic [SysSramEnd-1:0] sys_sram_gnt                ;
-  logic                  sys_sram_fw_gnt             ;
-  logic [SramAw-1:0]     sys_sram_addr   [SysSramEnd];
-  logic [SysSramEnd-1:0] sys_sram_write              ;
-  logic [SramDw-1:0]     sys_sram_wdata  [SysSramEnd];
-  logic [SramDw-1:0]     sys_sram_wmask  [SysSramEnd];
-  logic [SysSramEnd-1:0] sys_sram_rvalid             ;
-  logic [SramDw-1:0]     sys_sram_rdata  [SysSramEnd];
-  logic [1:0]            sys_sram_rerror [SysSramEnd];
-
 
   logic [SramDw-1:0] sys_sram_l2m_fw_wmask;
 
@@ -1745,9 +1748,6 @@ module spi_device
     `ASSERT(ReqAlwaysAccepted_A, sys_sram_req[i] |-> sys_sram_gnt[i])
   end : g_sram_connect
 
-  logic unused_sys_sram_gnt;
-  assign unused_sys_sram_gnt = ^sys_sram_gnt;
-
   prim_sram_arbiter #(
     .N      (SysSramEnd),
     .SramDw (SramDw),
diff --git a/hw/ip/spi_device/rtl/spid_upload.sv b/hw/ip/spi_device/rtl/spid_upload.sv
index eae6127302aab..5d7ab1adeb541 100644
--- a/hw/ip/spi_device/rtl/spid_upload.sv
+++ b/hw/ip/spi_device/rtl/spid_upload.sv
@@ -66,8 +66,10 @@ module spid_upload
   // Arbiter among these + SW access is in the SPID top module
   output sram_l2m_t sys_cmdfifo_sram_o,
   input  sram_m2l_t sys_cmdfifo_sram_i,
+  input             sys_cmdfifo_gnt_i, // from arbiter
   output sram_l2m_t sys_addrfifo_sram_o,
   input  sram_m2l_t sys_addrfifo_sram_i,
+  input             sys_addrfifo_gnt_i, // from arbiter
 
   // FIFO access in sys_clk (CMDFIFO/ ADDRFIFO)
   output logic       sys_cmdfifo_rvalid_o,
@@ -451,7 +453,7 @@ module spid_upload
   assign sys_sram_rvalid [SramCmdFifo] = sys_cmdfifo_sram_i.rvalid;
   assign sys_sram_rdata  [SramCmdFifo] = sys_cmdfifo_sram_i.rdata ;
   assign sys_sram_rerror [SramCmdFifo] = sys_cmdfifo_sram_i.rerror;
-  assign sys_sram_gnt    [SramCmdFifo] = sys_sram_req[SramCmdFifo];
+  assign sys_sram_gnt    [SramCmdFifo] = sys_cmdfifo_gnt_i;
 
   // AddrFifo
   prim_fifo_async_sram_adapter #(
@@ -511,7 +513,7 @@ module spid_upload
   assign sys_sram_rvalid [SramAddrFifo] = sys_addrfifo_sram_i.rvalid;
   assign sys_sram_rdata  [SramAddrFifo] = sys_addrfifo_sram_i.rdata ;
   assign sys_sram_rerror [SramAddrFifo] = sys_addrfifo_sram_i.rerror;
-  assign sys_sram_gnt    [SramAddrFifo] = sys_sram_req[SramAddrFifo];
+  assign sys_sram_gnt    [SramAddrFifo] = sys_addrfifo_gnt_i;
 
   // Payload Buffer
   spid_fifo2sram_adapter #(

PATCH_EOF
