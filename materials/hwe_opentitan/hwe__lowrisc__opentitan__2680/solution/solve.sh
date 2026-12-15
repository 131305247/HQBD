#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/prim/prim.core b/hw/ip/prim/prim.core
index 58465ec6e6e9e..6bc7d0ee30bc0 100644
--- a/hw/ip/prim/prim.core
+++ b/hw/ip/prim/prim.core
@@ -15,6 +15,8 @@ filesets:
       - lowrisc:prim:pad_wrapper
       - lowrisc:prim:prim_pkg
       - lowrisc:prim:clock_mux2
+      - lowrisc:prim:flop
+      - lowrisc:prim:flop_2sync
     files:
       - rtl/prim_clock_inverter.sv
       - rtl/prim_clock_gating_sync.sv
@@ -29,7 +31,6 @@ filesets:
       - rtl/prim_sram_arbiter.sv
       - rtl/prim_fifo_async.sv
       - rtl/prim_fifo_sync.sv
-      - rtl/prim_flop_2sync.sv
       - rtl/prim_sync_reqack.sv
       - rtl/prim_keccak.sv
       - rtl/prim_lfsr.sv
diff --git a/hw/ip/prim/prim_clock_buf.core b/hw/ip/prim/prim_clock_buf.core
new file mode 100644
index 0000000000000..724a29e57aa48
--- /dev/null
+++ b/hw/ip/prim/prim_clock_buf.core
@@ -0,0 +1,25 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim:clock_buf"
+description: "Generic clock buffer"
+filesets:
+  primgen_dep:
+    depend:
+      - lowrisc:prim:prim_pkg
+      - lowrisc:prim:primgen
+
+generate:
+  impl:
+    generator: primgen
+    parameters:
+      prim_name: clock_buf
+
+targets:
+  default:
+    filesets:
+      - primgen_dep
+    generate:
+      - impl
diff --git a/hw/ip/prim/prim_flop.core b/hw/ip/prim/prim_flop.core
new file mode 100644
index 0000000000000..e007e9fa46280
--- /dev/null
+++ b/hw/ip/prim/prim_flop.core
@@ -0,0 +1,25 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim:flop"
+description: "Generic flop"
+filesets:
+  primgen_dep:
+    depend:
+      - lowrisc:prim:prim_pkg
+      - lowrisc:prim:primgen
+
+generate:
+  impl:
+    generator: primgen
+    parameters:
+      prim_name: flop
+
+targets:
+  default:
+    filesets:
+      - primgen_dep
+    generate:
+      - impl
diff --git a/hw/ip/prim/prim_flop_2sync.core b/hw/ip/prim/prim_flop_2sync.core
new file mode 100644
index 0000000000000..b814a78147f39
--- /dev/null
+++ b/hw/ip/prim/prim_flop_2sync.core
@@ -0,0 +1,25 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim:flop_2sync"
+description: "Primitive synchronizer"
+filesets:
+  primgen_dep:
+    depend:
+      - lowrisc:prim:prim_pkg
+      - lowrisc:prim:primgen
+
+generate:
+  impl:
+    generator: primgen
+    parameters:
+      prim_name: flop_2sync
+
+targets:
+  default:
+    filesets:
+      - primgen_dep
+    generate:
+      - impl
diff --git a/hw/ip/prim/rtl/prim_flop_2sync.sv b/hw/ip/prim/rtl/prim_flop_2sync.sv
deleted file mode 100644
index 757fe18ddfd7c..0000000000000
--- a/hw/ip/prim/rtl/prim_flop_2sync.sv
+++ /dev/null
@@ -1,28 +0,0 @@
-// Copyright lowRISC contributors.
-// Licensed under the Apache License, Version 2.0, see LICENSE for details.
-// SPDX-License-Identifier: Apache-2.0
-//
-// Generic double-synchronizer flop
-
-module prim_flop_2sync #(
-  parameter int Width      = 16,
-  parameter logic [Width-1:0] ResetValue = '0
-) (
-  input                    clk_i,    // receive clock
-  input                    rst_ni,
-  input        [Width-1:0] d,
-  output logic [Width-1:0] q
-);
-
-  logic [Width-1:0] intq;
-
-  always_ff @(posedge clk_i or negedge rst_ni)
-    if (!rst_ni) begin
-      intq <= ResetValue;
-      q    <= ResetValue;
-    end else begin
-      intq <= d;
-      q    <= intq;
-    end
-
-endmodule
diff --git a/hw/ip/prim_generic/prim_generic_clock_buf.core b/hw/ip/prim_generic/prim_generic_clock_buf.core
new file mode 100644
index 0000000000000..e51f32a411672
--- /dev/null
+++ b/hw/ip/prim_generic/prim_generic_clock_buf.core
@@ -0,0 +1,40 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim_generic:clock_buf"
+description: "clock buffer"
+filesets:
+  files_rtl:
+    files:
+      - rtl/prim_generic_clock_buf.sv
+    file_type: systemVerilogSource
+
+  files_verilator_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+    file_type: vlt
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
+      - lowrisc:lint:comportable
+
+targets:
+  default:
+    filesets:
+      - tool_verilator   ? (files_verilator_waiver)
+      - tool_ascentlint  ? (files_ascentlint_waiver)
+      - tool_veriblelint ? (files_veriblelint_waiver)
+      - files_rtl
diff --git a/hw/ip/prim_generic/prim_generic_flop.core b/hw/ip/prim_generic/prim_generic_flop.core
new file mode 100644
index 0000000000000..e44b7b4c12f61
--- /dev/null
+++ b/hw/ip/prim_generic/prim_generic_flop.core
@@ -0,0 +1,40 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim_generic:flop"
+description: "generic flop"
+filesets:
+  files_rtl:
+    files:
+      - rtl/prim_generic_flop.sv
+    file_type: systemVerilogSource
+
+  files_verilator_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+    file_type: vlt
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
+      - lowrisc:lint:comportable
+
+targets:
+  default:
+    filesets:
+      - tool_verilator   ? (files_verilator_waiver)
+      - tool_ascentlint  ? (files_ascentlint_waiver)
+      - tool_veriblelint ? (files_veriblelint_waiver)
+      - files_rtl
diff --git a/hw/ip/prim_generic/prim_generic_flop_2sync.core b/hw/ip/prim_generic/prim_generic_flop_2sync.core
new file mode 100644
index 0000000000000..d9c3b932503b0
--- /dev/null
+++ b/hw/ip/prim_generic/prim_generic_flop_2sync.core
@@ -0,0 +1,40 @@
+CAPI=2:
+# Copyright lowRISC contributors.
+# Licensed under the Apache License, Version 2.0, see LICENSE for details.
+# SPDX-License-Identifier: Apache-2.0
+
+name: "lowrisc:prim_generic:flop_2sync"
+description: "Generic synchronizer cell"
+filesets:
+  files_rtl:
+    files:
+      - rtl/prim_generic_flop_2sync.sv
+    file_type: systemVerilogSource
+
+  files_verilator_waiver:
+    depend:
+      # common waivers
+      - lowrisc:lint:common
+    files:
+    file_type: vlt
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
+      - lowrisc:lint:comportable
+
+targets:
+  default:
+    filesets:
+      - tool_verilator   ? (files_verilator_waiver)
+      - tool_ascentlint  ? (files_ascentlint_waiver)
+      - tool_veriblelint ? (files_veriblelint_waiver)
+      - files_rtl
diff --git a/hw/ip/prim_generic/rtl/prim_generic_clock_buf.sv b/hw/ip/prim_generic/rtl/prim_generic_clock_buf.sv
new file mode 100644
index 0000000000000..dd5adf0e889c8
--- /dev/null
+++ b/hw/ip/prim_generic/rtl/prim_generic_clock_buf.sv
@@ -0,0 +1,14 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+`include "prim_assert.sv"
+
+module prim_generic_clock_buf (
+  input clk_i,
+  output logic clk_o
+);
+
+  assign clk_o = clk_i;
+
+endmodule // prim_generic_clock_buf
diff --git a/hw/ip/prim_generic/rtl/prim_generic_flop.sv b/hw/ip/prim_generic/rtl/prim_generic_flop.sv
new file mode 100644
index 0000000000000..0e620e98d2673
--- /dev/null
+++ b/hw/ip/prim_generic/rtl/prim_generic_flop.sv
@@ -0,0 +1,26 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+
+`include "prim_assert.sv"
+
+module prim_generic_flop # (
+  parameter int Width      = 1,
+  localparam int WidthSubOne = Width-1,
+  parameter logic [WidthSubOne:0] ResetValue = 0
+) (
+  input clk_i,
+  input rst_ni,
+  input [Width-1:0] d_i,
+  output logic [Width-1:0] q_o
+);
+
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      q_o <= ResetValue;
+    end else begin
+      q_o <= d_i;
+    end
+  end
+
+endmodule // prim_generic_flop
diff --git a/hw/ip/prim_generic/rtl/prim_generic_flop_2sync.sv b/hw/ip/prim_generic/rtl/prim_generic_flop_2sync.sv
new file mode 100644
index 0000000000000..e7ed9b8950406
--- /dev/null
+++ b/hw/ip/prim_generic/rtl/prim_generic_flop_2sync.sv
@@ -0,0 +1,43 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
+// Generic double-synchronizer flop
+// This may need to be moved to prim_generic if libraries have a specific cell
+// for synchronization
+
+module prim_generic_flop_2sync #(
+  parameter int Width       = 16,
+  localparam int WidthSubOne = Width-1, // temp work around #2679
+  parameter logic [WidthSubOne:0] ResetValue = '0
+) (
+  input                    clk_i,       // receive clock
+  input                    rst_ni,
+  input        [Width-1:0] d,
+  output logic [Width-1:0] q
+);
+
+  logic [Width-1:0] intq;
+
+  prim_flop #(
+    .Width(Width),
+    .ResetValue(ResetValue)
+  ) u_sync_1 (
+    .clk_i,
+    .rst_ni,
+    .d_i(d),
+    .q_o(intq)
+  );
+
+  prim_flop #(
+    .Width(Width),
+    .ResetValue(ResetValue)
+  ) u_sync_2 (
+    .clk_i,
+    .rst_ni,
+    .d_i(intq),
+    .q_o(q)
+  );
+
+
+endmodule
diff --git a/hw/ip/rstmgr/data/rstmgr.hjson b/hw/ip/rstmgr/data/rstmgr.hjson
index ace30b2764fe2..97a0076248722 100644
--- a/hw/ip/rstmgr/data/rstmgr.hjson
+++ b/hw/ip/rstmgr/data/rstmgr.hjson
@@ -19,7 +19,8 @@
   regwidth: "32",
   param_list: [
   ],
