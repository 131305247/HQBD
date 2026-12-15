#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rstmgr/data/rstmgr.sv.tpl b/hw/ip/rstmgr/data/rstmgr.sv.tpl
index be6b09f034721..1c8855d79c0a5 100644
--- a/hw/ip/rstmgr/data/rstmgr.sv.tpl
+++ b/hw/ip/rstmgr/data/rstmgr.sv.tpl
@@ -86,8 +86,8 @@ module rstmgr
         .NumCopies(1),
         .AsyncOn(0)
       ) u_por_scanmode_sync (
-        .clk_i(1'b0),  // unused clock
-        .rst_ni(1'b1), // unused reset
+        .clk_i,
+        .rst_ni,
         .mubi_i(scanmode_i),
         .mubi_o(por_scanmode)
       );
@@ -256,8 +256,8 @@ module rstmgr
     .NumCopies(1),
     .AsyncOn(0)
   ) u_ctrl_scanmode_sync (
-    .clk_i(1'b0),  // unused clock
-    .rst_ni(1'b1), // unused reset
+    .clk_i,
+    .rst_ni,
     .mubi_i(scanmode_i),
     .mubi_o(rst_ctrl_scanmode)
   );
@@ -267,9 +267,8 @@ module rstmgr
     .clk_i,
     .scanmode_i(prim_mubi_pkg::mubi4_test_true_strict(rst_ctrl_scanmode[0])),
     .scan_rst_ni,
-    .rst_ni,
     .rst_req_i(pwr_i.rst_lc_req),
-    .rst_parent_ni({PowerDomains{1'b1}}),
+    .rst_parent_ni(rst_por_aon_n),
     .rst_no(rst_lc_src_n)
   );
 
@@ -278,7 +277,6 @@ module rstmgr
     .clk_i,
     .scanmode_i(prim_mubi_pkg::mubi4_test_true_strict(rst_ctrl_scanmode[0])),
     .scan_rst_ni,
-    .rst_ni,
     .rst_req_i(pwr_i.rst_sys_req | {PowerDomains{ndm_req_valid}}),
     .rst_parent_ni(rst_lc_src_n),
     .rst_no(rst_sys_src_n)
@@ -323,8 +321,8 @@ module rstmgr
     .NumCopies(${len(leaf_rsts)}),
     .AsyncOn(0)
     ) u_leaf_rst_scanmode_sync  (
-    .clk_i(1'b0),  // unused clock
-    .rst_ni(1'b1), // unused reset
+    .clk_i,
+    .rst_ni,
     .mubi_i(scanmode_i),
     .mubi_o(leaf_rst_scanmode)
  );
diff --git a/hw/ip/rstmgr/dv/sva/rstmgr_cascading_sva_if.sv b/hw/ip/rstmgr/dv/sva/rstmgr_cascading_sva_if.sv
index 251f11762af21..b72473d14bf3b 100644
--- a/hw/ip/rstmgr/dv/sva/rstmgr_cascading_sva_if.sv
+++ b/hw/ip/rstmgr/dv/sva/rstmgr_cascading_sva_if.sv
@@ -132,16 +132,16 @@ interface rstmgr_cascading_sva_if (
   `CASCADED_ASSERTS(CascadeEffAonToRstPorIoDiv4, effective_aon_rst_n[0],
                     resets_o.rst_por_io_div4_n[0], SyncCycles, clk_io_div4_i)
 
-  // The internal reset is triggered by one of the generated reset outputs.
-  logic [rstmgr_pkg::PowerDomains-1:0] local_rst_n;
+  // The internal reset is triggered by one of synchronized por.
+  logic [rstmgr_pkg::PowerDomains-1:0] por_rst_n;
   always_comb
-    local_rst_n = {rstmgr_pkg::PowerDomains{resets_o.rst_por_io_div4_n[rstmgr_pkg::DomainAonSel]}};
+    por_rst_n = resets_o.rst_por_aon_n;
 
   logic [rstmgr_pkg::PowerDomains-1:0] local_rst_or_lc_req_n;
-  always_comb local_rst_or_lc_req_n = local_rst_n & ~rst_lc_req;
+  always_comb local_rst_or_lc_req_n = por_rst_n & ~rst_lc_req;
 
   logic [rstmgr_pkg::PowerDomains-1:0] lc_rst_or_sys_req_n;
-  always_comb lc_rst_or_sys_req_n = rst_lc_src_n & ~rst_sys_req;
+  always_comb lc_rst_or_sys_req_n = por_rst_n & ~rst_sys_req;
 
   for (genvar pd = 0; pd < rstmgr_pkg::PowerDomains; ++pd) begin : g_power_domains
     // The root lc reset is triggered either by the internal reset, or by the pwr_i.rst_lc_req
diff --git a/hw/ip/rstmgr/lint/rstmgr.waiver b/hw/ip/rstmgr/lint/rstmgr.waiver
index f46ee081ef791..7712b5ce1f0ab 100644
--- a/hw/ip/rstmgr/lint/rstmgr.waiver
+++ b/hw/ip/rstmgr/lint/rstmgr.waiver
@@ -10,3 +10,13 @@ set_clock_drivers prim_clock_buf
 
 waive -rules TERMINAL_STATE -location {rstmgr_cnsty_chk.sv} -regexp {Terminal state 'Error' is detected} \
       -comment "Intentional terminal state"
+
+# All leaf resets have a reset multiplexer for scan reset
+waive -rules RESET_MUX -location {rstmgr.sv rstmgr_por.sv rstmgr_ctrl.sv} -regexp {Asynchronous reset '(resets_o\.)?rst_[A-Za-z_0-9]+_n(\[[0-9:]+\])?' is driven by a multiplexer} \
+      -comment "This is dedicated reset infrastructure, and hence permissible"
+
+waive -rules RESET_USE -location {rstmgr.sv} -regexp {'rst_n\[1\]' is connected to 'rstmgr_ctrl' port 'rst_ni*} \
+      -comment "Parent Non always on resets are combined with the always on reset first before being used as resets"
+
+waive -rules RESET_USE -location {rstmgr.sv} -regexp {rst_lc_src_n.* is connected to 'rstmgr_ctrl' port 'rst_parent_ni.*} \
+      -comment "Parent resets are used synchronously instead of directly as async resets"
\ No newline at end of file
diff --git a/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv b/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
index 7b7fc42d86195..77fdbb79e998c 100644
--- a/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
+++ b/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
@@ -12,7 +12,6 @@ module rstmgr_ctrl
   import rstmgr_reg_pkg::*;
 (
   input clk_i,
-  input rst_ni,
   input [PowerDomains-1:0] rst_req_i,
   input [PowerDomains-1:0] rst_parent_ni, // parent reset
   output logic [PowerDomains-1:0] rst_no,
@@ -26,24 +25,14 @@ module rstmgr_ctrl
   // the remaining resets
   logic [OffDomains-1:0] rst_pd_nd, rst_pd_nq;
 
-  // Parent resets may assert asynchronously, so we need to sync before using it as part
-  // of the control path
-  logic [PowerDomains-1:0] rst_parent_synced;
+  // always on handling
   prim_flop_2sync #(
-    .Width(PowerDomains),
+    .Width(1),
     .ResetValue('0)
-  ) u_lc (
-    .clk_i(clk_i),
-    .rst_ni(rst_ni),
-    .d_i(rst_parent_ni),
-    .q_o(rst_parent_synced)
-  );
-
-  // always on handling
-  prim_flop u_aon_rst (
+  ) u_aon_rst (
     .clk_i,
-    .rst_ni,
-    .d_i(~rst_req_i[DomainAonSel] & rst_parent_synced[DomainAonSel]),
+    .rst_ni(rst_parent_ni[DomainAonSel]),
+    .d_i(~rst_req_i[DomainAonSel]),
     .q_o(rst_aon_n_premux)
   );
 
@@ -60,14 +49,17 @@ module rstmgr_ctrl
   // the non-always-on domains
   // These reset whenever the always on domain reset, to ensure power definition consistency.
   // By extension, they also reset whenever the root (rst_ni) resets
-  assign rst_pd_nd = ~rst_req_i[Domain0Sel +: OffDomains] &
-                     rst_parent_synced[Domain0Sel +: OffDomains];
+  assign rst_pd_nd = ~rst_req_i[Domain0Sel +: OffDomains];
 
   localparam int DomainPdStartIdx = DomainAonSel + 1;
   for(genvar i = 0; i < OffDomains; i++) begin : gen_rst_pd_n
-    prim_flop u_pd_rst (
+    prim_flop_2sync #(
+      .Width(1),
+      .ResetValue('0)
+    ) u_pd_rst (
       .clk_i,
-      .rst_ni(rst_aon_n),
+      // when the always on portion resets, always reset the non-always-on portion as well.
+      .rst_ni(rst_aon_n & rst_parent_ni[DomainPdStartIdx + i]),
       .d_i(rst_pd_nd[i]),
       .q_o(rst_pd_nq[i])
     );
diff --git a/hw/top_earlgrey/data/top_earlgrey.hjson b/hw/top_earlgrey/data/top_earlgrey.hjson
index e28cbffeca48a..59f35973a1ed2 100644
--- a/hw/top_earlgrey/data/top_earlgrey.hjson
+++ b/hw/top_earlgrey/data/top_earlgrey.hjson
@@ -370,7 +370,7 @@
       clock_srcs: {clk_i: "io_div4", clk_aon_i: "aon", clk_main_i: "main", clk_io_i: "io", clk_usb_i: "usb",
                    clk_io_div2_i: "io_div2", clk_io_div4_i: "io_div4"},
       clock_group: "powerup",
-      reset_connections: {rst_ni: "por_io_div4"},
+      reset_connections: {rst_ni: "por_io_div4"}
       domain: ["Aon"],
       base_addr: "0x40410000",
       attr: "templated",
diff --git a/hw/top_earlgrey/ip/rstmgr/lint/rstmgr.waiver b/hw/top_earlgrey/ip/rstmgr/lint/rstmgr.waiver
index 8dab8e8e413c9..9b8c1c829df98 100644
--- a/hw/top_earlgrey/ip/rstmgr/lint/rstmgr.waiver
+++ b/hw/top_earlgrey/ip/rstmgr/lint/rstmgr.waiver
@@ -5,3 +5,11 @@
 # waiver file for rstmgr
 
 set_reset_drivers prim_clock_mux2 prim_flop prim_flop_2sync
+
+# All leaf resets have a reset multiplexer for scan reset
+waive -rules RESET_MUX -location {rstmgr.sv} -regexp {Asynchronous reset .*resets_o.* is driven by a multiplexer} \
+      -comment "This is dedicated reset infrastructure, thus permissible"
+
+# All leaf resets have a reset multiplexer for scan reset
+waive -rules RESET_MUX -location {rstmgr.sv} -regexp {Asynchronous reset .*resets_o.* is driven by a multiplexer} \
+      -comment "This is dedicated reset infrastructure, thus permissible"
\ No newline at end of file
diff --git a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
index c97f260b70ffb..d850608035fbb 100644
--- a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
+++ b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
@@ -89,8 +89,8 @@ module rstmgr
         .NumCopies(1),
         .AsyncOn(0)
       ) u_por_scanmode_sync (
-        .clk_i(1'b0),  // unused clock
-        .rst_ni(1'b1), // unused reset
+        .clk_i,
+        .rst_ni,
         .mubi_i(scanmode_i),
         .mubi_o(por_scanmode)
       );
@@ -259,8 +259,8 @@ module rstmgr
     .NumCopies(1),
     .AsyncOn(0)
   ) u_ctrl_scanmode_sync (
-    .clk_i(1'b0),  // unused clock
-    .rst_ni(1'b1), // unused reset
+    .clk_i,
+    .rst_ni,
     .mubi_i(scanmode_i),
     .mubi_o(rst_ctrl_scanmode)
   );
@@ -270,9 +270,8 @@ module rstmgr
     .clk_i,
     .scanmode_i(prim_mubi_pkg::mubi4_test_true_strict(rst_ctrl_scanmode[0])),
     .scan_rst_ni,
-    .rst_ni,
     .rst_req_i(pwr_i.rst_lc_req),
-    .rst_parent_ni({PowerDomains{1'b1}}),
+    .rst_parent_ni(rst_por_aon_n),
     .rst_no(rst_lc_src_n)
   );
 
@@ -281,7 +280,6 @@ module rstmgr
     .clk_i,
     .scanmode_i(prim_mubi_pkg::mubi4_test_true_strict(rst_ctrl_scanmode[0])),
     .scan_rst_ni,
-    .rst_ni,
     .rst_req_i(pwr_i.rst_sys_req | {PowerDomains{ndm_req_valid}}),
     .rst_parent_ni(rst_lc_src_n),
     .rst_no(rst_sys_src_n)
@@ -326,8 +324,8 @@ module rstmgr
     .NumCopies(19),
     .AsyncOn(0)
     ) u_leaf_rst_scanmode_sync  (
-    .clk_i(1'b0),  // unused clock
-    .rst_ni(1'b1), // unused reset
+    .clk_i,
+    .rst_ni,
     .mubi_i(scanmode_i),
     .mubi_o(leaf_rst_scanmode)
  );

PATCH_EOF
