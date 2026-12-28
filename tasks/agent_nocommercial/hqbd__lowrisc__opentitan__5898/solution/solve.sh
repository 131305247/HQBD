#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/keymgr.core b/hw/ip/keymgr/keymgr.core
index 6f91717cbcb91..c9dac82f2d8bf 100644
--- a/hw/ip/keymgr/keymgr.core
+++ b/hw/ip/keymgr/keymgr.core
@@ -12,6 +12,7 @@ filesets:
       - lowrisc:prim:all
       - lowrisc:prim:lfsr
       - lowrisc:prim:lc_sync
+      - lowrisc:prim:msb_extend
       - lowrisc:ip:keymgr_pkg
       - lowrisc:ip:kmac_pkg
     files:
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index b41ab8ecf0259..ee287009fcc5d 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -413,7 +413,10 @@ module keymgr_ctrl import keymgr_pkg::*;(
       StCtrlWipe: begin
         update_sel = KeyUpdateWipe;
         stage_sel_o = Disable;
+
+        // while wiping, accept commands, but treat them all as invalid operations
         op_accept = 1'b1;
+        invalid_op = 1'b1;
 
         // If the enable is dropped during the middle of a transaction, we clear and wait for that
         // transaction to gracefully complete (if it can).
diff --git a/hw/ip/keymgr/rtl/keymgr_input_checks.sv b/hw/ip/keymgr/rtl/keymgr_input_checks.sv
index ab1da17326f76..e2f20a65061ee 100644
--- a/hw/ip/keymgr/rtl/keymgr_input_checks.sv
+++ b/hw/ip/keymgr/rtl/keymgr_input_checks.sv
@@ -32,16 +32,69 @@ module keymgr_input_checks import keymgr_pkg::*;(
   assign key_version_vld_o = key_version_i <= cur_max_key_version;
 
   // general data check
-  assign creator_seed_vld_o = valid_chk(MaxWidth'(creator_seed_i));
-  assign owner_seed_vld_o = valid_chk(MaxWidth'(owner_seed_i));
-  assign devid_vld_o = valid_chk(MaxWidth'(devid_i));
-  assign health_state_vld_o = valid_chk(MaxWidth'(health_state_i));
+  logic [MaxWidth-1:0] creator_seed_padded, owner_seed_padded, devid_padded, health_state_padded;
+
+  prim_msb_extend #(
+    .InWidth(KeyWidth),
+    .OutWidth(MaxWidth)
+  ) u_creator_seed (
+    .in_i(creator_seed_i),
+    .out_o(creator_seed_padded)
+  );
+
+  prim_msb_extend #(
+    .InWidth(KeyWidth),
+    .OutWidth(MaxWidth)
+  ) u_owner_seed (
+    .in_i(owner_seed_i),
+    .out_o(owner_seed_padded)
+  );
+
+  prim_msb_extend #(
+    .InWidth(DevIdWidth),
+    .OutWidth(MaxWidth)
+  ) u_devid (
+    .in_i(devid_i),
+    .out_o(devid_padded)
+  );
+
+  prim_msb_extend #(
+    .InWidth(HealthStateWidth),
+    .OutWidth(MaxWidth)
+  ) u_health_state (
+    .in_i(health_state_i),
+    .out_o(health_state_padded)
+  );
+
+  assign creator_seed_vld_o = valid_chk(creator_seed_padded);
+  assign owner_seed_vld_o = valid_chk(owner_seed_padded);
+  assign devid_vld_o = valid_chk(devid_padded);
+  assign health_state_vld_o = valid_chk(health_state_padded);
 
   // key check
   logic unused_key_vld;
   assign unused_key_vld = key_i.valid;
-  assign key_vld_o = valid_chk(MaxWidth'(key_i.key_share0)) &
-                     valid_chk(MaxWidth'(key_i.key_share1));
+
+  logic [MaxWidth-1:0] key_share0_padded;
+  logic [MaxWidth-1:0] key_share1_padded;
+
+  prim_msb_extend #(
+    .InWidth(KeyWidth),
+    .OutWidth(MaxWidth)
+  ) u_key_share0 (
+    .in_i(key_i.key_share0),
+    .out_o(key_share0_padded)
+  );
+
+  prim_msb_extend #(
+    .InWidth(KeyWidth),
+    .OutWidth(MaxWidth)
+  ) u_key_share1 (
+    .in_i(key_i.key_share1),
+    .out_o(key_share1_padded)
+  );
+
+  assign key_vld_o = valid_chk(key_share0_padded) & valid_chk(key_share1_padded);
 
   // checks for all 0's or all 1's of value
   function automatic logic valid_chk (logic [MaxWidth-1:0] value);
diff --git a/hw/ip/prim/prim_msb_extend.core b/hw/ip/prim/prim_msb_extend.core
new file mode 100644
index 0000000000000..5738854430d95
--- /dev/null
+++ b/hw/ip/prim/prim_msb_extend.core
@@ -0,0 +1,39 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim:msb_extend"
+description: "Extend msb"
+filesets:
+  files_rtl:
+    depend:
+      - lowrisc:prim:assert
+    files:
+      - rtl/prim_msb_extend.sv
+    file_type: systemVerilogSource
+
+  files_verilator_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+
+  files_ascentlint_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+    file_type: waiver
+
+  files_veriblelint_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+
+targets:
+  default:
+    filesets:
+      - tool_verilator   ? (files_verilator_waiver)
+      - tool_ascentlint  ? (files_ascentlint_waiver)
+      - tool_veriblelint ? (files_veriblelint_waiver)
+      - files_rtl
diff --git a/hw/ip/prim/rtl/prim_msb_extend.sv b/hw/ip/prim/rtl/prim_msb_extend.sv
new file mode 100644
index 0000000000000..9b37c64a148cf
--- /dev/null
+++ b/hw/ip/prim/rtl/prim_msb_extend.sv
@@ -0,0 +1,27 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
+// Extend the output with the msb of the input
+
+`include "prim_assert.sv"
+
+module prim_msb_extend # (
+  parameter int InWidth = 2,
+  parameter int OutWidth = 2
+) (
+  input [InWidth-1:0] in_i,
+  output [OutWidth-1:0] out_o
+);
+
+  `ASSERT_INIT(WidthCheck_A, OutWidth >= InWidth)
+
+  localparam int WidthDiff = OutWidth - InWidth;
+
+  if (WidthDiff == 0) begin : gen_feedthru
+    assign out_o = in_i;
+  end else begin : gen_tieoff
+    assign out_o = {{WidthDiff{in_i[InWidth-1]}}, in_i};
+  end
+
+endmodule

PATCH_EOF