-
+  scan: "true",       // Enable `scanmode_i` port
+  scan_reset: "true", // Enable `test_rst_ni` port
   // Define rstmgr struct package
   inter_signal_list: [
     { struct:  "pwr_rst",    // pwr_rst_req_t, pwr_rst_rsp_t
@@ -54,7 +55,7 @@
       name:    "peri",
       act:     "rcv",
       package: "rstmgr_pkg", // Origin package (only needs for the req)
-    }
+    },
   ],
 
   registers: [
diff --git a/hw/ip/rstmgr/rtl/rstmgr.sv b/hw/ip/rstmgr/rtl/rstmgr.sv
index be8988fc97026..c2865726d35c7 100644
--- a/hw/ip/rstmgr/rtl/rstmgr.sv
+++ b/hw/ip/rstmgr/rtl/rstmgr.sv
@@ -37,17 +37,24 @@ module rstmgr import rstmgr_pkg::*; (
 
   // Interface to alert handler
   // always on resets
-  output rstmgr_out_t resets_o
+  output rstmgr_out_t resets_o,
+
+  input scan_rst_ni,
+  input scanmode_i
 
 );
 
+  localparam int NumRsts = 9;
+  logic [NumRsts-1:0] raw_resets, muxed_resets;
+  rstmgr_out_t resets_int;
+
   // receive POR and stretch
   // The por is at first stretched and synced on clk_aon
   rstmgr_por i_por (
     .clk_i(clk_aon_i),
     .rst_ni,
     .pok_i(ast_i.vcc_pok & ast_i.alw_pok),
-    .rst_no(resets_o.rst_por_aon_n)
+    .rst_no(resets_int.rst_por_aon_n)
   );
 
   // POR usage for the clkmgr
@@ -58,7 +65,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_main_i),
     .rst_ni(resets_o.rst_por_aon_n),
     .d(1'b1),
-    .q(resets_o.rst_por_n)
+    .q(resets_int.rst_por_n)
   );
 
   prim_flop_2sync #(
