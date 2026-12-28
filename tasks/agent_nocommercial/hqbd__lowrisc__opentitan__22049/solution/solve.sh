#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/dv/sv/i2c_agent/i2c_agent.core b/hw/dv/sv/i2c_agent/i2c_agent.core
index d9c04da016447..d26cbd08f484c 100644
--- a/hw/dv/sv/i2c_agent/i2c_agent.core
+++ b/hw/dv/sv/i2c_agent/i2c_agent.core
@@ -23,6 +23,7 @@ filesets:
       - seq_lib/i2c_base_seq.sv: {is_include_file: true}
       - seq_lib/i2c_device_response_seq.sv: {is_include_file: true}
       - seq_lib/i2c_target_base_seq.sv: {is_include_file: true}
+      - seq_lib/i2c_target_may_nack_seq.sv: {is_include_file: true}
     file_type: systemVerilogSource
 
 targets:
diff --git a/hw/dv/sv/i2c_agent/i2c_agent_pkg.sv b/hw/dv/sv/i2c_agent/i2c_agent_pkg.sv
index 12d3c8fa47b1b..b1f8d9fbc758c 100644
--- a/hw/dv/sv/i2c_agent/i2c_agent_pkg.sv
+++ b/hw/dv/sv/i2c_agent/i2c_agent_pkg.sv
@@ -17,7 +17,7 @@ package i2c_agent_pkg;
 
   // Bus/Transaction types for the agent driver
   typedef enum logic [3:0] {
-    None, DevAck, RdData, WrData,
+    None, DevAck, DevNack, RdData, WrData,
     HostStart, HostRStart, HostData, HostAck,
     HostNAck, HostStop, HostDataNoWaitForACK,
     HostWait
diff --git a/hw/dv/sv/i2c_agent/i2c_driver.sv b/hw/dv/sv/i2c_agent/i2c_driver.sv
index 51072f747058c..f8a570552b411 100644
--- a/hw/dv/sv/i2c_agent/i2c_driver.sv
+++ b/hw/dv/sv/i2c_agent/i2c_driver.sv
@@ -169,6 +169,9 @@ class i2c_driver extends dv_base_driver #(i2c_item, i2c_agent_cfg);
           cfg.vif.device_send_ack(cfg.timing_cfg, !cfg.stretch_after_ack);
         join
       end
+      DevNack: begin
+        cfg.vif.device_send_nack(cfg.timing_cfg);
+      end
       RdData: begin
         `uvm_info(`gfn, $sformatf("Send readback data %0x", req.rdata), UVM_MEDIUM)
         cfg.timing_cfg.tStretchHostClock = gen_num_stretch_host_clks(cfg.timing_cfg);
