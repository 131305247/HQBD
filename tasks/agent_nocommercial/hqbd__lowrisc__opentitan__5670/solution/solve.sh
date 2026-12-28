#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rstmgr/data/rstmgr.sv.tpl b/hw/ip/rstmgr/data/rstmgr.sv.tpl
index 204a135901369..1dde9639a34b3 100644
--- a/hw/ip/rstmgr/data/rstmgr.sv.tpl
+++ b/hw/ip/rstmgr/data/rstmgr.sv.tpl
@@ -50,13 +50,13 @@ module rstmgr import rstmgr_pkg::*; (
   // The por is at first stretched and synced on clk_aon
   // The rst_ni and pok_i input will be changed once AST is integrated
   logic [PowerDomains-1:0] rst_por_aon_n;
-  lc_ctrl_pkg::lc_tx_t [1:0] por_aon_scanmode;
 
   for (genvar i = 0; i < PowerDomains; i++) begin : gen_rst_por_aon
     if (i == DomainAonSel) begin : gen_rst_por_aon_normal
 
+      lc_ctrl_pkg::lc_tx_t por_aon_scanmode;
       prim_lc_sync #(
-        .NumCopies(2),
+        .NumCopies(1),
         .AsyncOn(0)
       ) u_por_scanmode_sync (
         .clk_i(1'b0),  // unused clock
@@ -69,22 +69,14 @@ module rstmgr import rstmgr_pkg::*; (
         .clk_i(clk_aon_i),
         .rst_ni, // this is the only use of rst_ni in this module
         .scan_rst_ni,
-        .scanmode_i(por_aon_scanmode[0] == lc_ctrl_pkg::On),
+        .scanmode_i(por_aon_scanmode == lc_ctrl_pkg::On),
         .rst_no(rst_por_aon_n[i])
       );
-
-      prim_clock_mux2 #(
-        .NoFpgaBufG(1'b1)
-      ) u_rst_por_aon_n_mux (
-        .clk0_i(rst_por_aon_n[i]),
-        .clk1_i(scan_rst_ni),
-        .sel_i(por_aon_scanmode[1] == lc_ctrl_pkg::On),
-        .clk_o(resets_o.rst_por_aon_n[i])
-      );
     end else begin : gen_rst_por_aon_tieoff
       assign rst_por_aon_n[i] = 1'b0;
-      assign resets_o.rst_por_aon_n[i] = rst_por_aon_n[i];
     end
+
+    assign resets_o.rst_por_aon_n[i] = rst_por_aon_n[i];
   end
 
 
@@ -142,10 +134,22 @@ module rstmgr import rstmgr_pkg::*; (
   logic [PowerDomains-1:0] rst_lc_src_n;
   logic [PowerDomains-1:0] rst_sys_src_n;
 
+  lc_ctrl_pkg::lc_tx_t rst_ctrl_scanmode;
+  prim_lc_sync #(
+    .NumCopies(1),
+    .AsyncOn(0)
+  ) u_ctrl_scanmode_sync (
+    .clk_i(1'b0),  // unused clock
+    .rst_ni(1'b1), // unused reset
+    .lc_en_i(scanmode_i),
+    .lc_en_o(rst_ctrl_scanmode)
+  );
 
   // lc reset sources
   rstmgr_ctrl u_lc_src (
     .clk_i,
+    .scanmode_i(rst_ctrl_scanmode == lc_ctrl_pkg::On),
+    .scan_rst_ni,
     .rst_ni(local_rst_n),
     .rst_req_i(pwr_i.rst_lc_req),
     .rst_parent_ni({PowerDomains{1'b1}}),
@@ -155,6 +159,8 @@ module rstmgr import rstmgr_pkg::*; (
   // sys reset sources
   rstmgr_ctrl u_sys_src (
     .clk_i,
+    .scanmode_i(rst_ctrl_scanmode == lc_ctrl_pkg::On),
+    .scan_rst_ni,
     .rst_ni(local_rst_n),
     .rst_req_i(pwr_i.rst_sys_req | {PowerDomains{ndm_req_valid}}),
     .rst_parent_ni(rst_lc_src_n),
diff --git a/hw/ip/rstmgr/lint/rstmgr.waiver b/hw/ip/rstmgr/lint/rstmgr.waiver
index 92b87c6f2a5b4..a33409254fc5f 100644
--- a/hw/ip/rstmgr/lint/rstmgr.waiver
+++ b/hw/ip/rstmgr/lint/rstmgr.waiver
@@ -6,4 +6,4 @@
 
 # dedicated reset drivers / muxes
 set_reset_drivers prim_clock_mux2 prim_flop_2sync prim_flop
-set_clock_drivers prim_clock_buf
\ No newline at end of file
+set_clock_drivers prim_clock_buf
diff --git a/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv b/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
index a62256f8d2cd5..27e2bee7adf5a 100644
--- a/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
+++ b/hw/ip/rstmgr/rtl/rstmgr_ctrl.sv
@@ -15,11 +15,13 @@ module rstmgr_ctrl
   input rst_ni,
   input [PowerDomains-1:0] rst_req_i,
   input [PowerDomains-1:0] rst_parent_ni, // parent reset
-  output logic [PowerDomains-1:0] rst_no
+  output logic [PowerDomains-1:0] rst_no,
+  input scanmode_i,
+  input scan_rst_ni
 );
 
   // the always on root reset
-  logic rst_aon_nq;
+  logic rst_aon_n;
 
   // the remaining resets
   logic [OffDomains-1:0] rst_pd_nd, rst_pd_nq;
@@ -42,7 +44,16 @@ module rstmgr_ctrl
     .clk_i,
     .rst_ni,
     .d_i(~rst_req_i[DomainAonSel] & rst_parent_synced[DomainAonSel]),
-    .q_o(rst_aon_nq)
+    .q_o(rst_aon_n)
+  );
+
+  prim_clock_mux2 #(
+    .NoFpgaBufG(1'b1)
+  ) u_rst_aon_mux (
+    .clk0_i(rst_aon_n),
+    .clk1_i(scan_rst_ni),
+    .sel_i(scanmode_i),
+    .clk_o(rst_no[DomainAonSel])
   );
 
   // the non-always-on domains
@@ -51,13 +62,23 @@ module rstmgr_ctrl
   assign rst_pd_nd = ~rst_req_i[Domain0Sel +: OffDomains] &
                      rst_parent_synced[Domain0Sel +: OffDomains];
 
-  prim_flop u_pd_rst (
-    .clk_i,
-    .rst_ni(rst_aon_nq),
-    .d_i(rst_pd_nd),
-    .q_o(rst_pd_nq)
-  );
+  localparam int DomainPdStartIdx = DomainAonSel + 1;
+  for(genvar i = 0; i < OffDomains; i++) begin : gen_rst_pd_n
+    prim_flop u_pd_rst (
+      .clk_i,
+      .rst_ni(rst_aon_n),
+      .d_i(rst_pd_nd[i]),
+      .q_o(rst_pd_nq[i])
+    );
 
-  assign rst_no = {rst_pd_nq, rst_aon_nq};
+    prim_clock_mux2 #(
+      .NoFpgaBufG(1'b1)
+    ) u_rst_pd_mux (
+      .clk0_i(rst_pd_nq[i]),
+      .clk1_i(scan_rst_ni),
+      .sel_i(scanmode_i),
+      .clk_o(rst_no[DomainPdStartIdx + i])
+    );
+  end
 
 endmodule // rstmgr_ctrl
diff --git a/hw/ip/rstmgr/rtl/rstmgr_por.sv b/hw/ip/rstmgr/rtl/rstmgr_por.sv
index 01eaa97ad8205..ad4f070d998d0 100644
--- a/hw/ip/rstmgr/rtl/rstmgr_por.sv
+++ b/hw/ip/rstmgr/rtl/rstmgr_por.sv
@@ -19,7 +19,7 @@ module rstmgr_por #(
 );
   localparam int CtrWidth = $clog2(StretchCount+1);
 
-  logic rst_root_n;
+  logic rst_root_n_pre_mux, rst_root_n;
   logic [FilterStages-1:0] rst_filter_n;
   logic rst_stable;
   logic rst_clean_n;
@@ -34,7 +34,16 @@ module rstmgr_por #(
     .clk_i(clk_i),
     .rst_ni(rst_ni),
     .d_i(1'b1),
-    .q_o(rst_root_n)
+    .q_o(rst_root_n_pre_mux)
+  );
+
+  prim_clock_mux2 #(
+    .NoFpgaBufG(1'b1)
+  ) u_rst_root_mux (
+    .clk0_i(rst_root_n_pre_mux),
+    .clk1_i(scan_rst_ni),
+    .sel_i(scanmode_i),
+    .clk_o(rst_root_n)
   );
 
   // filter the POR
@@ -87,6 +96,13 @@ module rstmgr_por #(
     .q_o(rst_nq)
   );
 
-  assign rst_no = rst_nq;
+  prim_clock_mux2 #(
+    .NoFpgaBufG(1'b1)
+  ) u_rst_out_mux (
+    .clk0_i(rst_nq),
+    .clk1_i(scan_rst_ni),
+    .sel_i(scanmode_i),
+    .clk_o(rst_no)
+  );
 
 endmodule // rstmgr_por
diff --git a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
index 585fcc6a3e348..a679352d3d4d7 100644
--- a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
+++ b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
@@ -57,13 +57,13 @@ module rstmgr import rstmgr_pkg::*; (
   // The por is at first stretched and synced on clk_aon
   // The rst_ni and pok_i input will be changed once AST is integrated
   logic [PowerDomains-1:0] rst_por_aon_n;
-  lc_ctrl_pkg::lc_tx_t [1:0] por_aon_scanmode;
 
   for (genvar i = 0; i < PowerDomains; i++) begin : gen_rst_por_aon
     if (i == DomainAonSel) begin : gen_rst_por_aon_normal
 
+      lc_ctrl_pkg::lc_tx_t por_aon_scanmode;
       prim_lc_sync #(
-        .NumCopies(2),
+        .NumCopies(1),
         .AsyncOn(0)
       ) u_por_scanmode_sync (
         .clk_i(1'b0),  // unused clock
@@ -76,22 +76,14 @@ module rstmgr import rstmgr_pkg::*; (
         .clk_i(clk_aon_i),
         .rst_ni, // this is the only use of rst_ni in this module
         .scan_rst_ni,
-        .scanmode_i(por_aon_scanmode[0] == lc_ctrl_pkg::On),
+        .scanmode_i(por_aon_scanmode == lc_ctrl_pkg::On),
         .rst_no(rst_por_aon_n[i])
       );
-
-      prim_clock_mux2 #(
-        .NoFpgaBufG(1'b1)
-      ) u_rst_por_aon_n_mux (
-        .clk0_i(rst_por_aon_n[i]),
-        .clk1_i(scan_rst_ni),
-        .sel_i(por_aon_scanmode[1] == lc_ctrl_pkg::On),
-        .clk_o(resets_o.rst_por_aon_n[i])
-      );
     end else begin : gen_rst_por_aon_tieoff
       assign rst_por_aon_n[i] = 1'b0;
-      assign resets_o.rst_por_aon_n[i] = rst_por_aon_n[i];
     end
+
+    assign resets_o.rst_por_aon_n[i] = rst_por_aon_n[i];
   end
 
 
@@ -149,10 +141,22 @@ module rstmgr import rstmgr_pkg::*; (
   logic [PowerDomains-1:0] rst_lc_src_n;
   logic [PowerDomains-1:0] rst_sys_src_n;
 
+  lc_ctrl_pkg::lc_tx_t rst_ctrl_scanmode;
+  prim_lc_sync #(
+    .NumCopies(1),
+    .AsyncOn(0)
+  ) u_ctrl_scanmode_sync (
+    .clk_i(1'b0),  // unused clock
+    .rst_ni(1'b1), // unused reset
+    .lc_en_i(scanmode_i),
+    .lc_en_o(rst_ctrl_scanmode)
+  );
 
   // lc reset sources
   rstmgr_ctrl u_lc_src (
     .clk_i,
+    .scanmode_i(rst_ctrl_scanmode == lc_ctrl_pkg::On),
+    .scan_rst_ni,
     .rst_ni(local_rst_n),
     .rst_req_i(pwr_i.rst_lc_req),
     .rst_parent_ni({PowerDomains{1'b1}}),
@@ -162,6 +166,8 @@ module rstmgr import rstmgr_pkg::*; (
   // sys reset sources
   rstmgr_ctrl u_sys_src (
     .clk_i,
+    .scanmode_i(rst_ctrl_scanmode == lc_ctrl_pkg::On),
+    .scan_rst_ni,
     .rst_ni(local_rst_n),
     .rst_req_i(pwr_i.rst_sys_req | {PowerDomains{ndm_req_valid}}),
     .rst_parent_ni(rst_lc_src_n),
diff --git a/hw/top_earlgrey/lint/top_earlgrey.waiver b/hw/top_earlgrey/lint/top_earlgrey.waiver
index 96176d33fb803..cdb1655811e6a 100644
--- a/hw/top_earlgrey/lint/top_earlgrey.waiver
+++ b/hw/top_earlgrey/lint/top_earlgrey.waiver
@@ -12,6 +12,12 @@ set_clock_drivers prim_clock_buf prim_clock_mux2
 waive -rules RESET_MUX -location {top_earlgrey.sv} -regexp {Asynchronous reset .*rstmgr_aon_resets\.rst.* is driven by a multiplexer} \
       -comment "This is dedicated reset infrastructure, and hence permissible"
 
+waive -rules RESET_MUX -location {rstmgr.sv rstmgr_por.sv rstmgr_ctrl.sv} -regexp {Asynchronous reset '(resets_o\.)?rst_[A-Za-z_0-9]+_n(\[[0-9:]+\])?' is driven by a multiplexer} \
+      -comment "This is dedicated reset infrastructure, and hence permissible"
+
+waive -rules RESET_MUX -location {rstmgr.sv} -regexp {Asynchronous reset 'scan_rst_ni' reaches a multiplexer} \
+      -comment "This is dedicated reset infrastructure, and hence permissible"
+
 waive -rules CLOCK_MUX -location {clkmgr.sv top_earlgrey.sv} -regexp {.*clk_io_div.* is driven by a multiplexer here} \
       -comment "Divided clocks go through prim_clock_div, which use muxes for scan bypass and clock step down"
 

PATCH_EOF