@@ -68,7 +75,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_io_i),
     .rst_ni(resets_o.rst_por_aon_n),
     .d(1'b1),
-    .q(resets_o.rst_por_io_n)
+    .q(resets_int.rst_por_io_n)
   );
 
   prim_flop_2sync #(
@@ -78,7 +85,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_usb_i),
     .rst_ni(resets_o.rst_por_aon_n),
     .d(1'b1),
-    .q(resets_o.rst_por_usb_n)
+    .q(resets_int.rst_por_usb_n)
   );
 
   ////////////////////////////////////////////////////
@@ -166,7 +173,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_io_i),
     .rst_ni(rst_lc_src_n[ALWAYS_ON_SEL]),
     .d(1'b1),
-    .q(resets_o.rst_lc_n)
+    .q(resets_int.rst_lc_n)
   );
 
   prim_flop_2sync #(
@@ -176,7 +183,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_main_i),
     .rst_ni(rst_sys_src_n[ALWAYS_ON_SEL]),
     .d(1'b1),
-    .q(resets_o.rst_sys_n)
+    .q(resets_int.rst_sys_n)
   );
 
   prim_flop_2sync #(
@@ -186,7 +193,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_io_i),
     .rst_ni(rst_sys_src_n[ALWAYS_ON_SEL]),
     .d(1'b1),
-    .q(resets_o.rst_sys_io_n)
+    .q(resets_int.rst_sys_io_n)
   );
 
   prim_flop_2sync #(