diff --git a/hw/dv/sv/i2c_agent/i2c_if.sv b/hw/dv/sv/i2c_agent/i2c_if.sv
index f81c0a1b76cf8..082c92e60e52d 100644
--- a/hw/dv/sv/i2c_agent/i2c_if.sv
+++ b/hw/dv/sv/i2c_agent/i2c_if.sv
@@ -182,8 +182,10 @@ interface i2c_if(
     join
   endtask: wait_for_host_ack_or_nack
 
+  // TODO(#21887) Re-strengthen checks
+
   task automatic wait_for_device_ack(ref timing_cfg_t tc, input bit ack_bit = 1'b1);
-    @(negedge sda_o && scl_o);
+    // @(negedge sda_o && scl_o);
     wait_for_dly(tc.tSetupBit);
     forever begin
       @(posedge scl_i);
@@ -248,6 +250,10 @@ interface i2c_if(
     device_send_bit(tc, 1'b0, can_stretch); // special case for ack bit
   endtask: device_send_ack
 
+  task automatic device_send_nack(ref timing_cfg_t tc);
+    device_send_bit(tc, 1'b1, 1'b0); // special case for nack bit
+  endtask: device_send_nack
+
   // when the I2C module is in transmit mode, `scl_interference` interrupt
   // will be asserted if the IP identifies that some other device (host or target) on the bus
   // pulls SCL low after it was allowed to go high (interfering with the transmission).
diff --git a/hw/dv/sv/i2c_agent/seq_lib/i2c_seq_list.sv b/hw/dv/sv/i2c_agent/seq_lib/i2c_seq_list.sv
index 1e943c98ba1b9..b0f75199266b7 100644
--- a/hw/dv/sv/i2c_agent/seq_lib/i2c_seq_list.sv
+++ b/hw/dv/sv/i2c_agent/seq_lib/i2c_seq_list.sv
@@ -5,3 +5,4 @@
 `include "i2c_base_seq.sv"
 `include "i2c_device_response_seq.sv"
 `include "i2c_target_base_seq.sv"
+`include "i2c_target_may_nack_seq.sv"
diff --git a/hw/dv/sv/i2c_agent/seq_lib/i2c_target_may_nack_seq.sv b/hw/dv/sv/i2c_agent/seq_lib/i2c_target_may_nack_seq.sv
new file mode 100644
index 0000000000000..2723bb60b3355
--- /dev/null
+++ b/hw/dv/sv/i2c_agent/seq_lib/i2c_target_may_nack_seq.sv
@@ -0,0 +1,43 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+// I2C Agent sequence which behaves as an I2C TARGET.
+//
+// - Receives seq_items from req_analysis_fifo which are sent onto the driver.
+// - If the item is requesting to drive an ACK, 50/50 to change this to a NACK instead.
+//
+class i2c_target_may_nack_seq extends i2c_base_seq;
+  `uvm_object_utils(i2c_target_may_nack_seq)
+  `uvm_object_new
+
+  virtual task body();
+    case (cfg.if_mode)
+      Device: send_device_mode_txn();
+      Host:    `uvm_fatal(`gfn, "This sequence is for the agent in TARGET-Mode only!")
+      default: `uvm_fatal(`gfn, "Invalid cfg.if_mode!")
+    endcase
+  endtask : body
+
+  virtual task send_device_mode_txn();
+    bit [7:0] rdata;
+    forever begin
+      p_sequencer.req_analysis_fifo.get(req);
+      // If it's a read type response, create randomized return data
+      if (req.drv_type == RdData) begin
+        `DV_CHECK_STD_RANDOMIZE_FATAL(rdata)
+        req.rdata = rdata;
+      end
+      // Convert some of the 'DevAck' items from the monitor into NACKs
+      if (req.drv_type == DevAck) begin
+        if ($urandom_range(0, 1)) begin
+          `uvm_info(`gfn, "Converting an ACK to a NACK!", UVM_LOW)
+          req.drv_type = DevNack;
+        end
+      end
+      start_item(req);
+      finish_item(req);
+    end
+  endtask
+
+endclass : i2c_target_may_nack_seq
diff --git a/hw/ip/i2c/data/i2c.hjson b/hw/ip/i2c/data/i2c.hjson
index 57eaca78e366c..15383e7053b78 100644
--- a/hw/ip/i2c/data/i2c.hjson
+++ b/hw/ip/i2c/data/i2c.hjson
@@ -204,7 +204,8 @@
     { name: "CTRL"
       desc: "I2C Control Register"
       swaccess: "rw"
-      hwaccess: "hro"
+      hwaccess: "hrw"
+      hwqe:     "true",
       fields: [
         { bits: "0"
           resval: "0"
@@ -284,6 +285,13 @@
           desc: "Target mode receive FIFO is empty"
           resval: "1"
         }
+        { bits: "10"
+          name: "HOST_DISABLED_NACK_TIMEOUT"
+          desc: '''
+                A Host-Mode active transaction has been ended by the !!HOST_NACK_HANDLER_TIMEOUT mechanism.
+                This bit is cleared when !!CTRL.ENABLEHOST is set by software to start a new transaction.
+                '''
+        }
       ]
       tags: [// Updated by the hw. Exclude from write-checks.
              "excl:CsrNonInitTests:CsrExclWriteCheck"]
@@ -683,7 +691,14 @@
       ]
     }
     { name: "HOST_TIMEOUT_CTRL"
-      desc: "I2C host clock generation timeout value (in units of input clock frequency)"
+      desc: '''
+            I2C host clock generation timeout value (in units of input clock frequency).
+
+            In an active transaction in Target-Mode, if the Controller ceases to send SCL pulses
+            for this number of cycles then the "host_timeout" interrupt will be asserted.
+
+            Set this CSR to 0 to disable this behaviour.
+            '''
       swaccess: "rw"
       hwaccess: "hro"
       fields: [
@@ -721,5 +736,37 @@
         { bits: "7:0" }
       ]
     }
+    { name: "HOST_NACK_HANDLER_TIMEOUT"
+      desc: '''
+            Timeout in Host-Mode for an unhandled NACK before hardware automatically ends the transaction.
+            (in units of input clock frequency)
+
+            In Host-Mode during an active Controller-Transmitter transfer, if the Target NACKs a byte
+            the 'nak' interrupt is asserted and the Byte-Formatted Programming Mode FSM halts awaiting
+            software intervention. Software must acknowledge the interrupt (CIP 'Event-Type') to allow
+            the state machine to continue, typically after clearing out the FMTFIFO to start a new transfer.
+            While halted, the active transaction is not ended (no STOP (P) condition is created), and the
+            block releases both SCL and SDA.
+
+            This timeout can be used to automatically disable the block if software does not handle the
+            'nak' interrupt in a timely manner. If the timeout expires, (!!CTRL.HOSTMODE) will be disabled
+            which creates a STOP (P) condition on the bus ending the active transaction. Additionally, the
+            !!STATUS.HOST_DISABLED_NACK_TIMEOUT bit is set to alert software.
+
+            The enable bit must be set for this feature to operate.
+            '''
+      swaccess: "rw"
+      hwaccess: "hro"
+      fields: [
+        { bits: "30:0"
+          name: "VAL"
+          desc: "Unhandled NAK timeout value (in units of input clock frequency)"
+        }
+        { bits: "31"
+          name: "EN"
+          desc: "Timeout enable"
+        }
+      ]
+    }
   ]
 }
diff --git a/hw/ip/i2c/doc/registers.md b/hw/ip/i2c/doc/registers.md
index b3e4c7800b10d..b9f0dd004f4f1 100644
--- a/hw/ip/i2c/doc/registers.md
+++ b/hw/ip/i2c/doc/registers.md
@@ -3,35 +3,36 @@
 <!-- BEGIN CMDGEN util/regtool.py -d ./hw/ip/i2c/data/i2c.hjson -->
 ## Summary
 
-| Name                                              | Offset   |   Length | Description                                                                                        |
-|:--------------------------------------------------|:---------|---------:|:---------------------------------------------------------------------------------------------------|
-| i2c.[`INTR_STATE`](#intr_state)                   | 0x0      |        4 | Interrupt State Register                                                                           |
-| i2c.[`INTR_ENABLE`](#intr_enable)                 | 0x4      |        4 | Interrupt Enable Register                                                                          |
-| i2c.[`INTR_TEST`](#intr_test)                     | 0x8      |        4 | Interrupt Test Register                                                                            |
-| i2c.[`ALERT_TEST`](#alert_test)                   | 0xc      |        4 | Alert Test Register                                                                                |
-| i2c.[`CTRL`](#ctrl)                               | 0x10     |        4 | I2C Control Register                                                                               |
-| i2c.[`STATUS`](#status)                           | 0x14     |        4 | I2C Live Status Register for Host and Target modes                                                 |
-| i2c.[`RDATA`](#rdata)                             | 0x18     |        4 | I2C Read Data                                                                                      |
-| i2c.[`FDATA`](#fdata)                             | 0x1c     |        4 | I2C Host Format Data                                                                               |
-| i2c.[`FIFO_CTRL`](#fifo_ctrl)                     | 0x20     |        4 | I2C FIFO control register                                                                          |
-| i2c.[`HOST_FIFO_CONFIG`](#host_fifo_config)       | 0x24     |        4 | Host mode FIFO configuration                                                                       |
-| i2c.[`TARGET_FIFO_CONFIG`](#target_fifo_config)   | 0x28     |        4 | Target mode FIFO configuration                                                                     |
-| i2c.[`HOST_FIFO_STATUS`](#host_fifo_status)       | 0x2c     |        4 | Host mode FIFO status register                                                                     |
-| i2c.[`TARGET_FIFO_STATUS`](#target_fifo_status)   | 0x30     |        4 | Target mode FIFO status register                                                                   |
-| i2c.[`OVRD`](#ovrd)                               | 0x34     |        4 | I2C Override Control Register                                                                      |
-| i2c.[`VAL`](#val)                                 | 0x38     |        4 | Oversampled RX values                                                                              |
-| i2c.[`TIMING0`](#timing0)                         | 0x3c     |        4 | Detailed I2C Timings (directly corresponding to table 10 in the I2C Specification).                |
-| i2c.[`TIMING1`](#timing1)                         | 0x40     |        4 | Detailed I2C Timings (directly corresponding to table 10 in the I2C Specification).                |
-| i2c.[`TIMING2`](#timing2)                         | 0x44     |        4 | Detailed I2C Timings (directly corresponding to table 10 in the I2C Specification).                |
-| i2c.[`TIMING3`](#timing3)                         | 0x48     |        4 | Detailed I2C Timings (directly corresponding to table 10, in the I2C Specification).               |
-| i2c.[`TIMING4`](#timing4)                         | 0x4c     |        4 | Detailed I2C Timings (directly corresponding to table 10, in the I2C Specification).               |
-| i2c.[`TIMEOUT_CTRL`](#timeout_ctrl)               | 0x50     |        4 | I2C clock stretching timeout control.                                                              |
-| i2c.[`TARGET_ID`](#target_id)                     | 0x54     |        4 | I2C target address and mask pairs                                                                  |
-| i2c.[`ACQDATA`](#acqdata)                         | 0x58     |        4 | I2C target acquired data                                                                           |
-| i2c.[`TXDATA`](#txdata)                           | 0x5c     |        4 | I2C target transmit data                                                                           |
-| i2c.[`HOST_TIMEOUT_CTRL`](#host_timeout_ctrl)     | 0x60     |        4 | I2C host clock generation timeout value (in units of input clock frequency)                        |
-| i2c.[`TARGET_TIMEOUT_CTRL`](#target_timeout_ctrl) | 0x64     |        4 | I2C target internal stretching timeout control.                                                    |
-| i2c.[`TARGET_NACK_COUNT`](#target_nack_count)     | 0x68     |        4 | Number of times the I2C target has NACK'ed a new transaction since the last read of this register. |
+| Name                                                          | Offset   |   Length | Description                                                                                        |
+|:--------------------------------------------------------------|:---------|---------:|:---------------------------------------------------------------------------------------------------|
+| i2c.[`INTR_STATE`](#intr_state)                               | 0x0      |        4 | Interrupt State Register                                                                           |
+| i2c.[`INTR_ENABLE`](#intr_enable)                             | 0x4      |        4 | Interrupt Enable Register                                                                          |
+| i2c.[`INTR_TEST`](#intr_test)                                 | 0x8      |        4 | Interrupt Test Register                                                                            |
+| i2c.[`ALERT_TEST`](#alert_test)                               | 0xc      |        4 | Alert Test Register                                                                                |
+| i2c.[`CTRL`](#ctrl)                                           | 0x10     |        4 | I2C Control Register                                                                               |
+| i2c.[`STATUS`](#status)                                       | 0x14     |        4 | I2C Live Status Register for Host and Target modes                                                 |
+| i2c.[`RDATA`](#rdata)                                         | 0x18     |        4 | I2C Read Data                                                                                      |
+| i2c.[`FDATA`](#fdata)                                         | 0x1c     |        4 | I2C Host Format Data                                                                               |
+| i2c.[`FIFO_CTRL`](#fifo_ctrl)                                 | 0x20     |        4 | I2C FIFO control register                                                                          |
+| i2c.[`HOST_FIFO_CONFIG`](#host_fifo_config)                   | 0x24     |        4 | Host mode FIFO configuration                                                                       |
+| i2c.[`TARGET_FIFO_CONFIG`](#target_fifo_config)               | 0x28     |        4 | Target mode FIFO configuration                                                                     |
+| i2c.[`HOST_FIFO_STATUS`](#host_fifo_status)                   | 0x2c     |        4 | Host mode FIFO status register                                                                     |
+| i2c.[`TARGET_FIFO_STATUS`](#target_fifo_status)               | 0x30     |        4 | Target mode FIFO status register                                                                   |
+| i2c.[`OVRD`](#ovrd)                                           | 0x34     |        4 | I2C Override Control Register                                                                      |
+| i2c.[`VAL`](#val)                                             | 0x38     |        4 | Oversampled RX values                                                                              |
+| i2c.[`TIMING0`](#timing0)                                     | 0x3c     |        4 | Detailed I2C Timings (directly corresponding to table 10 in the I2C Specification).                |
+| i2c.[`TIMING1`](#timing1)                                     | 0x40     |        4 | Detailed I2C Timings (directly corresponding to table 10 in the I2C Specification).                |
+| i2c.[`TIMING2`](#timing2)                                     | 0x44     |        4 | Detailed I2C Timings (directly corresponding to table 10 in the I2C Specification).                |
+| i2c.[`TIMING3`](#timing3)                                     | 0x48     |        4 | Detailed I2C Timings (directly corresponding to table 10, in the I2C Specification).               |
+| i2c.[`TIMING4`](#timing4)                                     | 0x4c     |        4 | Detailed I2C Timings (directly corresponding to table 10, in the I2C Specification).               |
+| i2c.[`TIMEOUT_CTRL`](#timeout_ctrl)                           | 0x50     |        4 | I2C clock stretching timeout control.                                                              |
+| i2c.[`TARGET_ID`](#target_id)                                 | 0x54     |        4 | I2C target address and mask pairs                                                                  |
+| i2c.[`ACQDATA`](#acqdata)                                     | 0x58     |        4 | I2C target acquired data                                                                           |
+| i2c.[`TXDATA`](#txdata)                                       | 0x5c     |        4 | I2C target transmit data                                                                           |
+| i2c.[`HOST_TIMEOUT_CTRL`](#host_timeout_ctrl)                 | 0x60     |        4 | I2C host clock generation timeout value (in units of input clock frequency).                       |
+| i2c.[`TARGET_TIMEOUT_CTRL`](#target_timeout_ctrl)             | 0x64     |        4 | I2C target internal stretching timeout control.                                                    |
+| i2c.[`TARGET_NACK_COUNT`](#target_nack_count)                 | 0x68     |        4 | Number of times the I2C target has NACK'ed a new transaction since the last read of this register. |
+| i2c.[`HOST_NACK_HANDLER_TIMEOUT`](#host_nack_handler_timeout) | 0x6c     |        4 | Timeout in Host-Mode for an unhandled NACK before hardware automatically ends the transaction.     |
 
 ## INTR_STATE
 Interrupt State Register
@@ -166,27 +167,28 @@ I2C Control Register
 I2C Live Status Register for Host and Target modes
 - Offset: `0x14`
 - Reset default: `0x33c`
-- Reset mask: `0x3ff`
+- Reset mask: `0x7ff`
 
 ### Fields
 
 ```wavejson
-{"reg": [{"name": "FMTFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "RXFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "FMTEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "HOSTIDLE", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "TARGETIDLE", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "RXEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "TXFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "ACQFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "TXEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "ACQEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"bits": 22}], "config": {"lanes": 1, "fontsize": 10, "vspace": 120}}
+{"reg": [{"name": "FMTFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "RXFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "FMTEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "HOSTIDLE", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "TARGETIDLE", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "RXEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "TXFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "ACQFULL", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "TXEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "ACQEMPTY", "bits": 1, "attr": ["ro"], "rotate": -90}, {"name": "HOST_DISABLED_NACK_TIMEOUT", "bits": 1, "attr": ["ro"], "rotate": -90}, {"bits": 21}], "config": {"lanes": 1, "fontsize": 10, "vspace": 280}}
 ```
 
-|  Bits  |  Type  |  Reset  | Name       | Description                                                        |
-|:------:|:------:|:-------:|:-----------|:-------------------------------------------------------------------|
-| 31:10  |        |         |            | Reserved                                                           |
-|   9    |   ro   |   0x1   | ACQEMPTY   | Target mode receive FIFO is empty                                  |
-|   8    |   ro   |   0x1   | TXEMPTY    | Target mode TX FIFO is empty                                       |
-|   7    |   ro   |    x    | ACQFULL    | Target mode receive FIFO is full                                   |
-|   6    |   ro   |    x    | TXFULL     | Target mode TX FIFO is full                                        |
-|   5    |   ro   |   0x1   | RXEMPTY    | Host mode RX FIFO is empty                                         |
-|   4    |   ro   |   0x1   | TARGETIDLE | Target functionality is idle. No Target transaction is in progress |
-|   3    |   ro   |   0x1   | HOSTIDLE   | Host functionality is idle. No Host transaction is in progress     |
-|   2    |   ro   |   0x1   | FMTEMPTY   | Host mode FMT FIFO is empty                                        |
-|   1    |   ro   |    x    | RXFULL     | Host mode RX FIFO is full                                          |
-|   0    |   ro   |    x    | FMTFULL    | Host mode FMT FIFO is full                                         |
+|  Bits  |  Type  |  Reset  | Name                       | Description                                                                                                                                                                                                                  |
+|:------:|:------:|:-------:|:---------------------------|:-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
+| 31:11  |        |         |                            | Reserved                                                                                                                                                                                                                     |
+|   10   |   ro   |    x    | HOST_DISABLED_NACK_TIMEOUT | A Host-Mode active transaction has been ended by the [`HOST_NACK_HANDLER_TIMEOUT`](#host_nack_handler_timeout) mechanism. This bit is cleared when [`CTRL.ENABLEHOST`](#ctrl) is set by software to start a new transaction. |
+|   9    |   ro   |   0x1   | ACQEMPTY                   | Target mode receive FIFO is empty                                                                                                                                                                                            |
+|   8    |   ro   |   0x1   | TXEMPTY                    | Target mode TX FIFO is empty                                                                                                                                                                                                 |
+|   7    |   ro   |    x    | ACQFULL                    | Target mode receive FIFO is full                                                                                                                                                                                             |
+|   6    |   ro   |    x    | TXFULL                     | Target mode TX FIFO is full                                                                                                                                                                                                  |
+|   5    |   ro   |   0x1   | RXEMPTY                    | Host mode RX FIFO is empty                                                                                                                                                                                                   |
+|   4    |   ro   |   0x1   | TARGETIDLE                 | Target functionality is idle. No Target transaction is in progress                                                                                                                                                           |
+|   3    |   ro   |   0x1   | HOSTIDLE                   | Host functionality is idle. No Host transaction is in progress                                                                                                                                                               |
+|   2    |   ro   |   0x1   | FMTEMPTY                   | Host mode FMT FIFO is empty                                                                                                                                                                                                  |
+|   1    |   ro   |    x    | RXFULL                     | Host mode RX FIFO is full                                                                                                                                                                                                    |
+|   0    |   ro   |    x    | FMTFULL                    | Host mode FMT FIFO is full                                                                                                                                                                                                   |
 
 ## RDATA
 I2C Read Data
@@ -543,7 +545,12 @@ I2C target transmit data
 |  7:0   |   wo   |   0x0   | TXDATA |               |
 
 ## HOST_TIMEOUT_CTRL
-I2C host clock generation timeout value (in units of input clock frequency)
+I2C host clock generation timeout value (in units of input clock frequency).
+
+In an active transaction in Target-Mode, if the Controller ceases to send SCL pulses
+for this number of cycles then the "host_timeout" interrupt will be asserted.
+
+Set this CSR to 0 to disable this behaviour.
 - Offset: `0x60`
 - Reset default: `0x0`
 - Reset mask: `0xffffffff`
@@ -596,5 +603,37 @@ When it reaches its maximum value it will stay at that value.
 |  31:8  |        |         |                   | Reserved      |
 |  7:0   |   rc   |   0x0   | TARGET_NACK_COUNT |               |
 
+## HOST_NACK_HANDLER_TIMEOUT
+Timeout in Host-Mode for an unhandled NACK before hardware automatically ends the transaction.
+(in units of input clock frequency)
+
+In Host-Mode during an active Controller-Transmitter transfer, if the Target NACKs a byte
+the 'nak' interrupt is asserted and the Byte-Formatted Programming Mode FSM halts awaiting
+software intervention. Software must acknowledge the interrupt (CIP 'Event-Type') to allow
+the state machine to continue, typically after clearing out the FMTFIFO to start a new transfer.
+While halted, the active transaction is not ended (no STOP (P) condition is created), and the
+block releases both SCL and SDA.
+
+This timeout can be used to automatically disable the block if software does not handle the
+'nak' interrupt in a timely manner. If the timeout expires, ([`CTRL.HOSTMODE`](#ctrl)) will be disabled
+which creates a STOP (P) condition on the bus ending the active transaction. Additionally, the
+[`STATUS.HOST_DISABLED_NACK_TIMEOUT`](#status) bit is set to alert software.
+
+The enable bit must be set for this feature to operate.
+- Offset: `0x6c`
+- Reset default: `0x0`
+- Reset mask: `0xffffffff`
+
+### Fields
+
+```wavejson
+{"reg": [{"name": "VAL", "bits": 31, "attr": ["rw"], "rotate": 0}, {"name": "EN", "bits": 1, "attr": ["rw"], "rotate": -90}], "config": {"lanes": 1, "fontsize": 10, "vspace": 80}}
+```
+
+|  Bits  |  Type  |  Reset  | Name   | Description                                                     |
+|:------:|:------:|:-------:|:-------|:----------------------------------------------------------------|
+|   31   |   rw   |   0x0   | EN     | Timeout enable                                                  |
+|  30:0  |   rw   |   0x0   | VAL    | Unhandled NAK timeout value (in units of input clock frequency) |
+
 
 <!-- END CMDGEN -->
diff --git a/hw/ip/i2c/doc/theory_of_operation.md b/hw/ip/i2c/doc/theory_of_operation.md
index 6c14c0b128180..5b7e6c18cd215 100644
--- a/hw/ip/i2c/doc/theory_of_operation.md
+++ b/hw/ip/i2c/doc/theory_of_operation.md
@@ -87,6 +87,24 @@ Typically every byte transmitted must also receive an ACK signal, and the IP wil
 However, there are some I2C commands which do not require an ACK.
 In those cases this flag should be asserted with FBYTE indicating no ACK is expected and no interrupt should be raised if the ACK is not received.
 
+#### Halt-on-NAK
+
+If the Host-Mode Controller-Transmitter transmits a byte and the 9th bit is a NACK from the Target/Bus, the `nak` interrupt is usually asserted (modulo the effect of [`FDATA.NAKOK`](registers.md#fdata)).
+If the 'nak' interrupt is asserted, the Byte-Formatted Programming Mode FSM will halt until the interrupt has been acknowledged using the standard 'Event-Type' interrupt acknowledgement (W1C to INTR_STATE).
+Software will likely want to do one of two things in handling this irq:
+1. End the current transaction by setting [`CTRL.ENABLEHOST`](registers.md#ctrl) to `1'b0`, and clear the FIFOs ready to begin a new transaction.
+2. Clear the FIFOs, then begin a new transfer without ending the transaction by add new FDATA indicators to the FMTFIFO.
+   In this case, the first entry written to the FMTFIFO should have [`FDATA.START`](registers.md#fdata) set to `1'b1` to create a repeated start condition.
+
+While the FSM is halted, SCL/SDA are released and the bus is observed as having an elongated 9th clock period.
+
+The Halt-on-'NAK' behaviour may be problematic if SW is not responsive, so there is a timeout mechanism that can automatically end the transaction by creating a STOP condition and disabling Host-Mode.
+This is configured using the [`HOST_NACK_HANDLER_TIMEOUT`](registers.md#host_nack_handler_timeout) CSR, which allows software to configure the delay before hardware will terminate the transaction.
+Hardware will also automatically clear [`CTRL.ENABLEHOST`](registers.md#ctrl) when this occurs.
+If this mechanism activates, software can be informed by reading the [`STATUS.HOST_DISABLED_NACK_TIMEOUT`](registers.md#status) bit.
+This field is cleared when software next activates Host-Mode by setting [`CTRL.ENABLEHOST`](registers.md#ctrl) to `1'b1`.
+Before re-activating Host-Mode, software should ensure that the 'nak' interrupt has been handled and acknowledged.
+
 ### Target Address Registers
 
 I2C target device is assigned two 7-bit address and 7-bit mask pairs.
@@ -214,8 +232,9 @@ Firmware can configure the threshold value via the register [`HOST_FIFO_CONFIG.F
 
 If the RX FIFO receives an additional write request when its FIFO is full, the interrupt `rx_overflow` is asserted and the character is dropped.
 
-If the module transmits a byte, but receives no ACK signal, the `nak` interrupt is usually asserted.
-In cases where a byte is transmitted and no ACK is expected or required, that byte should be submitted with NAKOK flag also asserted.
+If the module transmits a byte and the 9th bit is a NACK from the Target/Bus, the `nak` interrupt is usually asserted (modulo the effect of [`FDATA.NAKOK`](registers.md#fdata)).
+If the 'nak' interrupt is asserted, the Byte-Formatted Programming Mode FSM will halt until the interrupt has been acknowledged.
+See [the Halt-on-NAK section](#halt-on-nak) above for more details on this behaviour.
 
 When the I2C module is in transmit mode, the `scl_interference` or `sda_interference` interrupts will be asserted if the IP identifies that some other device (host or target) on the bus is forcing either signal low and interfering with the transmission.
 It should be noted that the `scl_interference` interrupt is not raised in the case when the target device is stretching the clock.
diff --git a/hw/ip/i2c/dv/env/i2c_env.core b/hw/ip/i2c/dv/env/i2c_env.core
index 6bcebef1144f1..33a3e13bfee54 100644
--- a/hw/ip/i2c/dv/env/i2c_env.core
+++ b/hw/ip/i2c/dv/env/i2c_env.core
@@ -52,6 +52,7 @@ filesets:
       - seq_lib/i2c_target_hrst_vseq.sv: {is_include_file: true}
       - seq_lib/i2c_host_mode_toggle_vseq.sv: {is_include_file: true}
       - seq_lib/i2c_glitch_vseq.sv: {is_include_file: true}
+      - seq_lib/i2c_host_may_nack_vseq.sv: {is_include_file: true}
     file_type: systemVerilogSource
 
 generate:
diff --git a/hw/ip/i2c/dv/env/seq_lib/i2c_base_vseq.sv b/hw/ip/i2c/dv/env/seq_lib/i2c_base_vseq.sv
index ad9d27d765ad6..fafeec22157b1 100644
--- a/hw/ip/i2c/dv/env/seq_lib/i2c_base_vseq.sv
+++ b/hw/ip/i2c/dv/env/seq_lib/i2c_base_vseq.sv
@@ -462,7 +462,11 @@ class i2c_base_vseq extends cip_base_vseq #(
     print_format_flag(item, msg, do_print);
   endtask : program_format_flag
 
-  // read interrupts and randomly clear interrupts if set
+  // Read and clear interrupts
+  //
+  // - Clear all interrupts that are active
+  // - Add a delay of 'clear_intr_dly' cycles before the W1C operation
+  // - If 'nak' irq is active, add an extra delay of 1000 cycles
   virtual task process_interrupts();
     bit [TL_DW-1:0] intr_state, intr_clear;
 
@@ -487,6 +491,11 @@ class i2c_base_vseq extends cip_base_vseq #(
     if (bit'(get_field_val(ral.intr_state.tx_stretch, intr_clear))) begin
       `uvm_info(`gfn, "\n  clearing tx_stretch", UVM_DEBUG)
     end
+    if (bit'(get_field_val(ral.intr_state.nak, intr_clear))) begin
+      // Add a longer delay to mimic a software handler clearing the NAK condition
+      cfg.clk_rst_vif.wait_clks(1_000);
+      `uvm_info(`gfn, "Clearing 'NAK' interrupt, allowing FSM to continue...", UVM_DEBUG)
+    end
 
     `DV_CHECK_MEMBER_RANDOMIZE_FATAL(clear_intr_dly)
     cfg.clk_rst_vif.wait_clks(clear_intr_dly);
diff --git a/hw/ip/i2c/dv/env/seq_lib/i2c_host_may_nack_vseq.sv b/hw/ip/i2c/dv/env/seq_lib/i2c_host_may_nack_vseq.sv
new file mode 100644
index 0000000000000..c2c49464cda66
--- /dev/null
+++ b/hw/ip/i2c/dv/env/seq_lib/i2c_host_may_nack_vseq.sv
@@ -0,0 +1,40 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+class i2c_host_may_nack_vseq extends i2c_rx_tx_vseq;
+  `uvm_object_utils(i2c_host_may_nack_vseq)
+  `uvm_object_new
+
+  virtual task i2c_init(if_mode_e mode = Host);
+    super.i2c_init();
+    // Mask some interrupts that are just noise for this test.
+    ral.intr_enable.fmt_threshold.set(1'b0);
+    ral.intr_enable.tx_threshold.set(1'b0);
+    ral.intr_enable.sda_interference.set(1'b0);
+    ral.intr_enable.scl_interference.set(1'b0);
+    ral.intr_enable.sda_unstable.set(1'b0);
+    ral.intr_enable.stretch_timeout.set(1'b0);
+    csr_update(ral.intr_enable);
+
+    // Enable the 'nak' timeout feature, but with a longer timeout than our handler latency.
+    ral.host_nack_handler_timeout.en.set(1'b1);
+    ral.host_nack_handler_timeout.val.set(30'd5000);
+    csr_update(ral.host_nack_handler_timeout);
+  endtask
+
+  // Override the base vseq method to configure an agent which may sometime NACK
+  virtual task agent_init(if_mode_e mode = Device);
+    i2c_target_may_nack_seq may_nack_seq;
+
+    case (mode)
+      Device: begin
+        `uvm_create_obj(i2c_target_may_nack_seq, may_nack_seq)
+        fork may_nack_seq.start(p_sequencer.i2c_sequencer_h); join_none
+      end
+      Host:    `uvm_fatal(`gfn, "This vseq requires the agent to be in TARGET-Mode!")
+      default: `uvm_fatal(`gfn, "Invalid 'if_mode'!")
+    endcase
+  endtask : agent_init
+
+endclass : i2c_host_may_nack_vseq
diff --git a/hw/ip/i2c/dv/env/seq_lib/i2c_vseq_list.sv b/hw/ip/i2c/dv/env/seq_lib/i2c_vseq_list.sv
index 5952ccf2b50c1..9a1d9e537f9b6 100644
--- a/hw/ip/i2c/dv/env/seq_lib/i2c_vseq_list.sv
+++ b/hw/ip/i2c/dv/env/seq_lib/i2c_vseq_list.sv
@@ -34,3 +34,4 @@
 `include "i2c_target_hrst_vseq.sv"
 `include "i2c_host_mode_toggle_vseq.sv"
 `include "i2c_glitch_vseq.sv"
+`include "i2c_host_may_nack_vseq.sv"
diff --git a/hw/ip/i2c/dv/i2c_sim_cfg.hjson b/hw/ip/i2c/dv/i2c_sim_cfg.hjson
index f0a9ec1e23579..b6d66f83046e4 100644
--- a/hw/ip/i2c/dv/i2c_sim_cfg.hjson
+++ b/hw/ip/i2c/dv/i2c_sim_cfg.hjson
@@ -235,6 +235,10 @@
       uvm_test_seq: "i2c_host_mode_toggle_vseq"
       run_timeout_mins: 10
     }
+    {
+      name: "i2c_host_may_nack"
+      uvm_test_seq: "i2c_host_may_nack_vseq"
+    }
   ]
 
   // List of regressions.
@@ -249,7 +253,7 @@
               "i2c_host_fifo_watermark", "i2c_host_fifo_overflow", "i2c_host_fifo_reset_fmt",
               "i2c_host_rx_oversample",  "i2c_host_stretch_timeout",
               "i2c_host_fifo_fmt_empty", "i2c_host_fifo_reset_rx", "i2c_host_stretch_timeout",
-              "i2c_host_fifo_full",
+              "i2c_host_fifo_full", "i2c_host_may_nack",
               "i2c_host_error_intr"]
     }
     {
diff --git a/hw/ip/i2c/rtl/i2c_core.sv b/hw/ip/i2c/rtl/i2c_core.sv
index 3e7ce83d8a8f7..bf627a753369a 100644
--- a/hw/ip/i2c/rtl/i2c_core.sv
+++ b/hw/ip/i2c/rtl/i2c_core.sv
@@ -60,6 +60,8 @@ module i2c_core import i2c_pkg::*;
   logic [31:0] host_timeout;
   logic [30:0] nack_timeout;
   logic        nack_timeout_en;
+  logic [30:0] host_nack_handler_timeout;
+  logic        host_nack_handler_timeout_en;
 
   logic scl_sync;
   logic sda_sync;
@@ -79,6 +81,9 @@ module i2c_core import i2c_pkg::*;
   logic event_host_timeout;
 
   logic target_sr_p_cond;
+  logic unhandled_unexp_nak;
+  logic status_host_disabled_nack_timeout_d;
+  logic status_host_disabled_nack_timeout_de;
 
   logic [15:0] scl_rx_val;
   logic [15:0] sda_rx_val;
@@ -148,6 +153,7 @@ module i2c_core import i2c_pkg::*;
 
   logic        host_enable;
   logic        target_enable;
+  logic        host_disable;
   logic        line_loopback;
   logic        target_loopback;
 
@@ -157,6 +163,7 @@ module i2c_core import i2c_pkg::*;
   logic [6:0]  target_mask1;
 
   // Unused parts of exposed bits
+  logic        unused_ctrl_bits;
   logic        unused_rx_thr_qe;
   logic        unused_fmt_thr_qe;
   logic        unused_tx_thr_qe;
@@ -168,12 +175,20 @@ module i2c_core import i2c_pkg::*;
   logic        unused_alert_test_q;
   logic        unused_txrst_on_cond_qe;
 
+  assign hw2reg.ctrl.enablehost.d = 1'b0;
+  assign hw2reg.ctrl.enablehost.de = host_disable;
+  assign hw2reg.ctrl.enabletarget.d = 1'b0;
+  assign hw2reg.ctrl.enabletarget.de = 1'b0;
+  assign hw2reg.ctrl.llpbk.d = 1'b0;
+  assign hw2reg.ctrl.llpbk.de = 1'b0;
+
   assign hw2reg.status.fmtfull.d = ~fmt_fifo_wready;
   assign hw2reg.status.rxfull.d = ~rx_fifo_wready;
   assign hw2reg.status.fmtempty.d = ~fmt_fifo_rvalid;
   assign hw2reg.status.hostidle.d = host_idle;
   assign hw2reg.status.targetidle.d = target_idle;
   assign hw2reg.status.rxempty.d = ~rx_fifo_rvalid;
+
   assign hw2reg.rdata.d = rx_fifo_rdata;
   assign hw2reg.host_fifo_status.fmtlvl.d = MaxFifoDepthW'(fmt_fifo_depth);
   assign hw2reg.host_fifo_status.rxlvl.d = MaxFifoDepthW'(rx_fifo_depth);
@@ -223,21 +238,23 @@ module i2c_core import i2c_pkg::*;
     end
   end
 
-  assign thigh           = reg2hw.timing0.thigh.q;
-  assign tlow            = reg2hw.timing0.tlow.q;
-  assign t_r             = reg2hw.timing1.t_r.q;
-  assign t_f             = reg2hw.timing1.t_f.q;
-  assign tsu_sta         = reg2hw.timing2.tsu_sta.q;
-  assign thd_sta         = reg2hw.timing2.thd_sta.q;
-  assign tsu_dat         = reg2hw.timing3.tsu_dat.q;
-  assign thd_dat         = reg2hw.timing3.thd_dat.q;
-  assign tsu_sto         = reg2hw.timing4.tsu_sto.q;
-  assign t_buf           = reg2hw.timing4.t_buf.q;
-  assign stretch_timeout = reg2hw.timeout_ctrl.val.q;
-  assign timeout_enable  = reg2hw.timeout_ctrl.en.q;
-  assign host_timeout    = reg2hw.host_timeout_ctrl.q;
-  assign nack_timeout    = reg2hw.target_timeout_ctrl.val.q;
-  assign nack_timeout_en = reg2hw.target_timeout_ctrl.en.q;
+  assign thigh                        = reg2hw.timing0.thigh.q;
+  assign tlow                         = reg2hw.timing0.tlow.q;
+  assign t_r                          = reg2hw.timing1.t_r.q;
+  assign t_f                          = reg2hw.timing1.t_f.q;
+  assign tsu_sta                      = reg2hw.timing2.tsu_sta.q;
+  assign thd_sta                      = reg2hw.timing2.thd_sta.q;
+  assign tsu_dat                      = reg2hw.timing3.tsu_dat.q;
+  assign thd_dat                      = reg2hw.timing3.thd_dat.q;
+  assign tsu_sto                      = reg2hw.timing4.tsu_sto.q;
+  assign t_buf                        = reg2hw.timing4.t_buf.q;
+  assign stretch_timeout              = reg2hw.timeout_ctrl.val.q;
+  assign timeout_enable               = reg2hw.timeout_ctrl.en.q;
+  assign host_timeout                 = reg2hw.host_timeout_ctrl.q;
+  assign nack_timeout                 = reg2hw.target_timeout_ctrl.val.q;
+  assign nack_timeout_en              = reg2hw.target_timeout_ctrl.en.q;
+  assign host_nack_handler_timeout    = reg2hw.host_nack_handler_timeout.val.q;
+  assign host_nack_handler_timeout_en = reg2hw.host_nack_handler_timeout.en.q;
 
   assign i2c_fifo_rxrst      = reg2hw.fifo_ctrl.rxrst.q & reg2hw.fifo_ctrl.rxrst.qe;
   assign i2c_fifo_fmtrst     = reg2hw.fifo_ctrl.fmtrst.q & reg2hw.fifo_ctrl.fmtrst.qe;
@@ -284,7 +301,20 @@ module i2c_core import i2c_pkg::*;
   assign fmt_flag_read_continue = fmt_fifo_rvalid ? fmt_fifo_rdata[11] : '0;
   assign fmt_flag_nak_ok        = fmt_fifo_rvalid ? fmt_fifo_rdata[12] : '0;
 
+  // Operating this HWIP as a controller-transmitter, the addressed Target device
+  // may NACK our bytes. In Byte-Formatted Programming Mode, each FDATA format indicator
+  // can set the 'NAKOK' bit to ignore the Target's NACK and proceed to the next item in
+  // the FMTFIFO. If 'NAKOK' is not set, the 'nak' interrupt is asserted, and the FSM
+  // halts until software intervenes.
+  // To acknowledge the 'NACK', software should acknowledge the interrupt using the
+  // standard W1C mechanism to the INTR_STATE register.
+  assign unhandled_unexp_nak = reg2hw.intr_state.nak.q;
+
   // Unused parts of exposed bits
+  assign unused_ctrl_bits = ^{
+    reg2hw.ctrl.enabletarget.qe,
+    reg2hw.ctrl.llpbk.qe
+  };
   assign unused_rx_thr_qe  = reg2hw.host_fifo_config.rx_thresh.qe;
   assign unused_fmt_thr_qe = reg2hw.host_fifo_config.fmt_thresh.qe;
   assign unused_tx_thr_qe  = reg2hw.target_fifo_config.tx_thresh.qe;
@@ -385,71 +415,75 @@ module i2c_core import i2c_pkg::*;
     .clk_i,
     .rst_ni,
 
-    .scl_i                   (scl_sync),
-    .scl_o                   (scl_out_fsm),
-    .sda_i                   (sda_sync),
-    .sda_o                   (sda_out_fsm),
+    .scl_i                          (scl_sync),
+    .scl_o                          (scl_out_fsm),
+    .sda_i                          (sda_sync),
+    .sda_o                          (sda_out_fsm),
 
-    .host_enable_i           (host_enable),
-    .target_enable_i         (target_enable),
+    .host_enable_i                  (host_enable),
+    .target_enable_i                (target_enable),
+    .host_disable_o                 (host_disable),
 
     .fmt_fifo_rvalid_i       (fmt_fifo_rvalid),
     .fmt_fifo_depth_i        (fmt_fifo_depth),
     .fmt_fifo_rready_o       (fmt_fifo_rready),
 
-    .fmt_byte_i              (fmt_byte),
-    .fmt_flag_start_before_i (fmt_flag_start_before),
-    .fmt_flag_stop_after_i   (fmt_flag_stop_after),
-    .fmt_flag_read_bytes_i   (fmt_flag_read_bytes),
-    .fmt_flag_read_continue_i(fmt_flag_read_continue),
-    .fmt_flag_nak_ok_i       (fmt_flag_nak_ok),
+    .fmt_byte_i                     (fmt_byte),
+    .fmt_flag_start_before_i        (fmt_flag_start_before),
+    .fmt_flag_stop_after_i          (fmt_flag_stop_after),
+    .fmt_flag_read_bytes_i          (fmt_flag_read_bytes),
+    .fmt_flag_read_continue_i       (fmt_flag_read_continue),
+    .fmt_flag_nak_ok_i              (fmt_flag_nak_ok),
+    .unhandled_unexp_nak_i          (unhandled_unexp_nak),
 
-    .rx_fifo_wvalid_o        (rx_fifo_wvalid),
-    .rx_fifo_wdata_o         (rx_fifo_wdata),
+    .rx_fifo_wvalid_o               (rx_fifo_wvalid),
+    .rx_fifo_wdata_o                (rx_fifo_wdata),
 
     .tx_fifo_rvalid_i        (tx_fifo_rvalid),
     .tx_fifo_rready_o        (tx_fifo_rready),
     .tx_fifo_rdata_i         (tx_fifo_rdata),
 
-    .acq_fifo_wready_o       (acq_fifo_wready),
-    .acq_fifo_wvalid_o       (acq_fifo_wvalid),
-    .acq_fifo_wdata_o        (acq_fifo_wdata),
-    .acq_fifo_rdata_i        (acq_fifo_rdata),
-    .acq_fifo_depth_i        (acq_fifo_depth),
-
-    .host_idle_o             (host_idle),
-    .target_idle_o           (target_idle),
-
-    .thigh_i                 (thigh),
-    .tlow_i                  (tlow),
-    .t_r_i                   (t_r),
-    .t_f_i                   (t_f),
-    .thd_sta_i               (thd_sta),
-    .tsu_sta_i               (tsu_sta),
-    .tsu_sto_i               (tsu_sto),
-    .tsu_dat_i               (tsu_dat),
-    .thd_dat_i               (thd_dat),
-    .t_buf_i                 (t_buf),
-    .stretch_timeout_i       (stretch_timeout),
-    .timeout_enable_i        (timeout_enable),
-    .host_timeout_i          (host_timeout),
-    .nack_timeout_i          (nack_timeout),
-    .nack_timeout_en_i       (nack_timeout_en),
-    .target_address0_i       (target_address0),
-    .target_mask0_i          (target_mask0),
-    .target_address1_i       (target_address1),
-    .target_mask1_i          (target_mask1),
-    .target_sr_p_cond_o      (target_sr_p_cond),
-    .event_target_nack_o     (event_target_nack),
-    .event_nak_o             (event_nak),
-    .event_scl_interference_o(event_scl_interference),
-    .event_sda_interference_o(event_sda_interference),
-    .event_stretch_timeout_o (event_stretch_timeout),
-    .event_sda_unstable_o    (event_sda_unstable),
-    .event_cmd_complete_o    (event_cmd_complete),
-    .event_tx_stretch_o      (event_tx_stretch),
-    .event_unexp_stop_o      (event_unexp_stop),
-    .event_host_timeout_o    (event_host_timeout)
+    .acq_fifo_wready_o              (acq_fifo_wready),
+    .acq_fifo_wvalid_o              (acq_fifo_wvalid),
+    .acq_fifo_wdata_o               (acq_fifo_wdata),
+    .acq_fifo_rdata_i               (acq_fifo_rdata),
+    .acq_fifo_depth_i               (acq_fifo_depth),
+
+    .host_idle_o                    (host_idle),
+    .target_idle_o                  (target_idle),
+
+    .thigh_i                        (thigh),
+    .tlow_i                         (tlow),
+    .t_r_i                          (t_r),
+    .t_f_i                          (t_f),
+    .thd_sta_i                      (thd_sta),
+    .tsu_sta_i                      (tsu_sta),
+    .tsu_sto_i                      (tsu_sto),
+    .tsu_dat_i                      (tsu_dat),
+    .thd_dat_i                      (thd_dat),
+    .t_buf_i                        (t_buf),
+    .stretch_timeout_i              (stretch_timeout),
+    .timeout_enable_i               (timeout_enable),
+    .host_timeout_i                 (host_timeout),
+    .nack_timeout_i                 (nack_timeout),
+    .nack_timeout_en_i              (nack_timeout_en),
+    .host_nack_handler_timeout_i    (host_nack_handler_timeout),
+    .host_nack_handler_timeout_en_i (host_nack_handler_timeout_en),
+    .target_address0_i              (target_address0),
+    .target_mask0_i                 (target_mask0),
+    .target_address1_i              (target_address1),
+    .target_mask1_i                 (target_mask1),
+    .target_sr_p_cond_o             (target_sr_p_cond),
+    .event_target_nack_o            (event_target_nack),
+    .event_nak_o                    (event_nak),
+    .event_scl_interference_o       (event_scl_interference),
+    .event_sda_interference_o       (event_sda_interference),
+    .event_stretch_timeout_o        (event_stretch_timeout),
+    .event_sda_unstable_o           (event_sda_unstable),
+    .event_cmd_complete_o           (event_cmd_complete),
+    .event_tx_stretch_o             (event_tx_stretch),
+    .event_unexp_stop_o             (event_unexp_stop),
+    .event_host_timeout_o           (event_host_timeout)
   );
 
   prim_intr_hw #(
@@ -665,6 +699,47 @@ module i2c_core import i2c_pkg::*;
     .intr_o                 (intr_host_timeout_o)
   );
 
+  // The STATUS CSR is defined as hqbdxt, as most values in it are swaccess: "ro" and
+  // simply forward certain internal signals to the register interface.
+  // However, the HOST_DISABLED_NACK_TIMEOUT field is flopped, so manually instantiate here.
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0),
+    .Mubi    (1'b0)
+  ) u_status_host_disabled_nack_timeout_reg (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (status_host_disabled_nack_timeout_de),
+    .d      (status_host_disabled_nack_timeout_d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (),
+    .ds     (),
+
+    // to register interface (read)
+    .qs     (hw2reg.status.host_disabled_nack_timeout.d)
+  );
+  // Set -> When the 'host_disable' signal is pulsed by the FSM.
+  // Clear -> When SW sets ctrl.enablehost to 1'b1.
+  assign status_host_disabled_nack_timeout_de =
+    host_disable |                                           // Set
+    (reg2hw.ctrl.enablehost.qe & reg2hw.ctrl.enablehost.q) ; // Clear
+  assign status_host_disabled_nack_timeout_d = host_disable;
+
+  ////////////////
+  // ASSERTIONS //
+  ////////////////
+
+  `ASSERT_PULSE(HostDisablePulse_A, host_disable)
+
   `ASSERT_INIT(FifoDepthValid_A, FifoDepth > 0 && FifoDepthW <= MaxFifoDepthW)
   `ASSERT_INIT(AcqFifoDepthValid_A, AcqFifoDepth > 0 && AcqFifoDepthW <= MaxFifoDepthW)
 
diff --git a/hw/ip/i2c/rtl/i2c_fsm.sv b/hw/ip/i2c/rtl/i2c_fsm.sv
index a1ff4d9c1f056..d351caff140d7 100644
--- a/hw/ip/i2c/rtl/i2c_fsm.sv
+++ b/hw/ip/i2c/rtl/i2c_fsm.sv
@@ -21,6 +21,7 @@ module i2c_fsm import i2c_pkg::*;
 
   input        host_enable_i, // enable host functionality
   input        target_enable_i, // enable target functionality
+  output logic host_disable_o, // disable host mode
 
   input                      fmt_fifo_rvalid_i, // indicates there is valid data in fmt_fifo
   input [FifoDepthWidth-1:0] fmt_fifo_depth_i,  // fmt_fifo_depth
@@ -31,6 +32,7 @@ module i2c_fsm import i2c_pkg::*;
   input                      fmt_flag_read_bytes_i,   // indicates byte is an number of reads
   input                      fmt_flag_read_continue_i,// host to send Ack to final byte read
   input                      fmt_flag_nak_ok_i,       // no Ack is expected
+  input                      unhandled_unexp_nak_i,
 
   output logic                     rx_fifo_wvalid_o, // high if there is valid data in rx_fifo
   output logic [RX_FIFO_WIDTH-1:0] rx_fifo_wdata_o,  // byte in rx_fifo read from target
@@ -63,6 +65,8 @@ module i2c_fsm import i2c_pkg::*;
   input [31:0] host_timeout_i,     // max time target waits for host to pull clock down
   input [30:0] nack_timeout_i,     // max time target may stretch until it should NACK
   input        nack_timeout_en_i,  // enable nack timeout
+  input [30:0] host_nack_handler_timeout_i, // Timeout threshold for unhandled Host-Mode 'nak' irq.
+  input        host_nack_handler_timeout_en_i,
 
   input logic [6:0] target_address0_i,
   input logic [6:0] target_mask0_i,
@@ -90,6 +94,8 @@ module i2c_fsm import i2c_pkg::*;
                                  // or clock idle by host.
   logic [30:0] stretch_active_cnt; // In target mode keep track of how long it has stretched for
                                    // the NACK timeout feature.
+  logic [30:0] unhandled_nak_cnt; // In Host-mode, count cycles where the FSM is halted awaiting
+                                  // the nak irq to be handled by SW.
 
   // (IP in HOST-Mode) This bit is active when the FSM is in a state where a TARGET might
   // be trying to stretch the clock, preventing the controller FSM from continuing.
@@ -189,7 +195,12 @@ module i2c_fsm import i2c_pkg::*;
         tNoDelay    : tcount_d = 20'h00001;
         default     : tcount_d = 20'h00001;
       endcase
-    end else if (host_enable_i || target_enable_i) begin
+    end else if (
+      host_enable_i ||
+      target_enable_i ||
+      // If we disable Host-Mode mid-txn, keep counting until the end of
+      // byte, at which point we create a STOP condition then return to Idle.
+      (!host_idle_o && !host_enable_i)) begin
       tcount_d = tcount_q - 1'b1;
     end
   end
@@ -263,6 +274,26 @@ module i2c_fsm import i2c_pkg::*;
     end
   end
 
+  // While the FSM is halted due to an unhandled 'nak' irq in Host-Mode, this counter can
+  // be used to trigger a timeout which disables Host-Mode and creates a STOP condition to
+  // end the transaction.
+  logic unhandled_nak_cnt_expired;
+  always_ff @ (posedge clk_i or negedge rst_ni) begin : unhandled_nak_cnt_b
+    if (!rst_ni) begin
+      unhandled_nak_cnt <= '0;
+      unhandled_nak_cnt_expired <= 1'b0;
+    end else if (unhandled_unexp_nak_i && host_enable_i && host_nack_handler_timeout_en_i) begin
+      // Increment the counter while the FSM is halted.
+      unhandled_nak_cnt <= unhandled_nak_cnt + 1'b1;
+      if (unhandled_nak_cnt > host_nack_handler_timeout_i) begin
+        unhandled_nak_cnt_expired <= 1'b1;
+      end
+    end else begin
+      unhandled_nak_cnt <= '0;
+      unhandled_nak_cnt_expired <= 1'b0;
+    end
+  end
+
   // Latch the nack next byte value when we receive an address to write to but
   // there is no space in the ACQ FIFO. The address is still ack'ed to be
   // compatible with the
@@ -505,7 +536,7 @@ module i2c_fsm import i2c_pkg::*;
     AcquireByte,
     // Target function sends ack to external host
     AcquireAckWait, AcquireAckSetup, AcquireAckPulse, AcquireAckHold,
-    // Target function sends not ackowledge to external host
+    // Target function sends not acknowledge to external host
     NackWait, NackSetup, NackPulse, NackHold,
     // Target function clock stretch handling.
     StretchAddr,
@@ -1024,6 +1055,7 @@ module i2c_fsm import i2c_pkg::*;
     event_tx_stretch_o = 1'b0;
     set_nack_next_byte = 1'b0;
     clear_nack_next_byte = 1'b0;
+    host_disable_o = 1'b0;
 
     unique case (state_q)
       // Idle: initial state, SDA and SCL are released (high)
@@ -1122,10 +1154,26 @@ module i2c_fsm import i2c_pkg::*;
           // Saw stretching. Remain in this state and don't count down until we see SCL high.
           load_tcount = 1'b1;
           tcount_sel = tClockHigh;
-        end else if (tcount_q == 20'd1) begin
-          state_d = HoldDevAck;
-          load_tcount = 1'b1;
-          tcount_sel = tHoldBit;
+        end else begin
+          if (unhandled_unexp_nak_i) begin
+            // If we are awaiting software to handle an unexpected NACK, halt the FSM here.
+            // The current transaction does not end, and SCL remains released so the observed
+            // bus behaviour is a very long 9th clock pulse. The next entry from the FMTFIFO
+            // is not popped until the NACK is acknowledged by software.
+            load_tcount = 1'b1;
+            tcount_sel = tClockHigh;
+            if (unhandled_nak_cnt_expired) begin
+              // If our timeout counter expires, generate a STOP condition and disable Host-Mode.
+              state_d = ClockStop;
+              load_tcount = 1'b1;
+              tcount_sel = tClockStop;
+              host_disable_o = 1'b1;
+            end
+          end else if (tcount_q == 20'd1) begin
+            state_d = HoldDevAck;
+            load_tcount = 1'b1;
+            tcount_sel = tHoldBit;
+          end
         end
       end
       // HoldDevAck: SCL is pulled low
@@ -1563,6 +1611,7 @@ module i2c_fsm import i2c_pkg::*;
         log_stop = 1'b0;
         input_byte_clr = 1'b0;
         event_tx_stretch_o = 1'b0;
+        host_disable_o = 1'b0;
       end
     endcase // unique case (state_q)
 
diff --git a/hw/ip/i2c/rtl/i2c_pkg.sv b/hw/ip/i2c/rtl/i2c_pkg.sv
index 975496d52609b..5ef116c73e4df 100644
--- a/hw/ip/i2c/rtl/i2c_pkg.sv
+++ b/hw/ip/i2c/rtl/i2c_pkg.sv
@@ -23,7 +23,7 @@ package i2c_pkg;
     // 2. We received too many bytes in a write request and had to NACK a data
     // byte. The NACK'ed data byte is still in the data field for inspection.
     AcqNack      = 3'b100,
-    // AcqNackStart menas that we got a write request to our address, we sent
+    // AcqNackStart means that we got a write request to our address, we sent
     // an ACK to back to the host so that we can be compatible with SMBus, but
     // now we must unconditionally NACK the next byte. We cannot record that
     // NACK'ed byte because there is no space in the ACQ FIFO. The OpenTitan
diff --git a/hw/ip/i2c/rtl/i2c_reg_pkg.sv b/hw/ip/i2c/rtl/i2c_reg_pkg.sv
index 74cc862ce1df6..78c3a0840472c 100644
--- a/hw/ip/i2c/rtl/i2c_reg_pkg.sv
+++ b/hw/ip/i2c/rtl/i2c_reg_pkg.sv
@@ -185,12 +185,15 @@ package i2c_reg_pkg;
   typedef struct packed {
     struct packed {
       logic        q;
+      logic        qe;
     } llpbk;
     struct packed {
       logic        q;
+      logic        qe;
     } enabletarget;
     struct packed {
       logic        q;
+      logic        qe;
     } enablehost;
   } i2c_reg2hw_ctrl_reg_t;
 
@@ -385,6 +388,15 @@ package i2c_reg_pkg;
     logic [7:0]  q;
   } i2c_reg2hw_target_nack_count_reg_t;
 
+  typedef struct packed {
+    struct packed {
+      logic        q;
+    } en;
+    struct packed {
+      logic [30:0] q;
+    } val;
+  } i2c_reg2hw_host_nack_handler_timeout_reg_t;
+
   typedef struct packed {
     struct packed {
       logic        d;
@@ -448,6 +460,21 @@ package i2c_reg_pkg;
     } host_timeout;
   } i2c_hw2reg_intr_state_reg_t;
 
+  typedef struct packed {
+    struct packed {
+      logic        d;
+      logic        de;
+    } enablehost;
+    struct packed {
+      logic        d;
+      logic        de;
+    } enabletarget;
+    struct packed {
+      logic        d;
+      logic        de;
+    } llpbk;
+  } i2c_hw2reg_ctrl_reg_t;
+
   typedef struct packed {
     struct packed {
       logic        d;
@@ -479,6 +506,9 @@ package i2c_reg_pkg;
     struct packed {
       logic        d;
     } acqempty;
+    struct packed {
+      logic        d;
+    } host_disabled_nack_timeout;
   } i2c_hw2reg_status_reg_t;
 
   typedef struct packed {
@@ -528,35 +558,37 @@ package i2c_reg_pkg;
 
   // Register -> HW type
   typedef struct packed {
-    i2c_reg2hw_intr_state_reg_t intr_state; // [471:457]
-    i2c_reg2hw_intr_enable_reg_t intr_enable; // [456:442]
-    i2c_reg2hw_intr_test_reg_t intr_test; // [441:412]
-    i2c_reg2hw_alert_test_reg_t alert_test; // [411:410]
-    i2c_reg2hw_ctrl_reg_t ctrl; // [409:407]
-    i2c_reg2hw_rdata_reg_t rdata; // [406:398]
-    i2c_reg2hw_fdata_reg_t fdata; // [397:379]
-    i2c_reg2hw_fifo_ctrl_reg_t fifo_ctrl; // [378:371]
-    i2c_reg2hw_host_fifo_config_reg_t host_fifo_config; // [370:345]
-    i2c_reg2hw_target_fifo_config_reg_t target_fifo_config; // [344:317]
-    i2c_reg2hw_ovrd_reg_t ovrd; // [316:314]
-    i2c_reg2hw_timing0_reg_t timing0; // [313:282]
-    i2c_reg2hw_timing1_reg_t timing1; // [281:250]
-    i2c_reg2hw_timing2_reg_t timing2; // [249:218]
-    i2c_reg2hw_timing3_reg_t timing3; // [217:186]
-    i2c_reg2hw_timing4_reg_t timing4; // [185:154]
-    i2c_reg2hw_timeout_ctrl_reg_t timeout_ctrl; // [153:122]
-    i2c_reg2hw_target_id_reg_t target_id; // [121:94]
-    i2c_reg2hw_acqdata_reg_t acqdata; // [93:81]
-    i2c_reg2hw_txdata_reg_t txdata; // [80:72]
-    i2c_reg2hw_host_timeout_ctrl_reg_t host_timeout_ctrl; // [71:40]
-    i2c_reg2hw_target_timeout_ctrl_reg_t target_timeout_ctrl; // [39:8]
-    i2c_reg2hw_target_nack_count_reg_t target_nack_count; // [7:0]
+    i2c_reg2hw_intr_state_reg_t intr_state; // [506:492]
+    i2c_reg2hw_intr_enable_reg_t intr_enable; // [491:477]
+    i2c_reg2hw_intr_test_reg_t intr_test; // [476:447]
+    i2c_reg2hw_alert_test_reg_t alert_test; // [446:445]
+    i2c_reg2hw_ctrl_reg_t ctrl; // [444:439]
+    i2c_reg2hw_rdata_reg_t rdata; // [438:430]
+    i2c_reg2hw_fdata_reg_t fdata; // [429:411]
+    i2c_reg2hw_fifo_ctrl_reg_t fifo_ctrl; // [410:403]
+    i2c_reg2hw_host_fifo_config_reg_t host_fifo_config; // [402:377]
+    i2c_reg2hw_target_fifo_config_reg_t target_fifo_config; // [376:349]
+    i2c_reg2hw_ovrd_reg_t ovrd; // [348:346]
+    i2c_reg2hw_timing0_reg_t timing0; // [345:314]
+    i2c_reg2hw_timing1_reg_t timing1; // [313:282]
+    i2c_reg2hw_timing2_reg_t timing2; // [281:250]
+    i2c_reg2hw_timing3_reg_t timing3; // [249:218]
+    i2c_reg2hw_timing4_reg_t timing4; // [217:186]
+    i2c_reg2hw_timeout_ctrl_reg_t timeout_ctrl; // [185:154]
+    i2c_reg2hw_target_id_reg_t target_id; // [153:126]
+    i2c_reg2hw_acqdata_reg_t acqdata; // [125:113]
+    i2c_reg2hw_txdata_reg_t txdata; // [112:104]
+    i2c_reg2hw_host_timeout_ctrl_reg_t host_timeout_ctrl; // [103:72]
+    i2c_reg2hw_target_timeout_ctrl_reg_t target_timeout_ctrl; // [71:40]
+    i2c_reg2hw_target_nack_count_reg_t target_nack_count; // [39:32]
+    i2c_reg2hw_host_nack_handler_timeout_reg_t host_nack_handler_timeout; // [31:0]
   } i2c_reg2hw_t;
 
   // HW -> register type
   typedef struct packed {
-    i2c_hw2reg_intr_state_reg_t intr_state; // [147:118]
-    i2c_hw2reg_status_reg_t status; // [117:108]
+    i2c_hw2reg_intr_state_reg_t intr_state; // [154:125]
+    i2c_hw2reg_ctrl_reg_t ctrl; // [124:119]
+    i2c_hw2reg_status_reg_t status; // [118:108]
     i2c_hw2reg_rdata_reg_t rdata; // [107:100]
     i2c_hw2reg_host_fifo_status_reg_t host_fifo_status; // [99:76]
     i2c_hw2reg_target_fifo_status_reg_t target_fifo_status; // [75:52]
@@ -593,6 +625,7 @@ package i2c_reg_pkg;
   parameter logic [BlockAw-1:0] I2C_HOST_TIMEOUT_CTRL_OFFSET = 7'h 60;
   parameter logic [BlockAw-1:0] I2C_TARGET_TIMEOUT_CTRL_OFFSET = 7'h 64;
   parameter logic [BlockAw-1:0] I2C_TARGET_NACK_COUNT_OFFSET = 7'h 68;
+  parameter logic [BlockAw-1:0] I2C_HOST_NACK_HANDLER_TIMEOUT_OFFSET = 7'h 6c;
 
   // Reset values for hqbdxt registers and their fields
   parameter logic [14:0] I2C_INTR_TEST_RESVAL = 15'h 0;
@@ -613,7 +646,7 @@ package i2c_reg_pkg;
   parameter logic [0:0] I2C_INTR_TEST_HOST_TIMEOUT_RESVAL = 1'h 0;
   parameter logic [0:0] I2C_ALERT_TEST_RESVAL = 1'h 0;
   parameter logic [0:0] I2C_ALERT_TEST_FATAL_FAULT_RESVAL = 1'h 0;
-  parameter logic [9:0] I2C_STATUS_RESVAL = 10'h 33c;
+  parameter logic [10:0] I2C_STATUS_RESVAL = 11'h 33c;
   parameter logic [0:0] I2C_STATUS_FMTEMPTY_RESVAL = 1'h 1;
   parameter logic [0:0] I2C_STATUS_HOSTIDLE_RESVAL = 1'h 1;
   parameter logic [0:0] I2C_STATUS_TARGETIDLE_RESVAL = 1'h 1;
@@ -654,11 +687,12 @@ package i2c_reg_pkg;
     I2C_TXDATA,
     I2C_HOST_TIMEOUT_CTRL,
     I2C_TARGET_TIMEOUT_CTRL,
-    I2C_TARGET_NACK_COUNT
+    I2C_TARGET_NACK_COUNT,
+    I2C_HOST_NACK_HANDLER_TIMEOUT
   } i2c_id_e;
 
   // Register width information to check illegal writes
-  parameter logic [3:0] I2C_PERMIT [27] = '{
+  parameter logic [3:0] I2C_PERMIT [28] = '{
     4'b 0011, // index[ 0] I2C_INTR_STATE
     4'b 0011, // index[ 1] I2C_INTR_ENABLE
     4'b 0011, // index[ 2] I2C_INTR_TEST
@@ -685,7 +719,8 @@ package i2c_reg_pkg;
     4'b 0001, // index[23] I2C_TXDATA
     4'b 1111, // index[24] I2C_HOST_TIMEOUT_CTRL
     4'b 1111, // index[25] I2C_TARGET_TIMEOUT_CTRL
-    4'b 0001  // index[26] I2C_TARGET_NACK_COUNT
+    4'b 0001, // index[26] I2C_TARGET_NACK_COUNT
+    4'b 1111  // index[27] I2C_HOST_NACK_HANDLER_TIMEOUT
   };
 
 endpackage
diff --git a/hw/ip/i2c/rtl/i2c_reg_top.sv b/hw/ip/i2c/rtl/i2c_reg_top.sv
index b9c733c662c7c..9bd617b3df941 100644
--- a/hw/ip/i2c/rtl/i2c_reg_top.sv
+++ b/hw/ip/i2c/rtl/i2c_reg_top.sv
@@ -52,9 +52,9 @@ module i2c_reg_top (
 
   // also check for spurious write enables
   logic reg_we_err;
-  logic [26:0] reg_we_check;
+  logic [27:0] reg_we_check;
   prim_reg_we_check #(
-    .OneHotWidth(27)
+    .OneHotWidth(28)
   ) u_prim_reg_we_check (
     .clk_i(clk_i),
     .rst_ni(rst_ni),
@@ -213,6 +213,7 @@ module i2c_reg_top (
   logic status_acqfull_qs;
   logic status_txempty_qs;
   logic status_acqempty_qs;
+  logic status_host_disabled_nack_timeout_qs;
   logic rdata_re;
   logic [7:0] rdata_qs;
   logic fdata_we;
@@ -310,6 +311,11 @@ module i2c_reg_top (
   logic target_nack_count_re;
   logic [7:0] target_nack_count_qs;
   logic [7:0] target_nack_count_wd;
+  logic host_nack_handler_timeout_we;
+  logic [30:0] host_nack_handler_timeout_val_qs;
+  logic [30:0] host_nack_handler_timeout_val_wd;
+  logic host_nack_handler_timeout_en_qs;
+  logic host_nack_handler_timeout_en_wd;
 
   // Register instances
   // R[intr_state]: V(False)
@@ -1392,6 +1398,17 @@ module i2c_reg_top (
 
 
   // R[ctrl]: V(False)
+  logic ctrl_qe;
+  logic [2:0] ctrl_flds_we;
+  prim_flop #(
+    .Width(1),
+    .ResetValue(0)
+  ) u_ctrl0_qe (
+    .clk_i(clk_i),
+    .rst_ni(rst_ni),
+    .d_i(&ctrl_flds_we),
+    .q_o(ctrl_qe)
+  );
   //   F[enablehost]: 0:0
   prim_subreg #(
     .DW      (1),
@@ -1407,17 +1424,18 @@ module i2c_reg_top (
     .wd     (ctrl_enablehost_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0),
+    .de     (hw2reg.ctrl.enablehost.de),
+    .d      (hw2reg.ctrl.enablehost.d),
 
     // to internal hardware
-    .qe     (),
+    .qe     (ctrl_flds_we[0]),
     .q      (reg2hw.ctrl.enablehost.q),
     .ds     (),
 
     // to register interface (read)
     .qs     (ctrl_enablehost_qs)
   );
+  assign reg2hw.ctrl.enablehost.qe = ctrl_qe;
 
   //   F[enabletarget]: 1:1
   prim_subreg #(
@@ -1434,17 +1452,18 @@ module i2c_reg_top (
     .wd     (ctrl_enabletarget_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0),
+    .de     (hw2reg.ctrl.enabletarget.de),
+    .d      (hw2reg.ctrl.enabletarget.d),
 
     // to internal hardware
-    .qe     (),
+    .qe     (ctrl_flds_we[1]),
     .q      (reg2hw.ctrl.enabletarget.q),
     .ds     (),
 
     // to register interface (read)
     .qs     (ctrl_enabletarget_qs)
   );
+  assign reg2hw.ctrl.enabletarget.qe = ctrl_qe;
 
   //   F[llpbk]: 2:2
   prim_subreg #(
@@ -1461,17 +1480,18 @@ module i2c_reg_top (
     .wd     (ctrl_llpbk_wd),
 
     // from internal hardware
-    .de     (1'b0),
-    .d      ('0),
+    .de     (hw2reg.ctrl.llpbk.de),
+    .d      (hw2reg.ctrl.llpbk.d),
 
     // to internal hardware
-    .qe     (),
+    .qe     (ctrl_flds_we[2]),
     .q      (reg2hw.ctrl.llpbk.q),
     .ds     (),
 
     // to register interface (read)
     .qs     (ctrl_llpbk_qs)
   );
+  assign reg2hw.ctrl.llpbk.qe = ctrl_qe;
 
 
   // R[status]: V(True)
@@ -1625,6 +1645,21 @@ module i2c_reg_top (
     .qs     (status_acqempty_qs)
   );
 
+  //   F[host_disabled_nack_timeout]: 10:10
+  prim_subreg_ext #(
+    .DW    (1)
+  ) u_status_host_disabled_nack_timeout (
+    .re     (status_re),
+    .we     (1'b0),
+    .wd     ('0),
+    .d      (hw2reg.status.host_disabled_nack_timeout.d),
+    .qre    (),
+    .qe     (),
+    .q      (),
+    .ds     (),
+    .qs     (status_host_disabled_nack_timeout_qs)
+  );
+
 
   // R[rdata]: V(True)
   prim_subreg_ext #(
@@ -2923,8 +2958,64 @@ module i2c_reg_top (
   );
 
 
+  // R[host_nack_handler_timeout]: V(False)
+  //   F[val]: 30:0
+  prim_subreg #(
+    .DW      (31),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (31'h0),
+    .Mubi    (1'b0)
+  ) u_host_nack_handler_timeout_val (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
 
-  logic [26:0] addr_hit;
+    // from register interface
+    .we     (host_nack_handler_timeout_we),
+    .wd     (host_nack_handler_timeout_val_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.host_nack_handler_timeout.val.q),
+    .ds     (),
+
+    // to register interface (read)
+    .qs     (host_nack_handler_timeout_val_qs)
+  );
+
+  //   F[en]: 31:31
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRW),
+    .RESVAL  (1'h0),
+    .Mubi    (1'b0)
+  ) u_host_nack_handler_timeout_en (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (host_nack_handler_timeout_we),
+    .wd     (host_nack_handler_timeout_en_wd),
+
+    // from internal hardware
+    .de     (1'b0),
+    .d      ('0),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.host_nack_handler_timeout.en.q),
+    .ds     (),
+
+    // to register interface (read)
+    .qs     (host_nack_handler_timeout_en_qs)
+  );
+
+
+
+  logic [27:0] addr_hit;
   always_comb begin
     addr_hit = '0;
     addr_hit[ 0] = (reg_addr == I2C_INTR_STATE_OFFSET);
@@ -2954,6 +3045,7 @@ module i2c_reg_top (
     addr_hit[24] = (reg_addr == I2C_HOST_TIMEOUT_CTRL_OFFSET);
     addr_hit[25] = (reg_addr == I2C_TARGET_TIMEOUT_CTRL_OFFSET);
     addr_hit[26] = (reg_addr == I2C_TARGET_NACK_COUNT_OFFSET);
+    addr_hit[27] = (reg_addr == I2C_HOST_NACK_HANDLER_TIMEOUT_OFFSET);
   end
 
   assign addrmiss = (reg_re || reg_we) ? ~|addr_hit : 1'b0 ;
@@ -2987,7 +3079,8 @@ module i2c_reg_top (
                (addr_hit[23] & (|(I2C_PERMIT[23] & ~reg_be))) |
                (addr_hit[24] & (|(I2C_PERMIT[24] & ~reg_be))) |
                (addr_hit[25] & (|(I2C_PERMIT[25] & ~reg_be))) |
-               (addr_hit[26] & (|(I2C_PERMIT[26] & ~reg_be)))));
+               (addr_hit[26] & (|(I2C_PERMIT[26] & ~reg_be))) |
+               (addr_hit[27] & (|(I2C_PERMIT[27] & ~reg_be)))));
   end
 
   // Generate write-enables
@@ -3182,6 +3275,11 @@ module i2c_reg_top (
   assign target_nack_count_re = addr_hit[26] & reg_re & !reg_error;
 
   assign target_nack_count_wd = '1;
+  assign host_nack_handler_timeout_we = addr_hit[27] & reg_we & !reg_error;
+
+  assign host_nack_handler_timeout_val_wd = reg_wdata[30:0];
+
+  assign host_nack_handler_timeout_en_wd = reg_wdata[31];
 
   // Assign write-enables to checker logic vector.
   always_comb begin
@@ -3213,6 +3311,7 @@ module i2c_reg_top (
     reg_we_check[24] = host_timeout_ctrl_we;
     reg_we_check[25] = target_timeout_ctrl_we;
     reg_we_check[26] = 1'b0;
+    reg_we_check[27] = host_nack_handler_timeout_we;
   end
 
   // Read data return
@@ -3294,6 +3393,7 @@ module i2c_reg_top (
         reg_rdata_next[7] = status_acqfull_qs;
         reg_rdata_next[8] = status_txempty_qs;
         reg_rdata_next[9] = status_acqempty_qs;
+        reg_rdata_next[10] = status_host_disabled_nack_timeout_qs;
       end
 
       addr_hit[6]: begin
@@ -3407,6 +3507,11 @@ module i2c_reg_top (
         reg_rdata_next[7:0] = target_nack_count_qs;
       end
 
+      addr_hit[27]: begin
+        reg_rdata_next[30:0] = host_nack_handler_timeout_val_qs;
+        reg_rdata_next[31] = host_nack_handler_timeout_en_qs;
+      end
+
       default: begin
         reg_rdata_next = '1;
       end

PATCH_EOF
