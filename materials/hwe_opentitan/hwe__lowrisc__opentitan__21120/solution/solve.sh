#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/spi_device/data/spi_device.hjson b/hw/ip/spi_device/data/spi_device.hjson
index 7defb9715c563..2876284d8cd36 100644
--- a/hw/ip/spi_device/data/spi_device.hjson
+++ b/hw/ip/spi_device/data/spi_device.hjson
@@ -446,6 +446,22 @@
       swaccess: "rw",
       hwaccess: "hro",
       fields: [
+        { bits: "0",
+          name: "FLASH_STATUS_FIFO_CLR",
+          swaccess: "rw1s",
+          hwaccess: "hrw",
+          desc: '''Set to clear the flash status FIFO.
+
+            When set to 1, resets the flash status FIFO used for synchronizing changes from firmware.
+            The reset should only be used when the upstream SPI host is known to be inactive.
+            This function is intended to allow restoring initial values when the upstream SPI host is reset.
+
+            This CSR automatically resets to 0.
+            '''
+          resval: "0",
+          tags: [// This CSR only briefly pulses to anything other than 0.
+                 "excl:CsrNonInitTests:CsrExclWrite"]
+        },
         { bits: "5:4",
           name: "MODE",
           desc: "SPI Device flash operation mode.",
@@ -663,17 +679,24 @@
           swaccess: "rw0c"
           hwaccess: "hrw"
         } // f: busy
-        { bits: "23:1"
+        { bits: "1"
+          name: "wel"
+          desc: '''WEL signal is cleared when CSb is high. SW should read
+            back the register to confirm the value is cleared.
+
+            Bit 1 (WEL) is a SW modifiable and HW modifiable field.
+            HW updates the WEL field when `WRDI` or `WREN` command is received.
+          '''
+          swaccess: "rw0c"
+          hwaccess: "hrw"
+        } // f: busy
+        { bits: "23:2"
           name: "status"
           desc: '''Rest of the status register.
 
             Fields other than the bit 0 (BUSY) and bit 1 (WEL) fields are
             SW-maintained fields. HW just reads and returns to the host system.
 
-            Bit 1 (WEL) is a SW modifiable and HW modifiable field. HW updates
-            the WEL field when `WRDI` or `WREN` command is received.
-
-            - [ 1]\: WEL
             - [ 2]\: BP0
             - [ 3]\: BP1
             - [ 4]\: BP2
@@ -826,7 +849,19 @@
       fields: [
         { bits: "7:0"
           name: "data"
-          desc: "read data"
+          desc: "command opcode"
+        }
+        { bits: "13"
+          name: "busy"
+          desc: "State of BUSY bit at command time"
+        }
+        { bits: "14"
+          name: "wel"
+          desc: "State of WEL bit at command time"
+        }
+        { bits: "15"
+          name: "addr4b_mode"
+          desc: "1 if address mode at command time is 4 Bytes, else 3 Bytes"
         }
       ]
     } // R: UPLOAD_CMDFIFO
diff --git a/hw/ip/spi_device/doc/registers.md b/hw/ip/spi_device/doc/registers.md
index 39077a7870aad..0a495a3da30dc 100644
--- a/hw/ip/spi_device/doc/registers.md
+++ b/hw/ip/spi_device/doc/registers.md
@@ -169,19 +169,20 @@ Alert Test Register
 Control register
 - Offset: `0x10`
 - Reset default: `0x10`
-- Reset mask: `0x30`
+- Reset mask: `0x31`
 
 ### Fields
 
 ```wavejson
-{"reg": [{"bits": 4}, {"name": "MODE", "bits": 2, "attr": ["rw"], "rotate": -90}, {"bits": 26}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
+{"reg": [{"name": "FLASH_STATUS_FIFO_CLR", "bits": 1, "attr": ["rw1s"], "rotate": -90}, {"bits": 3}, {"name": "MODE", "bits": 2, "attr": ["rw"], "rotate": -90}, {"bits": 26}], "config": {"lanes": 1, "fontsize": 10, "vspace": 230}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name                   |
-|:------:|:------:|:-------:|:-----------------------|
-|  31:6  |        |         | Reserved               |
-|  5:4   |   rw   |   0x1   | [MODE](#control--mode) |
-|  3:0   |        |         | Reserved               |
+|  Bits  |  Type  |  Reset  | Name                                                     |
+|:------:|:------:|:-------:|:---------------------------------------------------------|
+|  31:6  |        |         | Reserved                                                 |
+|  5:4   |   rw   |   0x1   | [MODE](#control--mode)                                   |
+|  3:1   |        |         | Reserved                                                 |
+|   0    |  rw1s  |   0x0   | [FLASH_STATUS_FIFO_CLR](#control--flash_status_fifo_clr) |
 
 ### CONTROL . MODE
 SPI Device flash operation mode.
@@ -194,6 +195,15 @@ SPI Device flash operation mode.
 
 Other values are reserved.
 
+### CONTROL . FLASH_STATUS_FIFO_CLR
+Set to clear the flash status FIFO.
+
+When set to 1, resets the flash status FIFO used for synchronizing changes from firmware.
+The reset should only be used when the upstream SPI host is known to be inactive.
+This function is intended to allow restoring initial values when the upstream SPI host is reset.
+
+This CSR automatically resets to 0.
+
 ## CFG
 Configuration Register
 - Offset: `0x14`
@@ -335,13 +345,14 @@ completed.
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "busy", "bits": 1, "attr": ["rw0c"], "rotate": -90}, {"name": "status", "bits": 23, "attr": ["rw"], "rotate": 0}, {"bits": 8}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
+{"reg": [{"name": "busy", "bits": 1, "attr": ["rw0c"], "rotate": -90}, {"name": "wel", "bits": 1, "attr": ["rw0c"], "rotate": -90}, {"name": "status", "bits": 22, "attr": ["rw"], "rotate": 0}, {"bits": 8}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
 ```
 
 |  Bits  |  Type  |  Reset  | Name                            |
 |:------:|:------:|:-------:|:--------------------------------|
 | 31:24  |        |         | Reserved                        |
-|  23:1  |   rw   |    x    | [status](#flash_status--status) |
+|  23:2  |   rw   |    x    | [status](#flash_status--status) |
+|   1    |  rw0c  |    x    | [wel](#flash_status--wel)       |
 |   0    |  rw0c  |    x    | [busy](#flash_status--busy)     |
 
 ### FLASH_STATUS . status
@@ -350,10 +361,6 @@ Rest of the status register.
 Fields other than the bit 0 (BUSY) and bit 1 (WEL) fields are
 SW-maintained fields. HW just reads and returns to the host system.
 
-Bit 1 (WEL) is a SW modifiable and HW modifiable field. HW updates
-the WEL field when `WRDI` or `WREN` command is received.
-
-- [ 1]\: WEL
 - [ 2]\: BP0
 - [ 3]\: BP1
 - [ 4]\: BP2
@@ -372,6 +379,13 @@ the WEL field when `WRDI` or `WREN` command is received.
 - [22]\: DRV1
 - [23]\: HOLD /RST
 
+### FLASH_STATUS . wel
+WEL signal is cleared when CSb is high. SW should read
+back the register to confirm the value is cleared.
+
+Bit 1 (WEL) is a SW modifiable and HW modifiable field.
+HW updates the WEL field when `WRDI` or `WREN` command is received.
+
 ### FLASH_STATUS . busy
 BUSY signal is cleared when CSb is high. SW should read
 back the register to confirm the value is cleared.
@@ -508,18 +522,22 @@ holds 256B of payload), the payload_start_idx is 2. SW should read from
 Command Fifo Read Port.
 - Offset: `0x44`
 - Reset default: `0x0`
-- Reset mask: `0xff`
+- Reset mask: `0xe0ff`
 
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "data", "bits": 8, "attr": ["ro"], "rotate": 0}, {"bits": 24}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
+{"reg": [{"name": "data", "bits": 8, "attr": ["ro"], "rotate": 0}, {"bits": 5}, {"name": "busy", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "wel", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "addr4b_mode", "bits": 1, "attr": ["ro"], "rotate": -90}, {"bits": 16}], "config": {"lanes": 1, "fontsize": 10, "vspace": 130}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name   | Description   |
-|:------:|:------:|:-------:|:-------|:--------------|
-|  31:8  |        |         |        | Reserved      |
-|  7:0   |   ro   |    x    | data   | read data     |
+|  Bits  |  Type  |  Reset  | Name        | Description                                                |
+|:------:|:------:|:-------:|:------------|:-----------------------------------------------------------|
+| 31:16  |        |         |             | Reserved                                                   |
+|   15   |   ro   |    x    | addr4b_mode | 1 if address mode at command time is 4 Bytes, else 3 Bytes |
+|   14   |   ro   |    x    | wel         | State of WEL bit at command time                           |
+|   13   |   ro   |    x    | busy        | State of BUSY bit at command time                          |
+|  12:8  |        |         |             | Reserved                                                   |
+|  7:0   |   ro   |    x    | data        | command opcode                                             |
 
 ## UPLOAD_ADDRFIFO
 Address Fifo Read Port.
diff --git a/hw/ip/spi_device/doc/theory_of_operation.md b/hw/ip/spi_device/doc/theory_of_operation.md
index 279b568aa9607..245cd35a4b74d 100644
--- a/hw/ip/spi_device/doc/theory_of_operation.md
+++ b/hw/ip/spi_device/doc/theory_of_operation.md
@@ -81,9 +81,11 @@ It means the update happens when the next SPI transaction is received.
 The BUSY bit in the CSR is the synchronized value of the STATUS BUSY bit in the SPI clock domain.
 Due to the CDC latency, SW may see the updated value (BUSY clear) with long delay.
 
-WEL bit can be controlled by SW and also by HW.
+The WEL bit can get updates from both HW and SW.
 HW updates WEL bit when it receives WREN(06h) or WRDI(04h) commands.
 The opcode can be configured via [`CMD_INFO_WREN`](registers.md#cmd_info_wren) and [`CMD_INFO_WRDI`](registers.md#cmd_info_wrdi).
+Meanwhile, SW may clear the WEL bit when it completes the received commands.
+Note that SW may only clear the WEL bit.
 
 The SW update of the STATUS register via [`FLASH_STATUS`](registers.md#flash_status) is not instantaneous.
 The IP stores the SW request into the asynchronous FIFO then the request is processed in the SPI clock domain.
@@ -93,6 +95,14 @@ SW sees the committed registers when reading the [`FLASH_STATUS`](registers.md#f
 
 The attached host system also reads back the committed registers via Read Status commands.
 This scheme is to guarantee the atomicity of the STATUS register.
+On every 8th SPI clock cycle, the SPI domain commits the latest resolved value to the committed registers.
+Each byte beat of the Read Status commands will return the latest committed value of the targeted register.
+A Read Status commands can thus repeatedly poll the BUSY bit and see updates in the same transaction.
+
+Again, note that the passthrough gate only updates after CSB makes a 0->1 transition, and it derives its value from the committed BUSY bit.
+After the BUSY bit is set, there must be at least one command before the gate will open again.
+Typically, a Read Status command follows any command that would set the BUSY bit, to check that the BUSY bit has cleared.
+This activity is sufficient to unblock passthrough for the next command.
 
 If the host sends the Write Status commands, the commands are not processed in this module.
 SW must configure the remaining command information entries to upload the Write Status commands to the FIFOs.
@@ -213,10 +223,14 @@ The `addr_mode` is used to determine the address size in the command.
 If `busy` field in the command information entry is set, the upload module also sets *BUSY* bit in the *STATUS* register.
 SW may clear the *BUSY* bit after processing the command.
 
+In addition, the HW stores some metadata alongside the opcode in the [`CMD FIFO`](registers.md#upload_cmdfifo).
+Included are the state of the address mode, the BUSY status bit, and the WEL status bit at the time the command was uploaded.
+With these, SW can determine what size the address should be and whether the uploaded command should be rejected.
+
 The upload module provides [`UPLOAD_STATUS`](registers.md#upload_status) and [`UPLOAD_STATUS2`](registers.md#upload_status2) CSRs for SW to parse the command, address, and payload.
 If a received command has payload, SW may read the payload from the Payload buffer starting from `payload_start_idx` address.
-In normal case, `payload_start_idx` in [`UPLOAD_STATUS2`](registers.md#upload_status2) shows **0**.
-In error case of the host sending more than the maximum allowed payload size (256B in the current version), the `payload_start_idx` may not be 0.
+In the normal case, `payload_start_idx` in [`UPLOAD_STATUS2`](registers.md#upload_status2) shows **0**.
+In the error case of the host sending more than the maximum allowed payload size (256B in the current version), the `payload_start_idx` may not be 0.
 It is expected that the `payload_depth` is maximum payload size, 256B if `payload_start_idx` is non-zero.
 In this scenario, SW should read from `payload_start_idx` to the end of the payload buffer then do a second read from the beginning of the buffer to the remained bytes.
 
diff --git a/hw/ip/spi_device/dv/env/seq_lib/spi_device_pass_base_vseq.sv b/hw/ip/spi_device/dv/env/seq_lib/spi_device_pass_base_vseq.sv
index c992b29839f8f..6c407ba6a248c 100644
--- a/hw/ip/spi_device/dv/env/seq_lib/spi_device_pass_base_vseq.sv
+++ b/hw/ip/spi_device/dv/env/seq_lib/spi_device_pass_base_vseq.sv
@@ -618,23 +618,28 @@ class spi_device_pass_base_vseq extends spi_device_base_vseq;
 
   virtual task clear_flash_busy_bit();
     bit busy;
-    uint wait_txn_count = 1;
+    uint wait_sck_count = 5;
     `uvm_info(`gfn, "Clearing flash busy bit", UVM_MEDIUM)
-    // Check if there is any ongoing SPI transaction
-    if (!cfg.spi_host_agent_cfg.vif.csb[FW_FLASH_CSB_ID]) begin
-      wait_txn_count++;
-    end
     // clear busy bit
     ral.flash_status.busy.set(0);
     csr_update(ral.flash_status);
     // The intent here is to check the flash_status after csr_wr and then read the register
     // after end of SPI transaction (since flash_status gets update after CSB is deasserted)
-    // Wait for end of SPI transaction
-    repeat (wait_txn_count) begin
-      @(posedge cfg.spi_host_agent_cfg.vif.csb[FW_FLASH_CSB_ID]);
-      `uvm_info(`gfn, "Detected end of SPI transaction", UVM_HIGH)
+    // First, ensure enough SPI clock cycles occur to make the transition into
+    // the SPI domain.
+    while (wait_sck_count > 0) begin
+      @(posedge cfg.spi_host_agent_cfg.vif.sck);
+      if (cfg.spi_host_agent_cfg.vif.csb[FW_FLASH_CSB_ID] == 0) begin
+        wait_sck_count--;
+      end else begin
+        wait_sck_count = 5;
+      end
     end
-    // Wait for 5 cycles after deassertion of CSB to allow for flash_status to get updated
+    // Wait for the SPI transaction to end.
+    @(posedge cfg.spi_host_agent_cfg.vif.csb[FW_FLASH_CSB_ID]);
+    `uvm_info(`gfn, "Detected end of SPI transaction", UVM_HIGH)
+    // Wait for 5 cycles after deassertion of CSB to allow for flash_status to
+    // get updated in the core clock domain.
     cfg.clk_rst_vif.wait_clks(5);
     get_flash_status_busy(busy);
     // If busy bit is not cleared, check once more else raise an error
diff --git a/hw/ip/spi_device/dv/env/spi_device_scoreboard.sv b/hw/ip/spi_device/dv/env/spi_device_scoreboard.sv
index 83fabafaba81e..9ba18d83b042e 100644
--- a/hw/ip/spi_device/dv/env/spi_device_scoreboard.sv
+++ b/hw/ip/spi_device/dv/env/spi_device_scoreboard.sv
@@ -154,8 +154,7 @@ class spi_device_scoreboard extends cip_base_scoreboard #(.CFG_T (spi_device_env
                 check_read_cmd_data_for_non_read_buffer(item, downstream_item);
               end
               InternalProcessCfgCmd: begin
-                // wel is the first bit of `flash_status.status`
-                bit prev_wel = `gmv(ral.flash_status.status) & 1'b1;
+                bit prev_wel = `gmv(ral.flash_status.wel);
                 if (`GET_OPCODE_VALID_AND_MATCH(cmd_info_en4b, item.opcode)) begin
                   if (cfg.en_cov) begin
                     cov.spi_device_addr_4b_enter_exit_command_cg.sample(
@@ -584,13 +583,18 @@ class spi_device_scoreboard extends cip_base_scoreboard #(.CFG_T (spi_device_env
       READ_STATUS_3: start_addr = 2;
       default: `uvm_error(`gfn, $sformatf("unexpected status opcode: 0x%0h", item.opcode))
     endcase
-    foreach (item.payload_q[i]) begin
-      // status has 3 bytes, if read OOB, it will wrap
-      int offset = (start_addr + i) % 3;
-      `DV_CHECK_CASE_EQ(item.payload_q[i], status[offset * 8 +: 8],
-          $sformatf("status mismatch, offset %0d, act: 0x%0h, exp: 0x%0h",
-              offset, item.payload_q[i], status[offset * 8 +: 8]))
-    end
+    // TODO(#21111): The value of the status register can change in the middle
+    // of SPI transactions. The SPI domain updates its values every 8 clocks.
+    // However, the SW / SYS domain only updates on CSB de-assertion, with the
+    // sampling point delayed by the CSB edge detector. In addition, the read
+    // commands no longer rotate through the registers.
+    //foreach (item.payload_q[i]) begin
+    //  // status has 3 bytes, if read OOB, it will wrap
+    //  int offset = (start_addr + i) % 3;
+    //  `DV_CHECK_CASE_EQ(item.payload_q[i], status[offset * 8 +: 8],
+    //      $sformatf("status mismatch, offset %0d, act: 0x%0h, exp: 0x%0h",
+    //          offset, item.payload_q[i], status[offset * 8 +: 8]))
+    //end
 
     if (cfg.en_cov) begin
       cov.flash_status_cg.sample(.status(status), .is_host_read(1), .sw_read_while_csb_active(0));
@@ -1083,7 +1087,8 @@ class spi_device_scoreboard extends cip_base_scoreboard #(.CFG_T (spi_device_env
       "upload_cmdfifo": begin
         if (!write && channel == DataChannel) begin
           `DV_CHECK_GT(upload_cmd_q.size, 0)
-          `DV_CHECK_EQ(item.d_data, upload_cmd_q.pop_front())
+          // TODO: Check addr4b_mode, wel, and busy bits
+          `DV_CHECK_EQ(item.d_data[7:0], upload_cmd_q.pop_front())
           update_cmdfifo_status();
         end
       end
diff --git a/hw/ip/spi_device/lint/spi_device.waiver b/hw/ip/spi_device/lint/spi_device.waiver
index f86b89a8e2963..1cc41bb2d4f9a 100644
--- a/hw/ip/spi_device/lint/spi_device.waiver
+++ b/hw/ip/spi_device/lint/spi_device.waiver
@@ -91,6 +91,9 @@ waive -rules RESET_MUX -location {spi_device.sv} \
 waive -rules RESET_DRIVER -location {spi_device.sv} \
       -regexp {'tpm_rst_n' is driven} \
       -comment "Async reset generation is required here"
+waive -rules RESET_DRIVER -location {spid_status.sv} \
+      -regexp {'status_fifo_rst_n' is driven} \
+      -comment "Async reset generation is required here"
 
 # clock inverter and muxes
 waive -rules CLOCK_MUX -location {spi_device.sv} -regexp {Clock 'sck_n' is driven by a multiplexer here, used as a clock 'clk_(out|src)_i'} \
diff --git a/hw/ip/spi_device/rtl/spi_device.sv b/hw/ip/spi_device/rtl/spi_device.sv
index f4d8c4be1131d..1a07c372dcaac 100644
--- a/hw/ip/spi_device/rtl/spi_device.sv
+++ b/hw/ip/spi_device/rtl/spi_device.sv
@@ -148,10 +148,10 @@ module spi_device
   logic [1:0]            sys_sram_rerror [SysSramEnd];
 
 
-  logic       cmdfifo_rvalid, cmdfifo_rready;
-  logic [7:0] cmdfifo_rdata;
-  logic       cmdfifo_notempty;
-  logic       cmdfifo_set_pulse;
+  logic        cmdfifo_rvalid, cmdfifo_rready;
+  logic [15:0] cmdfifo_rdata;
+  logic        cmdfifo_notempty;
+  logic        cmdfifo_set_pulse;
 
   logic        addrfifo_rvalid, addrfifo_rready;
   logic [31:0] addrfifo_rdata;
@@ -279,6 +279,10 @@ module spi_device
   // SPI clock de-assertion cannot be detected as no SCK at the time is given.
   logic sys_csb_deasserted_pulse;
 
+  // Important status bits for tracking in the upload module
+  logic cmd_sync_status_busy;
+  logic cmd_sync_status_wel;
+
   // Read Status input and broadcast
   logic sck_status_busy_set;       // set by HW (upload)
   logic csb_status_busy_broadcast; // from spid_status
@@ -367,7 +371,7 @@ module spi_device
   assign hw2reg.status.csb.d     = sys_csb_syncd;
   assign hw2reg.status.tpm_csb.d = sys_tpm_csb_syncd;
 
-  assign spi_mode = spi_mode_e'(reg2hw.control.q);
+  assign spi_mode = spi_mode_e'(reg2hw.control.mode.q);
 
   prim_edge_detector #(
     .Width (2),
@@ -1110,17 +1114,25 @@ module spi_device
   logic [23:0] readstatus_q;
   logic [23:0] readstatus_d;
 
-  assign readstatus_qe =  reg2hw.flash_status.busy.qe
-                       && reg2hw.flash_status.status.qe;
+  assign readstatus_qe =  reg2hw.flash_status.busy.qe &&
+                          reg2hw.flash_status.wel.qe &&
+                          reg2hw.flash_status.status.qe;
   assign readstatus_q = { reg2hw.flash_status.status.q,
+                          reg2hw.flash_status.wel.q,
                           reg2hw.flash_status.busy.q
                         };
   assign hw2reg.flash_status.busy.d   = readstatus_d[0];
-  assign hw2reg.flash_status.status.d = readstatus_d[23:1];
+  assign hw2reg.flash_status.wel.d    = readstatus_d[1];
+  assign hw2reg.flash_status.status.d = readstatus_d[23:2];
 
   assign sck_status_wr_set = (cmd_only_dp_sel == DpWrEn);
   assign sck_status_wr_clr = (cmd_only_dp_sel == DpWrDi);
 
+  logic flash_status_sync_fifo_clr;
+  assign flash_status_sync_fifo_clr = reg2hw.control.flash_status_fifo_clr.q;
+  assign hw2reg.control.flash_status_fifo_clr.d  = '0;
+  assign hw2reg.control.flash_status_fifo_clr.de = 1'b1;
+
   spid_status u_spid_status (
     .clk_i  (clk_spi_in_buf),
     .rst_ni (rst_spi_n),
@@ -1134,6 +1146,8 @@ module spi_device
 
     .sys_csb_deasserted_pulse_i (sys_csb_deasserted_pulse),
 
+    .sys_update_clr_i(flash_status_sync_fifo_clr),
+
     .sys_status_we_i (readstatus_qe),
     .sys_status_i    (readstatus_q),
     .sys_status_o    (readstatus_d),
@@ -1153,7 +1167,10 @@ module spi_device
     .inclk_we_set_i (sck_status_wr_set),
     .inclk_we_clr_i (sck_status_wr_clr),
 
-    .csb_busy_broadcast_o (csb_status_busy_broadcast) // SCK domain
+    .inclk_status_commit_i  (s2p_data_valid),
+    .cmd_sync_status_busy_o (cmd_sync_status_busy),
+    .cmd_sync_status_wel_o  (cmd_sync_status_wel),
+    .csb_busy_broadcast_o   (csb_status_busy_broadcast) // SCK domain
   );
 
   // Tie unused
@@ -1248,6 +1265,8 @@ module spi_device
     .spi_mode_i (spi_mode),
 
     .cmd_sync_cfg_addr_4b_en_i (cmd_sync_addr_4b_en),
+    .cmd_sync_status_wel_i     (cmd_sync_status_wel),
+    .cmd_sync_status_busy_i    (cmd_sync_status_busy),
 
     .cmd_only_info_i     (cmd_only_info_broadcast),
     .cmd_only_info_idx_i (cmd_only_info_idx_broadcast),
@@ -1269,10 +1288,22 @@ module spi_device
     .sys_payload_start_idx_o (payload_start_idx)
   );
   // FIFO connect
-  assign cmdfifo_rready = reg2hw.upload_cmdfifo.re;
-  assign hw2reg.upload_cmdfifo.d = cmdfifo_rdata;
+  assign cmdfifo_rready = reg2hw.upload_cmdfifo.data.re;
+  assign hw2reg.upload_cmdfifo.data.d = cmdfifo_rdata[7:0];
+  assign hw2reg.upload_cmdfifo.busy.d = cmdfifo_rdata[13];
+  assign hw2reg.upload_cmdfifo.wel.d = cmdfifo_rdata[14];
+  assign hw2reg.upload_cmdfifo.addr4b_mode.d = cmdfifo_rdata[15];
+  logic unused_cmdfifo_re;
+  assign unused_cmdfifo_re = ^{reg2hw.upload_cmdfifo.busy.re,
+                               reg2hw.upload_cmdfifo.wel.re,
+                               reg2hw.upload_cmdfifo.addr4b_mode.re};
   logic unused_cmdfifo_q;
-  assign unused_cmdfifo_q = ^{reg2hw.upload_cmdfifo.q, cmdfifo_rvalid};
+  assign unused_cmdfifo_q = ^{reg2hw.upload_cmdfifo.data.q,
+                              reg2hw.upload_cmdfifo.busy.q,
+                              reg2hw.upload_cmdfifo.wel.q,
+                              reg2hw.upload_cmdfifo.addr4b_mode.q,
+                              cmdfifo_rdata[12:8],
+                              cmdfifo_rvalid};
 
   assign addrfifo_rready = reg2hw.upload_addrfifo.re;
   assign hw2reg.upload_addrfifo.d = addrfifo_rdata;
diff --git a/hw/ip/spi_device/rtl/spi_device_reg_pkg.sv b/hw/ip/spi_device/rtl/spi_device_reg_pkg.sv
index 4488e51bd874e..87bee24e311bd 100644
--- a/hw/ip/spi_device/rtl/spi_device_reg_pkg.sv
+++ b/hw/ip/spi_device/rtl/spi_device_reg_pkg.sv
@@ -111,7 +111,12 @@ package spi_device_reg_pkg;
   } spi_device_reg2hw_alert_test_reg_t;
 
   typedef struct packed {
-    logic [1:0]  q;
+    struct packed {
+      logic [1:0]  q;
+    } mode;
+    struct packed {
+      logic        q;
+    } flash_status_fifo_clr;
   } spi_device_reg2hw_control_reg_t;
 
   typedef struct packed {
@@ -156,9 +161,13 @@ package spi_device_reg_pkg;
 
   typedef struct packed {
     struct packed {
-      logic [22:0] q;
+      logic [21:0] q;
       logic        qe;
     } status;
+    struct packed {
+      logic        q;
+      logic        qe;
+    } wel;
     struct packed {
       logic        q;
       logic        qe;
@@ -192,8 +201,22 @@ package spi_device_reg_pkg;
   } spi_device_reg2hw_mailbox_addr_reg_t;
 
   typedef struct packed {
-    logic [7:0]  q;
-    logic        re;
+    struct packed {
+      logic        q;
+      logic        re;
+    } addr4b_mode;
+    struct packed {
+      logic        q;
+      logic        re;
+    } wel;
+    struct packed {
+      logic        q;
+      logic        re;
+    } busy;
+    struct packed {
+      logic [7:0]  q;
+      logic        re;
+    } data;
   } spi_device_reg2hw_upload_cmdfifo_reg_t;
 
   typedef struct packed {
@@ -402,6 +425,13 @@ package spi_device_reg_pkg;
     } tpm_header_not_empty;
   } spi_device_hw2reg_intr_state_reg_t;
 
+  typedef struct packed {
+    struct packed {
+      logic        d;
+      logic        de;
+    } flash_status_fifo_clr;
+  } spi_device_hw2reg_control_reg_t;
+
   typedef struct packed {
     struct packed {
       logic        d;
@@ -429,7 +459,10 @@ package spi_device_reg_pkg;
       logic        d;
     } busy;
     struct packed {
-      logic [22:0] d;
+      logic        d;
+    } wel;
+    struct packed {
+      logic [21:0] d;
     } status;
   } spi_device_hw2reg_flash_status_reg_t;
 
@@ -464,7 +497,18 @@ package spi_device_reg_pkg;
   } spi_device_hw2reg_upload_status2_reg_t;
 
   typedef struct packed {
-    logic [7:0]  d;
+    struct packed {
+      logic [7:0]  d;
+    } data;
+    struct packed {
+      logic        d;
+    } busy;
+    struct packed {
+      logic        d;
+    } wel;
+    struct packed {
+      logic        d;
+    } addr4b_mode;
   } spi_device_hw2reg_upload_cmdfifo_reg_t;
 
   typedef struct packed {
@@ -516,20 +560,20 @@ package spi_device_reg_pkg;
 
   // Register -> HW type
   typedef struct packed {
-    spi_device_reg2hw_intr_state_reg_t intr_state; // [1508:1503]
-    spi_device_reg2hw_intr_enable_reg_t intr_enable; // [1502:1497]
-    spi_device_reg2hw_intr_test_reg_t intr_test; // [1496:1485]
-    spi_device_reg2hw_alert_test_reg_t alert_test; // [1484:1483]
-    spi_device_reg2hw_control_reg_t control; // [1482:1481]
-    spi_device_reg2hw_cfg_reg_t cfg; // [1480:1476]
-    spi_device_reg2hw_intercept_en_reg_t intercept_en; // [1475:1472]
-    spi_device_reg2hw_addr_mode_reg_t addr_mode; // [1471:1470]
-    spi_device_reg2hw_flash_status_reg_t flash_status; // [1469:1444]
-    spi_device_reg2hw_jedec_cc_reg_t jedec_cc; // [1443:1428]
-    spi_device_reg2hw_jedec_id_reg_t jedec_id; // [1427:1404]
-    spi_device_reg2hw_read_threshold_reg_t read_threshold; // [1403:1394]
-    spi_device_reg2hw_mailbox_addr_reg_t mailbox_addr; // [1393:1362]
-    spi_device_reg2hw_upload_cmdfifo_reg_t upload_cmdfifo; // [1361:1353]
+    spi_device_reg2hw_intr_state_reg_t intr_state; // [1516:1511]
+    spi_device_reg2hw_intr_enable_reg_t intr_enable; // [1510:1505]
+    spi_device_reg2hw_intr_test_reg_t intr_test; // [1504:1493]
+    spi_device_reg2hw_alert_test_reg_t alert_test; // [1492:1491]
+    spi_device_reg2hw_control_reg_t control; // [1490:1488]
+    spi_device_reg2hw_cfg_reg_t cfg; // [1487:1483]
+    spi_device_reg2hw_intercept_en_reg_t intercept_en; // [1482:1479]
+    spi_device_reg2hw_addr_mode_reg_t addr_mode; // [1478:1477]
+    spi_device_reg2hw_flash_status_reg_t flash_status; // [1476:1450]
+    spi_device_reg2hw_jedec_cc_reg_t jedec_cc; // [1449:1434]
+    spi_device_reg2hw_jedec_id_reg_t jedec_id; // [1433:1410]
+    spi_device_reg2hw_read_threshold_reg_t read_threshold; // [1409:1400]
+    spi_device_reg2hw_mailbox_addr_reg_t mailbox_addr; // [1399:1368]
+    spi_device_reg2hw_upload_cmdfifo_reg_t upload_cmdfifo; // [1367:1353]
     spi_device_reg2hw_upload_addrfifo_reg_t upload_addrfifo; // [1352:1320]
     spi_device_reg2hw_cmd_filter_mreg_t [255:0] cmd_filter; // [1319:1064]
     spi_device_reg2hw_addr_swap_mask_reg_t addr_swap_mask; // [1063:1032]
@@ -557,14 +601,15 @@ package spi_device_reg_pkg;
 
   // HW -> register type
   typedef struct packed {
-    spi_device_hw2reg_intr_state_reg_t intr_state; // [215:204]
-    spi_device_hw2reg_status_reg_t status; // [203:202]
-    spi_device_hw2reg_addr_mode_reg_t addr_mode; // [201:200]
-    spi_device_hw2reg_last_read_addr_reg_t last_read_addr; // [199:168]
-    spi_device_hw2reg_flash_status_reg_t flash_status; // [167:144]
-    spi_device_hw2reg_upload_status_reg_t upload_status; // [143:128]
-    spi_device_hw2reg_upload_status2_reg_t upload_status2; // [127:109]
-    spi_device_hw2reg_upload_cmdfifo_reg_t upload_cmdfifo; // [108:101]
+    spi_device_hw2reg_intr_state_reg_t intr_state; // [220:209]
+    spi_device_hw2reg_control_reg_t control; // [208:207]
+    spi_device_hw2reg_status_reg_t status; // [206:205]
+    spi_device_hw2reg_addr_mode_reg_t addr_mode; // [204:203]
+    spi_device_hw2reg_last_read_addr_reg_t last_read_addr; // [202:171]
+    spi_device_hw2reg_flash_status_reg_t flash_status; // [170:147]
+    spi_device_hw2reg_upload_status_reg_t upload_status; // [146:131]
+    spi_device_hw2reg_upload_status2_reg_t upload_status2; // [130:112]
+    spi_device_hw2reg_upload_cmdfifo_reg_t upload_cmdfifo; // [111:101]
     spi_device_hw2reg_upload_addrfifo_reg_t upload_addrfifo; // [100:69]
     spi_device_hw2reg_tpm_cap_reg_t tpm_cap; // [68:50]
     spi_device_hw2reg_tpm_status_reg_t tpm_status; // [49:40]
@@ -664,7 +709,7 @@ package spi_device_reg_pkg;
   parameter logic [31:0] SPI_DEVICE_ADDR_MODE_RESVAL = 32'h 0;
   parameter logic [31:0] SPI_DEVICE_LAST_READ_ADDR_RESVAL = 32'h 0;
   parameter logic [23:0] SPI_DEVICE_FLASH_STATUS_RESVAL = 24'h 0;
-  parameter logic [7:0] SPI_DEVICE_UPLOAD_CMDFIFO_RESVAL = 8'h 0;
+  parameter logic [15:0] SPI_DEVICE_UPLOAD_CMDFIFO_RESVAL = 16'h 0;
   parameter logic [31:0] SPI_DEVICE_UPLOAD_ADDRFIFO_RESVAL = 32'h 0;
   parameter logic [31:0] SPI_DEVICE_TPM_CMD_ADDR_RESVAL = 32'h 0;
   parameter logic [31:0] SPI_DEVICE_TPM_READ_FIFO_RESVAL = 32'h 0;
@@ -775,7 +820,7 @@ package spi_device_reg_pkg;
     4'b 1111, // index[14] SPI_DEVICE_MAILBOX_ADDR
     4'b 0011, // index[15] SPI_DEVICE_UPLOAD_STATUS
     4'b 0111, // index[16] SPI_DEVICE_UPLOAD_STATUS2
-    4'b 0001, // index[17] SPI_DEVICE_UPLOAD_CMDFIFO
+    4'b 0011, // index[17] SPI_DEVICE_UPLOAD_CMDFIFO
     4'b 1111, // index[18] SPI_DEVICE_UPLOAD_ADDRFIFO
     4'b 1111, // index[19] SPI_DEVICE_CMD_FILTER_0
     4'b 1111, // index[20] SPI_DEVICE_CMD_FILTER_1
diff --git a/hw/ip/spi_device/rtl/spi_device_reg_top.sv b/hw/ip/spi_device/rtl/spi_device_reg_top.sv
index 7f680583a7627..9bf7be91598ec 100644
--- a/hw/ip/spi_device/rtl/spi_device_reg_top.sv
+++ b/hw/ip/spi_device/rtl/spi_device_reg_top.sv
@@ -208,8 +208,10 @@ module spi_device_reg_top (
   logic alert_test_we;
   logic alert_test_wd;
   logic control_we;
-  logic [1:0] control_qs;
-  logic [1:0] control_wd;
+  logic control_flash_status_fifo_clr_qs;
+  logic control_flash_status_fifo_clr_wd;
+  logic [1:0] control_mode_qs;
+  logic [1:0] control_mode_wd;
   logic cfg_we;
   logic cfg_cpol_qs;
   logic cfg_cpol_wd;
@@ -244,8 +246,10 @@ module spi_device_reg_top (
   logic flash_status_we;
   logic flash_status_busy_qs;
   logic flash_status_busy_wd;
-  logic [22:0] flash_status_status_qs;
-  logic [22:0] flash_status_status_wd;
+  logic flash_status_wel_qs;
+  logic flash_status_wel_wd;
+  logic [21:0] flash_status_status_qs;
+  logic [21:0] flash_status_status_wd;
   logic jedec_cc_we;
   logic [7:0] jedec_cc_cc_qs;
   logic [7:0] jedec_cc_cc_wd;
@@ -269,7 +273,10 @@ module spi_device_reg_top (
   logic [8:0] upload_status2_payload_depth_qs;
   logic [7:0] upload_status2_payload_start_idx_qs;
   logic upload_cmdfifo_re;
-  logic [7:0] upload_cmdfifo_qs;
+  logic [7:0] upload_cmdfifo_data_qs;
+  logic upload_cmdfifo_busy_qs;
+  logic upload_cmdfifo_wel_qs;
+  logic upload_cmdfifo_addr4b_mode_qs;
   logic upload_addrfifo_re;
   logic [31:0] upload_addrfifo_qs;
   logic cmd_filter_0_we;
@@ -1935,18 +1942,46 @@ module spi_device_reg_top (
 
 
   // R[control]: V(False)
+  //   F[flash_status_fifo_clr]: 0:0
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessW1S),
+    .RESVAL  (1'h0),
+    .Mubi    (1'b0)
+  ) u_control_flash_status_fifo_clr (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (control_we),
+    .wd     (control_flash_status_fifo_clr_wd),
+
+    // from internal hardware
+    .de     (hw2reg.control.flash_status_fifo_clr.de),
+    .d      (hw2reg.control.flash_status_fifo_clr.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.control.flash_status_fifo_clr.q),
+    .ds     (),
+
+    // to register interface (read)
+    .qs     (control_flash_status_fifo_clr_qs)
+  );
+
+  //   F[mode]: 5:4
   prim_subreg #(
     .DW      (2),
     .SwAccess(prim_subreg_pkg::SwAccessRW),
     .RESVAL  (2'h1),
     .Mubi    (1'b0)
-  ) u_control (
+  ) u_control_mode (
     .clk_i   (clk_i),
     .rst_ni  (rst_ni),
 
     // from register interface
     .we     (control_we),
-    .wd     (control_wd),
+    .wd     (control_mode_wd),
 
     // from internal hardware
     .de     (1'b0),
@@ -1954,11 +1989,11 @@ module spi_device_reg_top (
 
     // to internal hardware
     .qe     (),
-    .q      (reg2hw.control.q),
+    .q      (reg2hw.control.mode.q),
     .ds     (),
 
     // to register interface (read)
-    .qs     (control_qs)
+    .qs     (control_mode_qs)
   );
 
 
@@ -2298,7 +2333,7 @@ module spi_device_reg_top (
 
   // R[flash_status]: V(True)
   logic flash_status_qe;
-  logic [1:0] flash_status_flds_we;
+  logic [2:0] flash_status_flds_we;
   assign flash_status_qe = &flash_status_flds_we;
   //   F[busy]: 0:0
   prim_subreg_ext #(
@@ -2316,16 +2351,32 @@ module spi_device_reg_top (
   );
   assign reg2hw.flash_status.busy.qe = flash_status_qe;
 
-  //   F[status]: 23:1
+  //   F[wel]: 1:1
+  prim_subreg_ext #(
+    .DW    (1)
+  ) u_flash_status_wel (
+    .re     (flash_status_re),
+    .we     (flash_status_we),
+    .wd     (flash_status_wel_wd),
+    .d      (hw2reg.flash_status.wel.d),
+    .qre    (),
+    .qe     (flash_status_flds_we[1]),
+    .q      (reg2hw.flash_status.wel.q),
+    .ds     (),
+    .qs     (flash_status_wel_qs)
+  );
+  assign reg2hw.flash_status.wel.qe = flash_status_qe;
+
+  //   F[status]: 23:2
   prim_subreg_ext #(
-    .DW    (23)
+    .DW    (22)
   ) u_flash_status_status (
     .re     (flash_status_re),
     .we     (flash_status_we),
     .wd     (flash_status_status_wd),
     .d      (hw2reg.flash_status.status.d),
     .qre    (),
-    .qe     (flash_status_flds_we[1]),
+    .qe     (flash_status_flds_we[2]),
     .q      (reg2hw.flash_status.status.q),
     .ds     (),
     .qs     (flash_status_status_qs)
@@ -2668,18 +2719,64 @@ module spi_device_reg_top (
 
 
   // R[upload_cmdfifo]: V(True)
+  //   F[data]: 7:0
   prim_subreg_ext #(
     .DW    (8)
-  ) u_upload_cmdfifo (
+  ) u_upload_cmdfifo_data (
     .re     (upload_cmdfifo_re),
     .we     (1'b0),
     .wd     ('0),
-    .d      (hw2reg.upload_cmdfifo.d),
-    .qre    (reg2hw.upload_cmdfifo.re),
+    .d      (hw2reg.upload_cmdfifo.data.d),
+    .qre    (reg2hw.upload_cmdfifo.data.re),
     .qe     (),
-    .q      (reg2hw.upload_cmdfifo.q),
+    .q      (reg2hw.upload_cmdfifo.data.q),
     .ds     (),
-    .qs     (upload_cmdfifo_qs)
+    .qs     (upload_cmdfifo_data_qs)
+  );
+
+  //   F[busy]: 13:13
+  prim_subreg_ext #(
+    .DW    (1)
+  ) u_upload_cmdfifo_busy (
+    .re     (upload_cmdfifo_re),
+    .we     (1'b0),
+    .wd     ('0),
+    .d      (hw2reg.upload_cmdfifo.busy.d),
+    .qre    (reg2hw.upload_cmdfifo.busy.re),
+    .qe     (),
+    .q      (reg2hw.upload_cmdfifo.busy.q),
+    .ds     (),
+    .qs     (upload_cmdfifo_busy_qs)
+  );
+
+  //   F[wel]: 14:14
+  prim_subreg_ext #(
+    .DW    (1)
+  ) u_upload_cmdfifo_wel (
+    .re     (upload_cmdfifo_re),
+    .we     (1'b0),
+    .wd     ('0),
+    .d      (hw2reg.upload_cmdfifo.wel.d),
+    .qre    (reg2hw.upload_cmdfifo.wel.re),
+    .qe     (),
+    .q      (reg2hw.upload_cmdfifo.wel.q),
+    .ds     (),
+    .qs     (upload_cmdfifo_wel_qs)
+  );
+
+  //   F[addr4b_mode]: 15:15
+  prim_subreg_ext #(
+    .DW    (1)
+  ) u_upload_cmdfifo_addr4b_mode (
+    .re     (upload_cmdfifo_re),
+    .we     (1'b0),
+    .wd     ('0),
+    .d      (hw2reg.upload_cmdfifo.addr4b_mode.d),
+    .qre    (reg2hw.upload_cmdfifo.addr4b_mode.re),
+    .qe     (),
+    .q      (reg2hw.upload_cmdfifo.addr4b_mode.q),
+    .ds     (),
+    .qs     (upload_cmdfifo_addr4b_mode_qs)
   );
 
 
@@ -18769,7 +18866,9 @@ module spi_device_reg_top (
   assign alert_test_wd = reg_wdata[0];
   assign control_we = addr_hit[4] & reg_we & !reg_error;
 
-  assign control_wd = reg_wdata[5:4];
+  assign control_flash_status_fifo_clr_wd = reg_wdata[0];
+
+  assign control_mode_wd = reg_wdata[5:4];
   assign cfg_we = addr_hit[5] & reg_we & !reg_error;
 
   assign cfg_cpol_wd = reg_wdata[0];
@@ -18801,7 +18900,9 @@ module spi_device_reg_top (
 
   assign flash_status_busy_wd = reg_wdata[0];
 
-  assign flash_status_status_wd = reg_wdata[23:1];
+  assign flash_status_wel_wd = reg_wdata[1];
+
+  assign flash_status_status_wd = reg_wdata[23:2];
   assign jedec_cc_we = addr_hit[11] & reg_we & !reg_error;
 
   assign jedec_cc_cc_wd = reg_wdata[7:0];
@@ -20139,7 +20240,8 @@ module spi_device_reg_top (
       end
 
       addr_hit[4]: begin
-        reg_rdata_next[5:4] = control_qs;
+        reg_rdata_next[0] = control_flash_status_fifo_clr_qs;
+        reg_rdata_next[5:4] = control_mode_qs;
       end
 
       addr_hit[5]: begin
@@ -20173,7 +20275,8 @@ module spi_device_reg_top (
 
       addr_hit[10]: begin
         reg_rdata_next[0] = flash_status_busy_qs;
-        reg_rdata_next[23:1] = flash_status_status_qs;
+        reg_rdata_next[1] = flash_status_wel_qs;
+        reg_rdata_next[23:2] = flash_status_status_qs;
       end
 
       addr_hit[11]: begin
@@ -20207,7 +20310,10 @@ module spi_device_reg_top (
       end
 
       addr_hit[17]: begin
-        reg_rdata_next[7:0] = upload_cmdfifo_qs;
+        reg_rdata_next[7:0] = upload_cmdfifo_data_qs;
+        reg_rdata_next[13] = upload_cmdfifo_busy_qs;
+        reg_rdata_next[14] = upload_cmdfifo_wel_qs;
+        reg_rdata_next[15] = upload_cmdfifo_addr4b_mode_qs;
       end
 
       addr_hit[18]: begin
diff --git a/hw/ip/spi_device/rtl/spid_status.sv b/hw/ip/spi_device/rtl/spid_status.sv
index 9ed71220d49b6..6a2e61838759e 100644
--- a/hw/ip/spi_device/rtl/spid_status.sv
+++ b/hw/ip/spi_device/rtl/spid_status.sv
@@ -33,9 +33,15 @@ module spid_status
 
   input sys_csb_deasserted_pulse_i, // to latch committed status
 
+  // When 1, clear any pending status register updates.
+  // Should only be asserted when any upstream SPI host is held in reset or is
+  // otherwise known to not issue transactions.
+  input sys_update_clr_i,
+
   // status register from CSR: sys_clk domain
   // bit [          0]: RW0C by SW / W1S by HW
-  // bit [StatusW-1:1]: RW
+  // bit [          1]: RW0C by SW / W1S by HW
+  // bit [StatusW-1:2]: RW
   input                      sys_status_we_i,
   input  logic [StatusW-1:0] sys_status_i,
   output logic [StatusW-1:0] sys_status_o, // sys_clk domain
@@ -58,8 +64,19 @@ module spid_status
   input inclk_we_set_i,
   input inclk_we_clr_i,
 
-  // indicator of busy for other HW. Mainly to block passthrough
-  output logic csb_busy_broadcast_o // SCK domain
+  // Commit signal for staged status bits. This should occur at every 8th
+  // latched bit, when the last bit of each byte is sampled. The periodic
+  // commit allows status updates to occur mid-command, for continuous Read
+  // Status commands.
+  input inclk_status_commit_i,
+
+  // Next status bits for reporting alongside commands. These bits are only
+  // valid during the command sync pulse from the cmdparse module.
+  output logic cmd_sync_status_busy_o,
+  output logic cmd_sync_status_wel_o,
+
+  // indicator of busy for blocking passthrough
+  output logic csb_busy_broadcast_o // CSB domain
 );
 
   ///////////////
@@ -88,9 +105,10 @@ module spid_status
   ////////////
   // Signal //
   ////////////
-  logic [StatusW-1:0] sck_status_committed;
+  logic [StatusW-1:0] sck_status_committed, csb_status_committed;
   logic [StatusW-1:0] sck_status_staged;
   logic [StatusW-1:0] sck_sw_status;
+  logic [StatusW-1:0] sck_status_to_commit;
 
   logic      p2s_valid_inclk;
   spi_byte_t p2s_byte_inclk;
@@ -139,10 +157,10 @@ module spid_status
   always_ff @(posedge clk_i or negedge sys_rst_ni) begin
     if (!sys_rst_ni) begin
       sck_status_staged[BitBusy] <= 1'b 0;
-    end else if (sck_sw_we && (sck_sw_status[BitBusy] == 1'b 0)) begin
-      sck_status_staged[BitBusy] <= 1'b 0;
     end else if (inclk_busy_set_i) begin
       sck_status_staged[BitBusy] <= 1'b 1;
+    end else if (sck_sw_we && (sck_sw_status[BitBusy] == 1'b 0)) begin
+      sck_status_staged[BitBusy] <= 1'b 0;
     end
   end
 
@@ -154,7 +172,7 @@ module spid_status
       sck_status_staged[BitWe] <= 1'b 1;
     end else if (inclk_we_clr_i) begin
       sck_status_staged[BitWe] <= 1'b 0;
-    end else if (sck_sw_we) begin
+    end else if (sck_sw_we && (sck_sw_status[BitWe] == 1'b0)) begin
       sck_status_staged[BitWe] <= sck_sw_status[BitWe];
     end
   end
@@ -168,50 +186,113 @@ module spid_status
     end
   end
 
-  // Staged to Comitted at CSb de-assertion
+  // HW-originated WEL and WIP updates bypass the flop so they are committed
+  // immediately. The changes still must be placed in the flops above, so the
+  // staged values are correct for the next update.
+  // TODO: HW changes should not be allowed while BUSY
+  always_comb begin
+    sck_status_to_commit = sck_status_staged;
+    if (inclk_we_set_i) begin
+      sck_status_to_commit[BitWe] = 1'b1;
+    end else if (inclk_we_clr_i) begin
+      sck_status_to_commit[BitWe] = 1'b0;
+    end
+    if (inclk_busy_set_i) begin
+      sck_status_to_commit[BitBusy] = 1'b1;
+    end
+  end
+
+  prim_flop_en #(
+    .Width     ($bits(sck_status_committed)),
+    .ResetValue('0)
+  ) u_stage_to_commit (
+    .clk_i     (clk_i),
+    .rst_ni    (sys_rst_ni),
+    .en_i      (inclk_status_commit_i),
+    .d_i       (sck_status_to_commit),
+    .q_o       (sck_status_committed)
+  );
+
+  assign cmd_sync_status_busy_o = sck_status_to_commit[BitBusy];
+  assign cmd_sync_status_wel_o = sck_status_to_commit[BitWe];
+
+  // Staged to Committed at CSb de-assertion
+  // SW and the passthrough gate only receive the final values of
+  // a transaction.
   prim_flop #(
-    .Width      ($bits(sck_status_staged)),
+    .Width      ($bits(sck_status_committed)),
     .ResetValue ('0)
-  ) u_stage_to_commit (
+  ) u_sck2csb_status (
     .clk_i  (clk_csb_i),
     .rst_ni (sys_rst_ni),
-    .d_i    (sck_status_staged),
-    .q_o    (sck_status_committed)
+    .d_i    (sck_status_committed),
+    .q_o    (csb_status_committed)
   );
-  // busy_broadcast
-  assign csb_busy_broadcast_o = sck_status_committed[BitBusy];
+
+  assign csb_busy_broadcast_o = csb_status_committed[BitBusy];
 
   // Status in SCK
   assign sck_sw_ack = 1'b 1; // always accept when clock is valid.
 
+  // For normal SPI flash operation, there should only ever be one write from
+  // the SYS domain to update the status register in response to any command.
+  // Status register bits should never update outside of direct command
+  // responses. Thus, there should never be enough writes to fill the FIFO,
+  // since any subsequent command would clear the prior write.
+  // Note that this means that spi_device does not support using the status
+  // register for anything but the following:
+  //   - initial "power-on / reset" values shown to the upstream host
+  //   - values the host explicitly programmed via WRITE STATUS REGISTER types
+  //   - hardware-updated BUSY and WEL bits
+  // Some SPI flash devices support reporting the address mode in one of the
+  // status bits. This IP does not. Support here would require another
+  // hardware-updated bit, to respond to EN4B and EX4B.
+  //
+  // To effect reliable support for initial values, allow resetting the FIFO
+  // to clear any state that may have built up from a prior session.
+  logic status_fifo_clr_n, status_fifo_rst_n;
+  always_ff @(posedge sys_clk_i or negedge sys_rst_ni) begin
+    if (!sys_rst_ni) begin
+      status_fifo_clr_n <= 1'b0;
+    end else begin
+      status_fifo_clr_n <= !sys_update_clr_i;
+    end
+  end
+  assign status_fifo_rst_n = sys_rst_ni & status_fifo_clr_n;
+
   prim_fifo_async #(
     .Width             (StatusW),
     .Depth             (2),
     .OutputZeroIfEmpty (1'b 1)
   ) u_sw_status_update_sync (
-    .clk_wr_i  (sys_clk_i      ),
-    .rst_wr_ni (sys_rst_ni     ),
-    .wvalid_i  (sys_status_we_i),
-    .wready_o  (               ), // ignore
-    .wdata_i   (sys_status_i   ),
-    .wdepth_o  (               ),
-
-    .clk_rd_i  (clk_i        ),
-    .rst_rd_ni (sys_rst_ni   ),
-    .rvalid_o  (sck_sw_we    ),
-    .rready_i  (sck_sw_ack   ),
-    .rdata_o   (sck_sw_status),
-    .rdepth_o  (             )
+    .clk_wr_i  (sys_clk_i        ),
+    .rst_wr_ni (status_fifo_rst_n),
+    .wvalid_i  (sys_status_we_i  ),
+    .wready_o  (                 ), // ignore
+    .wdata_i   (sys_status_i     ),
+    .wdepth_o  (                 ),
+
+    .clk_rd_i  (clk_i            ),
+    .rst_rd_ni (status_fifo_rst_n),
+    .rvalid_o  (sck_sw_we        ),
+    .rready_i  (sck_sw_ack       ),
+    .rdata_o   (sck_sw_status    ),
+    .rdepth_o  (                 )
   );
 
   // Committed to SYS clk
-  // Update with csb release event (pulse), which always will be delayed two
-  // SYS cycles. Then it is safe to use comitted register.
+  // Timing requirements:
+  //   - 3x sys_clk cycles < 8x spi_clk cycles + 1 CSB "cycle"
+  // Breakdown:
+  //   - 2 sys_clk cycles to produce sys_csb_deasserted_pulse_i
+  //   - 1 sys_clk cycle to latch csb_status_committed
+  //   - Must execute before back-to-back WREN -> WRDI
+  //   - Other bits have much longer stability
   always_ff @(posedge sys_clk_i or negedge sys_rst_ni) begin
     if (!sys_rst_ni) begin
       sys_status_o <= '0;
     end else if (sys_csb_deasserted_pulse_i) begin
-      sys_status_o <= sck_status_committed;
+      sys_status_o <= csb_status_committed;
     end
   end
 
@@ -232,7 +313,7 @@ module spid_status
 
   // cmd_idx to data selector
   logic [1:0] byte_sel_d, byte_sel_q;
-  logic byte_sel_update, byte_sel_inc;
+  logic byte_sel_update;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
@@ -254,13 +335,6 @@ module spid_status
           byte_sel_d = i;
         end
       end
-    end else if (byte_sel_inc) begin
-      unique case (byte_sel_q)
-        2'b 00:  byte_sel_d = 2'b 01;
-        2'b 01:  byte_sel_d = 2'b 10;
-        2'b 10:  byte_sel_d = 2'b 00;
-        default: byte_sel_d = 2'b 00;
-      endcase
     end
   end : byte_sel_input
 
@@ -279,7 +353,6 @@ module spid_status
     st_d = st_q;
 
     byte_sel_update = 1'b 0;
-    byte_sel_inc    = 1'b 0;
 
     p2s_valid_inclk = 1'b 0;
 
@@ -296,13 +369,6 @@ module spid_status
       StActive: begin
         p2s_valid_inclk = 1'b 1;
         // deadend state
-        // Everytime a byte sent out, shift to next.
-
-        // Check if the byte_sel_inc to be delayed a cycle
-        // p2s_sent is asserted at 7th beat not 8th beat.
-        // But the spi_p2s module stores prev data into its 8bit register.
-        // So increasing the selection signal does not affect current SPI byte.
-        if (outclk_p2s_sent_i) byte_sel_inc = 1'b 1;
       end
 
       default: begin
diff --git a/hw/ip/spi_device/rtl/spid_upload.sv b/hw/ip/spi_device/rtl/spid_upload.sv
index f39778f625027..30cba1dfbcc07 100644
--- a/hw/ip/spi_device/rtl/spid_upload.sv
+++ b/hw/ip/spi_device/rtl/spid_upload.sv
@@ -74,9 +74,9 @@ module spid_upload
   input             sys_addrfifo_gnt_i, // from arbiter
 
   // FIFO access in sys_clk (CMDFIFO/ ADDRFIFO)
-  output logic       sys_cmdfifo_rvalid_o,
-  input              sys_cmdfifo_rready_i,
-  output logic [7:0] sys_cmdfifo_rdata_o,
+  output logic        sys_cmdfifo_rvalid_o,
+  input               sys_cmdfifo_rready_i,
+  output logic [15:0] sys_cmdfifo_rdata_o,
 
   output logic        sys_addrfifo_rvalid_o,
   input               sys_addrfifo_rready_i,
@@ -97,6 +97,8 @@ module spid_upload
 
   // Early (next value to be committed at 8th posedge) view of addr mode
   input logic cmd_sync_cfg_addr_4b_en_i,
+  input logic cmd_sync_status_wel_i,
+  input logic cmd_sync_status_busy_i,
 
   input cmd_info_t              cmd_only_info_i,
   input logic [CmdInfoIdxW-1:0] cmd_only_info_idx_i,
@@ -122,7 +124,7 @@ module spid_upload
   output logic [PayloadIdxW-1:0] sys_payload_start_idx_o
 );
 
-  localparam int unsigned CmdFifoWidth  =  8;
+  localparam int unsigned CmdFifoWidth  =  16;
   localparam int unsigned AddrFifoWidth = 32;
 
   assign io_mode_o = SingleIO; // Only single input mode is supported in upload
@@ -184,7 +186,7 @@ module spid_upload
 
   logic               cmdfifo_wvalid;
   logic               cmdfifo_wready; // Assume always ready
-  logic [7:0]         cmdfifo_wdata ;
+  logic [15:0]        cmdfifo_wdata ;
   logic [CmdPtrW-1:0] cmdfifo_depth; // Write side depth to check if FIFO empty
 
   // cmdfifo_depth is used in assertion not in the logic.
@@ -240,7 +242,11 @@ module spid_upload
 
   assign cmdinfo_addr_4b_en = cmdinfo_addr_mode == Addr4B;
 
-  assign cmdfifo_wdata  = s2p_byte_i; // written to FIFO at first
+  assign cmdfifo_wdata  = { cmdinfo_addr_4b_en,
+                            cmd_sync_status_wel_i,
+                            cmd_sync_status_busy_i,
+                            5'h00,
+                            s2p_byte_i};
   assign addrfifo_wdata = address_d;
   assign payload_wdata  = s2p_byte_i;
 
diff --git a/sw/device/lib/dif/dif_spi_device.c b/sw/device/lib/dif/dif_spi_device.c
index 4d629f6b28c52..144c8cc528ed5 100644
--- a/sw/device/lib/dif/dif_spi_device.c
+++ b/sw/device/lib/dif/dif_spi_device.c
@@ -12,7 +12,6 @@
 
 #define DIF_SPI_DEVICE_TPM_FIFO_DEPTH 16
 
-enum { kDifSpiDeviceFlashStatusWelBit = 1 };
 enum {
   kDifSpiDeviceEFlashLen =
       SPI_DEVICE_PARAM_SRAM_READ_BUFFER_DEPTH * sizeof(uint32_t),
@@ -767,7 +766,7 @@ dif_result_t dif_spi_device_clear_flash_busy_bit(dif_spi_device_handle_t *spi) {
   uint32_t reg_val = mmio_region_read32(spi->dev.base_addr,
                                         SPI_DEVICE_FLASH_STATUS_REG_OFFSET);
   reg_val =
-      bitfield_bit32_write(reg_val, kDifSpiDeviceFlashStatusWelBit, false);
+      bitfield_bit32_write(reg_val, SPI_DEVICE_FLASH_STATUS_WEL_BIT, false);
   reg_val =
       bitfield_bit32_write(reg_val, SPI_DEVICE_FLASH_STATUS_BUSY_BIT, false);
   mmio_region_write32(spi->dev.base_addr, SPI_DEVICE_FLASH_STATUS_REG_OFFSET,
diff --git a/sw/device/silicon_creator/lib/drivers/spi_device.c b/sw/device/silicon_creator/lib/drivers/spi_device.c
index e686babe125f3..15db97959f390 100644
--- a/sw/device/silicon_creator/lib/drivers/spi_device.c
+++ b/sw/device/silicon_creator/lib/drivers/spi_device.c
@@ -631,7 +631,9 @@ rom_error_t spi_device_cmd_get(spi_device_cmd_t *cmd) {
     return kErrorSpiDevicePayloadOverflow;
   }
 
-  cmd->opcode = abs_mmio_read32(kBase + SPI_DEVICE_UPLOAD_CMDFIFO_REG_OFFSET);
+  reg = abs_mmio_read32(kBase + SPI_DEVICE_UPLOAD_CMDFIFO_REG_OFFSET);
+  cmd->opcode =
+      bitfield_field32_read(reg, SPI_DEVICE_UPLOAD_CMDFIFO_DATA_FIELD);
   cmd->address = kSpiDeviceNoAddress;
   reg = abs_mmio_read32(kBase + SPI_DEVICE_UPLOAD_STATUS_REG_OFFSET);
   if (bitfield_bit32_read(reg,

PATCH_EOF