@@ -196,7 +203,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_io_i),
     .rst_ni(rst_sys_src_n[ALWAYS_ON_SEL]),
     .d(reg2hw.rst_spi_device_n.q),
-    .q(resets_o.rst_spi_device_n)
+    .q(resets_int.rst_spi_device_n)
   );
 
   prim_flop_2sync #(
@@ -206,7 +213,7 @@ module rstmgr import rstmgr_pkg::*; (
     .clk_i(clk_usb_i),
     .rst_ni(rst_sys_src_n[ALWAYS_ON_SEL]),
     .d(reg2hw.rst_usb_n.q),
-    .q(resets_o.rst_usb_n)
+    .q(resets_int.rst_usb_n)
   );
 
   ////////////////////////////////////////////////////
@@ -238,6 +245,35 @@ module rstmgr import rstmgr_pkg::*; (
     .rst_reasons_o(hw2reg.reset_info)
   );
 
+  ////////////////////////////////////////////////////
+  // Test reset bypass                              //
+  ////////////////////////////////////////////////////
+
+  assign raw_resets = {
+                      resets_int.rst_por_aon_n,
+                      resets_int.rst_por_n,
+                      resets_int.rst_por_io_n,
+                      resets_int.rst_por_usb_n,
+                      resets_int.rst_lc_n,
+                      resets_int.rst_sys_io_n,
+                      resets_int.rst_sys_n,
+                      resets_int.rst_spi_device_n,
+                      resets_int.rst_usb_n
+                      };
+
+  assign resets_o = muxed_resets;
+
+  // reuse clock muxes for balanced rise / fall
+  for (genvar i=0; i<NumRsts; i++) begin : gen_rst_muxes
+    prim_clock_mux2 u_rst_mux (
+      .clk0_i(raw_resets[i]),
+      .clk1_i(scan_rst_ni),
+      .sel_i(scanmode_i),
+      .clk_o(muxed_resets[i])
+    );
+  end
+
+
   ////////////////////////////////////////////////////
   // Assertions                                     //
   ////////////////////////////////////////////////////
diff --git a/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv b/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
index b098f1f341fe2..d3d476e71dcc0 100644
--- a/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
+++ b/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
@@ -25,10 +25,10 @@ module rstmgr_ctrl import rstmgr_pkg::*; #(
   localparam int OffDomainSelStart = ALWAYS_ON_SEL + 1;
 
   // the always on root reset
-  logic rst_aon_n;
+  logic rst_aon_nq;
 
   // the remaining resets
