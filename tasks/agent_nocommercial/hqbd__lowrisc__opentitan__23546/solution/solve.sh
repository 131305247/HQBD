#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_device/rtl/spi_cmdparse.sv b/hw/ip/spi_device/rtl/spi_cmdparse.sv
index 509b2cc15f557..4d58d1238b1ee 100644
--- a/hw/ip/spi_device/rtl/spi_cmdparse.sv
+++ b/hw/ip/spi_device/rtl/spi_cmdparse.sv
@@ -30,6 +30,10 @@ module spi_cmdparse
   // Read Status module as Index 0 is pre-assigned to Read Status.
   input cmd_info_t [NumTotalCmdInfo-1:0] cmd_info_i,
 
+  // Busy status at the beginning of the transaction.
+  // Used to block some commands.
+  input sck_status_busy_i,
+
   // control to spi_s2p
   output io_mode_e io_mode_o,
 
@@ -191,13 +195,13 @@ module spi_cmdparse
                           && (data_i == cmd_info_i[CmdInfoReadJedecId].opcode);
   assign opcode_readsfdp = cmd_info_i[CmdInfoReadSfdp].valid
                          && (data_i == cmd_info_i[CmdInfoReadSfdp].opcode);
-  assign opcode_en4b = cmd_info_i[CmdInfoEn4B].valid
+  assign opcode_en4b = !sck_status_busy_i && cmd_info_i[CmdInfoEn4B].valid
                      && (data_i == cmd_info_i[CmdInfoEn4B].opcode);
-  assign opcode_ex4b = cmd_info_i[CmdInfoEx4B].valid
+  assign opcode_ex4b = !sck_status_busy_i && cmd_info_i[CmdInfoEx4B].valid
                      && (data_i == cmd_info_i[CmdInfoEx4B].opcode);
-  assign opcode_wren = cmd_info_i[CmdInfoWrEn].valid
+  assign opcode_wren = !sck_status_busy_i && cmd_info_i[CmdInfoWrEn].valid
                      && (data_i == cmd_info_i[CmdInfoWrEn].opcode);
-  assign opcode_wrdi = cmd_info_i[CmdInfoWrDi].valid
+  assign opcode_wrdi = !sck_status_busy_i && cmd_info_i[CmdInfoWrDi].valid
                      && (data_i == cmd_info_i[CmdInfoWrDi].opcode);
 
   always_comb begin
@@ -272,7 +276,7 @@ module spi_cmdparse
 
   // Check upload field in the cmd_info
   logic upload;
-  assign upload = cmd_info_d.upload;
+  assign upload = cmd_info_d.upload && !sck_status_busy_i;
 
   // Intercept: Latched in SCK
   always_ff @(posedge clk_i or negedge rst_ni) begin
diff --git a/hw/ip/spi_device/rtl/spi_device.sv b/hw/ip/spi_device/rtl/spi_device.sv
index e4d582fe646e3..0382bf359ac05 100644
--- a/hw/ip/spi_device/rtl/spi_device.sv
+++ b/hw/ip/spi_device/rtl/spi_device.sv
@@ -284,6 +284,7 @@ module spi_device
   // Important status bits for tracking in the upload module
   logic cmd_sync_status_busy;
   logic cmd_sync_status_wel;
+  logic sck_status_busy;
 
   // Read Status input and broadcast
   logic sck_status_busy_set;       // set by HW (upload)
@@ -1114,6 +1115,8 @@ module spi_device
 
     .cmd_info_i   (cmd_info),
 
+    .sck_status_busy_i(sck_status_busy),
+
     .io_mode_o    (sub_iomode[IoModeCmdParse]),
 
     .sel_dp_o          (cmd_dp_sel),
@@ -1250,6 +1253,7 @@ module spi_device
     .inclk_status_commit_i  (s2p_data_valid),
     .cmd_sync_status_busy_o (cmd_sync_status_busy),
     .cmd_sync_status_wel_o  (cmd_sync_status_wel),
+    .sck_status_busy_o      (sck_status_busy),
     .csb_busy_broadcast_o   (csb_status_busy_broadcast) // SCK domain
   );
 
diff --git a/hw/ip/spi_device/rtl/spid_status.sv b/hw/ip/spi_device/rtl/spid_status.sv
index a09cc34fb424d..6656b0a9efc08 100644
--- a/hw/ip/spi_device/rtl/spid_status.sv
+++ b/hw/ip/spi_device/rtl/spid_status.sv
@@ -76,6 +76,9 @@ module spid_status
   output logic cmd_sync_status_busy_o,
   output logic cmd_sync_status_wel_o,
 
+  // Represents current busy bit, for cmdparse to block commands.
+  output logic sck_status_busy_o,
+
   // indicator of busy for blocking passthrough
   output logic csb_busy_broadcast_o // CSB domain
 );
@@ -216,6 +219,7 @@ module spid_status
 
   assign cmd_sync_status_busy_o = sck_status_to_commit[BitBusy];
   assign cmd_sync_status_wel_o = sck_status_to_commit[BitWe];
+  assign sck_status_busy_o = sck_status_committed[BitBusy];
 
   // Staged to Committed at CSb de-assertion
   // SW and the passthrough gate only receive the final values of

PATCH_EOF
