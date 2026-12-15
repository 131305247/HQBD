#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/tlul/common.core b/hw/ip/tlul/common.core
index ce02f38d89ed0..1ef2417c1eaea 100644
--- a/hw/ip/tlul/common.core
+++ b/hw/ip/tlul/common.core
@@ -14,6 +14,7 @@ filesets:
       - rtl/tlul_fifo_sync.sv
       - rtl/tlul_fifo_async.sv
       - rtl/tlul_assert.sv
+      - rtl/tlul_err.sv
       - rtl/tlul_assert_multiple.sv
     file_type: systemVerilogSource
 
diff --git a/hw/ip/tlul/rtl/tlul_adapter_reg.sv b/hw/ip/tlul/rtl/tlul_adapter_reg.sv
index 87d88870062b9..8bd3931136265 100644
--- a/hw/ip/tlul/rtl/tlul_adapter_reg.sv
+++ b/hw/ip/tlul/rtl/tlul_adapter_reg.sv
@@ -39,6 +39,7 @@ module tlul_adapter_reg import tlul_pkg::*; #(
 
   logic addr_align_err;     // Size and alignment
   logic malformed_meta_err; // User signal format error or unsupported
+  logic tl_err;             // Common TL-UL error checker
 
   logic [IW-1:0]  reqid;
   logic [SZW-1:0] reqsz;
@@ -58,7 +59,6 @@ module tlul_adapter_reg import tlul_pkg::*; #(
   assign wdata_o = tl_i.a_data;
   assign be_o    = tl_i.a_mask;
 
-
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni)    outstanding <= 1'b0;
     else if (a_ack) outstanding <= 1'b1;
@@ -102,7 +102,7 @@ module tlul_adapter_reg import tlul_pkg::*; #(
   };
 
   //= Error Handling ==========================================================
-  assign err_internal = addr_align_err | malformed_meta_err ;
+  assign err_internal = addr_align_err | malformed_meta_err | tl_err ;
 
   // malformed_meta_err
   //    Raised if not supported feature is turned on or user signal has malformed
@@ -122,6 +122,14 @@ module tlul_adapter_reg import tlul_pkg::*; #(
     end
   end
 
+  // tl_err : separate checker
+  tlul_err u_err (
+    .clk_i,
+    .rst_ni,
+    .tl_i,
+    .err_o (tl_err)
+  );
+
   `ASSERT_INIT(MatchedWidthAssert, RegDw == top_pkg::TL_DW)
 
 endmodule
diff --git a/hw/ip/tlul/rtl/tlul_err.sv b/hw/ip/tlul/rtl/tlul_err.sv
new file mode 100644
index 0000000000000..feaa6045a33e0
--- /dev/null
+++ b/hw/ip/tlul/rtl/tlul_err.sv
@@ -0,0 +1,93 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+
+module tlul_err import tlul_pkg::*; (
+  input clk_i,
+  input rst_ni,
+
+  input tl_h2d_t tl_i,
+
+  output logic err_o
+);
+
+  localparam int IW  = $bits(tl_i.a_source);
+  localparam int SZW = $bits(tl_i.a_size);
+  localparam int DW  = $bits(tl_i.a_data);
+  localparam int MW  = $bits(tl_i.a_mask);
+  localparam int SubAW = $clog2(DW/8);
+
+  logic opcode_allowed, a_config_allowed;
+
+  logic op_full, op_partial, op_get;
+  assign op_full    = (tl_i.a_opcode == PutFullData);
+  assign op_partial = (tl_i.a_opcode == PutPartialData);
+  assign op_get     = (tl_i.a_opcode == Get);
+
+  // Anything that doesn't fall into the permitted category, it raises an error
+  assign err_o = ~(opcode_allowed & a_config_allowed);
+
+  // opcode check
+  assign opcode_allowed = (tl_i.a_opcode == PutFullData)
+                        | (tl_i.a_opcode == PutPartialData)
+                        | (tl_i.a_opcode == Get);
+
+  // a channel configuration check
+  logic addr_sz_chk;    // address and size alignment check
+  logic mask_chk;       // inactive lane a_mask check
+  logic fulldata_chk;   // PutFullData should have size match to mask
+
+  logic [MW-1:0] mask;
+
+  assign mask = (1 << tl_i.a_address[SubAW-1:0]);
+
+  always_comb begin
+    addr_sz_chk  = 1'b0;
+    mask_chk     = 1'b0;
+    fulldata_chk = 1'b0; // Only valid when opcode is PutFullData
+
+    if (tl_i.a_valid) begin
+      unique case (tl_i.a_size)
+        'h0: begin // 1 Byte
+          addr_sz_chk  = 1'b1;
+          mask_chk     = ~|(tl_i.a_mask & ~mask);
+          fulldata_chk = mask_chk;
+        end
+
+        'h1: begin // 2 Byte
+          addr_sz_chk  = ~tl_i.a_address[0];
+          // check inactive lanes if lower 2B, check a_mask[3:2], if uppwer 2B, a_mask[1:0]
+          mask_chk     = (tl_i.a_address[1]) ? ~|(tl_i.a_mask & 4'b0011)
+                       : ~|(tl_i.a_mask & 4'b1100);
+          fulldata_chk = (tl_i.a_address[1]) ? &tl_i.a_mask[3:2] : &tl_i.a_mask[1:0] ;
+        end
+
+        'h2: begin // 4 Byte
+          addr_sz_chk  = ~|tl_i.a_address[SubAW-1:0];
+          mask_chk     = 1'b1;
+          fulldata_chk = &tl_i.a_mask[3:0];
+        end
+
+        default: begin // else
+          addr_sz_chk  = 1'b0;
+          mask_chk     = 1'b0;
+          fulldata_chk = 1'b0;
+        end
+      endcase
+    end else begin
+      addr_sz_chk  = 1'b0;
+      mask_chk     = 1'b0;
+      fulldata_chk = 1'b0;
+    end
+  end
+
+  assign a_config_allowed = addr_sz_chk
+                          & (op_get | mask_chk)
+                          & (op_get | op_partial | fulldata_chk) ;
+
+  // Only 32 bit data width for current tlul_err
+  `ASSERT_INIT(dataWidthOnly32_A, DW == 32)
+
+endmodule
+

PATCH_EOF