-  logic [OffDomains-1:0] rst_pd_n;
+  logic [OffDomains-1:0] rst_pd_nd, rst_pd_nq;
 
   // Parent resets may assert asynchronously, so we need to sync before using it as part
   // of the control path
@@ -44,28 +44,27 @@ module rstmgr_ctrl import rstmgr_pkg::*; #(
   );
 
   // always on handling
-  always_ff @(posedge clk_i or negedge rst_ni) begin
-    if (!rst_ni) begin
-      rst_aon_n <= '0;
-    end else begin
-      // if the parent is in reset, OR there's an always on reset request
-      // reset this node
-      rst_aon_n <= ~rst_req_i[ALWAYS_ON_SEL] & rst_parent_synced[ALWAYS_ON_SEL];
-    end
-  end
+  prim_flop u_aon_rst (
+    .clk_i,
+    .rst_ni,
+    .d_i(~rst_req_i[ALWAYS_ON_SEL] & rst_parent_synced[ALWAYS_ON_SEL]),
+    .q_o(rst_aon_nq)
+  );
+
 
   // the non-always-on domains
   // These reset whenever the always on domain reset, to ensure power definition consistency.
   // By extension, they also reset whenever the root (rst_ni) resets
-  always_ff @(posedge clk_i or negedge rst_aon_n) begin
-    if (!rst_aon_n) begin
-      rst_pd_n <= '0;
-    end else begin
-      rst_pd_n <= ~rst_req_i[OffDomainSelStart +: OffDomains] &
-                  rst_parent_synced[OffDomainSelStart +: OffDomains];
-    end
-  end
+  assign rst_pd_nd = ~rst_req_i[OffDomainSelStart +: OffDomains] &
+                     rst_parent_synced[OffDomainSelStart +: OffDomains];
+
+  prim_flop u_pd_rst (
+    .clk_i,
+    .rst_ni(rst_aon_nq),
+    .d_i(rst_pd_nd),
+    .q_o(rst_pd_nq)
+  );
 
-  assign rst_no = {rst_pd_n, rst_aon_n};
+  assign rst_no = {rst_pd_nq, rst_aon_nq};
 
 endmodule // rstmgr_ctrl
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index a9041a46e3d63..87bf9027d875a 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -331,6 +331,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: gpio
@@ -380,6 +381,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: spi_device
@@ -506,6 +508,7 @@
       alert_list: []
       wakeup_list: []
       scan: "true"
+      scan_reset: "false"
     }
     {
       name: flash_ctrl
@@ -608,6 +611,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
       inter_signal_list:
       [
         {
@@ -657,6 +661,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: aes
@@ -685,6 +690,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: hmac
@@ -759,6 +765,7 @@
       ]
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: rv_plic
@@ -788,6 +795,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: pinmux
@@ -826,6 +834,7 @@
         }
       ]
       scan: "false"
+      scan_reset: "false"
       inter_signal_list:
       [
         {
@@ -888,6 +897,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: alert_handler
@@ -973,6 +983,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: pwrmgr
@@ -1019,6 +1030,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
       inter_signal_list:
       [
         {
@@ -1148,7 +1160,8 @@
       interrupt_list: []
       alert_list: []
       wakeup_list: []
-      scan: "false"
+      scan: "true"
+      scan_reset: "true"
       inter_signal_list:
       [
         {
@@ -1243,6 +1256,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
       inter_signal_list:
       [
         {
@@ -1364,6 +1378,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
     }
     {
       name: usbdev
@@ -1640,6 +1655,7 @@
       alert_list: []
       wakeup_list: []
       scan: "false"
+      scan_reset: "false"
       inter_signal_list:
       [
         {
diff --git a/hw/top_earlgrey/data/top_earlgrey.sv.tpl b/hw/top_earlgrey/data/top_earlgrey.sv.tpl
index 832509d108105..d34c4cd2b768f 100644
--- a/hw/top_earlgrey/data/top_earlgrey.sv.tpl
+++ b/hw/top_earlgrey/data/top_earlgrey.sv.tpl
@@ -81,8 +81,8 @@ module top_${top["name"]} #(
   ${"input " if sig["direction"] == "in" else "output"} ${lib.im_defname(sig)} ${lib.bitarray(sig["width"],1)} ${sig["signame"]},
   % endfor
 % endif
-
-  input               scanmode_i  // 1 for Scan
+  input               scan_rst_ni, // reset used for test mode
+  input               scanmode_i   // 1 for Scan
 );
 
   // JTAG IDCODE for development versions of this code.
@@ -636,7 +636,9 @@ slice = str(alert_idx+w-1) + ":" + str(alert_idx)
     % if m["scan"] == "true":
       .scanmode_i   (scanmode_i),
     % endif
-
+    % if m["scan_reset"] == "true":
+      .scan_rst_ni  (scan_rst_ni),
+    % endif
     % for k, v in m["clock_connections"].items():
       .${k} (${v}),
     % endfor
diff --git a/hw/top_earlgrey/lint/top_earlgrey.waiver b/hw/top_earlgrey/lint/top_earlgrey.waiver
index ebe30db1f8092..2d1890d425b0e 100644
--- a/hw/top_earlgrey/lint/top_earlgrey.waiver
+++ b/hw/top_earlgrey/lint/top_earlgrey.waiver
@@ -5,15 +5,10 @@
 # waiver file for top_earlgrey
 
 # dedicated reset drivers / muxes
-waive -rules RESET_DRIVER -location {top_earlgrey.sv} -msg {sys_rst_n' is driven here, and used as an asynchronous reset 'rst_ni'} \
-      -comment "This is dedicated reset infrastructure, and hence permissible"
-waive -rules RESET_DRIVER -location {top_earlgrey.sv} -msg {'spi_device_rst_n' is driven here, and used as an asynchronous reset 'rst_ni' at spi_device} \
-      -comment "This is dedicated reset infrastructure, and hence permissible"
-waive -rules RESET_DRIVER -location {top_earlgrey.sv} -msg {'spi_device_rst_n' driven in module 'top_earlgrey' by 'sys_rst_n' at top_earlgrey} \
-      -comment "This is dedicated reset infrastructure, and hence permissible"
-waive -rules RESET_DRIVER -location {top_earlgrey.sv} -msg {'sys_rst_n' driven in module 'top_earlgrey' at top_earlgrey} \
-      -comment "This is dedicated reset infrastructure, and hence permissible"
-waive -rules RESET_MUX -location {top_earlgrey.sv} -msg {Asynchronous reset 'sys_rst_n' is driven by a multiplexer here, used as a reset 'rst_ni' at rv_core_ibex} \
+set_reset_drivers prim_clock_mux2 prim_flop_2sync prim_flop
+
+# All leaf resets have a reset multiplex
+waive -rules RESET_MUX -location {top_earlgrey.sv} -regexp {Asynchronous reset .*rstmgr_resets\.rst.* is driven by a multiplexer} \
       -comment "This is dedicated reset infrastructure, and hence permissible"
 
 ## xbar
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index 70b35c1876239..c1f22b7bcb982 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -41,8 +41,8 @@ module top_earlgrey #(
   output logic[padctrl_reg_pkg::NDioPads-1:0]
               [padctrl_reg_pkg::AttrDw-1:0]   dio_attr_o,
 
-
-  input               scanmode_i  // 1 for Scan
+  input               scan_rst_ni, // reset used for test mode
+  input               scanmode_i   // 1 for Scan
 );
 
   // JTAG IDCODE for development versions of this code.
@@ -503,7 +503,6 @@ module top_earlgrey #(
       .intr_rx_break_err_o  (intr_uart_rx_break_err),
       .intr_rx_timeout_o    (intr_uart_rx_timeout),
       .intr_rx_parity_err_o (intr_uart_rx_parity_err),
-
       .clk_i (clkmgr_clocks.clk_io_secure),
       .rst_ni (rstmgr_resets.rst_sys_io_n)
   );
@@ -521,7 +520,6 @@ module top_earlgrey #(
 
       // Interrupt
       .intr_gpio_o (intr_gpio_gpio),
-
       .clk_i (clkmgr_clocks.clk_io_peri),
       .rst_ni (rstmgr_resets.rst_sys_io_n)
   );
@@ -547,7 +545,6 @@ module top_earlgrey #(
       .intr_rxoverflow_o  (intr_spi_device_rxoverflow),
       .intr_txunderflow_o (intr_spi_device_txunderflow),
       .scanmode_i   (scanmode_i),
-
       .clk_i (clkmgr_clocks.clk_io_peri),
       .rst_ni (rstmgr_resets.rst_spi_device_n)
   );
@@ -567,7 +564,6 @@ module top_earlgrey #(
       // Inter-module signals
       .flash_o(flash_ctrl_flash_req),
       .flash_i(flash_ctrl_flash_rsp),
-
       .clk_i (clkmgr_clocks.clk_main_infra),
       .rst_ni (rstmgr_resets.rst_lc_n)
   );
@@ -578,7 +574,6 @@ module top_earlgrey #(
 
       // Interrupt
       .intr_timer_expired_0_0_o (intr_rv_timer_timer_expired_0_0),
-
       .clk_i (clkmgr_clocks.clk_io_timers),
       .rst_ni (rstmgr_resets.rst_sys_io_n)
   );
@@ -586,7 +581,6 @@ module top_earlgrey #(
   aes u_aes (
       .tl_i (tl_aes_d_h2d),
       .tl_o (tl_aes_d_d2h),
-
       .clk_i (clkmgr_clocks.clk_main_aes),
       .rst_ni (rstmgr_resets.rst_sys_n)
   );
@@ -603,7 +597,6 @@ module top_earlgrey #(
       // [0]: msg_push_sha_disabled
       .alert_tx_o  ( alert_tx[0:0] ),
       .alert_rx_i  ( alert_rx[0:0] ),
-
       .clk_i (clkmgr_clocks.clk_main_hmac),
       .rst_ni (rstmgr_resets.rst_sys_n)
   );
@@ -616,7 +609,6 @@ module top_earlgrey #(
       .irq_o      (irq_plic),
       .irq_id_o   (irq_id),
       .msip_o     (msip),
-
       .clk_i (clkmgr_clocks.clk_main_secure),
       .rst_ni (rstmgr_resets.rst_sys_n)
   );
@@ -646,7 +638,6 @@ module top_earlgrey #(
       .dio_out_o,
       .dio_oe_o,
       .dio_in_i,
-
       .clk_i (clkmgr_clocks.clk_main_secure),
       .clk_aon_i (clkmgr_clocks.clk_io_secure),
       .rst_ni (rstmgr_resets.rst_sys_n),
@@ -659,7 +650,6 @@ module top_earlgrey #(
 
       .mio_attr_o,
       .dio_attr_o,
-
       .clk_i (clkmgr_clocks.clk_main_secure),
       .rst_ni (rstmgr_resets.rst_sys_n)
   );
@@ -683,7 +673,6 @@ module top_earlgrey #(
       // escalation outputs
       .esc_rx_i    ( esc_rx   ),
       .esc_tx_o    ( esc_tx   ),
-
       .clk_i (clkmgr_clocks.clk_main_secure),
       .rst_ni (rstmgr_resets.rst_sys_n)
   );
@@ -710,7 +699,6 @@ module top_earlgrey #(
       .pwr_cpu_i(pwrmgr_pwr_cpu),
       .wakeups_i(pwrmgr_wakeups),
       .rstreqs_i('0),
-
       .clk_i (clk_io_i),
       .clk_slow_i (clk_aon_i),
       .rst_ni (rstmgr_resets.rst_por_n),
@@ -728,7 +716,8 @@ module top_earlgrey #(
       .ast_i(rstmgr_pkg::RSTMGR_AST_DEFAULT),
       .cpu_i(rstmgr_cpu),
       .peri_i(rstmgr_pkg::RSTMGR_PERI_DEFAULT),
-
+      .scanmode_i   (scanmode_i),
+      .scan_rst_ni  (scan_rst_ni),
       .clk_i (clk_io_i),
       .clk_aon_i (clk_aon_i),
       .clk_main_i (clk_i),
@@ -747,7 +736,6 @@ module top_earlgrey #(
       .pwr_o(pwrmgr_pwr_clk_rsp),
       .dft_i(clkmgr_pkg::CLK_DFT_DEFAULT),
       .status_i(clkmgr_pkg::CLK_HINT_STATUS_DEFAULT),
-
       .clk_i (clk_io_i),
       .clk_main_i (clk_i),
       .clk_io_i (clk_io_i),
@@ -771,7 +759,6 @@ module top_earlgrey #(
       // escalation signal inputs
       .esc_rx_o    ( esc_rx   ),
       .esc_tx_i    ( esc_tx   ),
-
       .clk_i (clkmgr_clocks.clk_main_secure),
       .rst_ni (rstmgr_resets.rst_sys_n)
   );
@@ -825,7 +812,6 @@ module top_earlgrey #(
       // Inter-module signals
       .usb_ref_val_o(),
       .usb_ref_pulse_o(),
-
       .clk_i (clkmgr_clocks.clk_io_peri),
       .clk_usb_48mhz_i (clkmgr_clocks.clk_usb_peri),
       .rst_ni (rstmgr_resets.rst_sys_io_n),
diff --git a/hw/top_earlgrey/rtl/top_earlgrey_asic.sv b/hw/top_earlgrey/rtl/top_earlgrey_asic.sv
index bad7e2e9de82b..c7974b0a64e29 100644
--- a/hw/top_earlgrey/rtl/top_earlgrey_asic.sv
+++ b/hw/top_earlgrey/rtl/top_earlgrey_asic.sv
@@ -216,6 +216,7 @@ module top_earlgrey_asic (
     .dio_attr_o      ( dio_attr      ),
 
     // DFT signals
+    .scan_rst_ni     ( 1'b1          ),
     .scanmode_i      ( 1'b0          )
   );
 
diff --git a/hw/top_earlgrey/rtl/top_earlgrey_nexysvideo.sv b/hw/top_earlgrey/rtl/top_earlgrey_nexysvideo.sv
index 3bc70e08afbc9..879273abc71b1 100644
--- a/hw/top_earlgrey/rtl/top_earlgrey_nexysvideo.sv
+++ b/hw/top_earlgrey/rtl/top_earlgrey_nexysvideo.sv
@@ -238,6 +238,7 @@ module top_earlgrey_nexysvideo #(
     .dio_attr_o      ( dio_attr      ),
 
     // DFT signals
+    .scan_rst_ni     ( 1'b1          ),
     .scanmode_i      ( 1'b0          )
   );
 
diff --git a/hw/top_earlgrey/rtl/top_earlgrey_verilator.sv b/hw/top_earlgrey/rtl/top_earlgrey_verilator.sv
index 8b29856ba75f5..37ee6b0498acd 100644
--- a/hw/top_earlgrey/rtl/top_earlgrey_verilator.sv
+++ b/hw/top_earlgrey/rtl/top_earlgrey_verilator.sv
@@ -101,6 +101,8 @@ module top_earlgrey_verilator (
     .mio_attr_o                 ( ),
     .dio_attr_o                 ( ),
 
+    // DFT signals
+    .scan_rst_ni                (1'b1),
     .scanmode_i                 (1'b0)
   );
 
diff --git a/util/reggen/validate.py b/util/reggen/validate.py
index 7cf4a3f159097..63f04357c68cf 100644
--- a/util/reggen/validate.py
+++ b/util/reggen/validate.py
@@ -316,6 +316,7 @@ def bitmask(bfield):
     'regwidth': ['d', "width of registers in bits (default 32)"],
     'param_list': ['lp', "list of parameters of the IP"],
     'scan': ['pb', 'Indicates the module have `scanmode_i`'],
+    'scan_reset': ['pb', 'Indicates the module have `test_rst_ni`'],
     'SPDX-License-Identifier': [
         's', "License ientifier (if using pure json) "
         "Only use this if unable to put this "
diff --git a/util/topgen/merge.py b/util/topgen/merge.py
index b50017499b186..e1b48ecabdf91 100644
--- a/util/topgen/merge.py
+++ b/util/topgen/merge.py
@@ -125,6 +125,12 @@ def amend_ip(top, ip):
         else:
             ip_module["scan"] = "false"
 
+        # scan_reset
+        if "scan_reset" in ip:
+            ip_module["scan_reset"] = ip["scan_reset"]
+        else:
+            ip_module["scan_reset"] = "false"
+
         # inter-module
         if "inter_signal_list" in ip:
             ip_module["inter_signal_list"] = ip["inter_signal_list"]

PATCH_EOF
