#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
index ea88fd2b6e5ee..5702f02ca9204 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
@@ -1115,7 +1115,6 @@ module flash_ctrl
   // flash phy module
   //////////////////////////////////////
   logic flash_host_req;
-  mubi4_t flash_host_instr_type;
   logic flash_host_req_rdy;
   logic flash_host_req_done;
   logic flash_host_rderr;
@@ -1139,7 +1138,7 @@ module flash_ctrl
     .tl_o        (mem_tl_o),
     .en_ifetch_i (flash_exec_en),
     .req_o       (flash_host_req),
-    .req_type_o  (flash_host_instr_type),
+    .req_type_o  (),
     .gnt_i       (flash_host_req_rdy),
     .we_o        (),
     .addr_o      (flash_host_addr),
@@ -1156,7 +1155,6 @@ module flash_ctrl
     .rst_ni,
     .host_req_i        (flash_host_req),
     .host_intg_err_i   (flash_host_intg_err),
-    .host_instr_type_i (flash_host_instr_type),
     .host_addr_i       (flash_host_addr),
     .host_req_rdy_o    (flash_host_req_rdy),
     .host_req_done_o   (flash_host_req_done),
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
index 71a87eafd69ef..1c142da52e3a4 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
@@ -1116,7 +1116,6 @@ module flash_ctrl
   // flash phy module
   //////////////////////////////////////
   logic flash_host_req;
-  mubi4_t flash_host_instr_type;
   logic flash_host_req_rdy;
   logic flash_host_req_done;
   logic flash_host_rderr;
@@ -1140,7 +1139,7 @@ module flash_ctrl
     .tl_o        (mem_tl_o),
     .en_ifetch_i (flash_exec_en),
     .req_o       (flash_host_req),
-    .req_type_o  (flash_host_instr_type),
+    .req_type_o  (),
     .gnt_i       (flash_host_req_rdy),
     .we_o        (),
     .addr_o      (flash_host_addr),
@@ -1157,7 +1156,6 @@ module flash_ctrl
     .rst_ni,
     .host_req_i        (flash_host_req),
     .host_intg_err_i   (flash_host_intg_err),
-    .host_instr_type_i (flash_host_instr_type),
     .host_addr_i       (flash_host_addr),
     .host_req_rdy_o    (flash_host_req_rdy),
     .host_req_done_o   (flash_host_req_done),
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy.sv b/hw/ip/flash_ctrl/rtl/flash_phy.sv
index 05b1542dab3f4..07111c8bbcca5 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy.sv
@@ -19,7 +19,6 @@ module flash_phy
   input rst_ni,
   input host_req_i,
   input host_intg_err_i,
-  input mubi4_t host_instr_type_i,
   input [BusAddrW-1:0] host_addr_i,
   output logic host_req_rdy_o,
   output logic host_req_done_o,
@@ -224,7 +223,6 @@ module flash_phy
       // host request must be suppressed if response fifo cannot hold more
       // otherwise the flash_phy_core and flash_phy will get out of sync
       .host_req_i(host_req),
-      .host_instr_type_i,
       .host_scramble_en_i(host_scramble_en),
       .host_ecc_en_i(host_ecc_en),
       .host_addr_i(host_addr_i[0 +: BusBankAddrW]),
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_core.sv b/hw/ip/flash_ctrl/rtl/flash_phy_core.sv
index bff40784b838b..4c334f13d03e9 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_core.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_core.sv
@@ -18,7 +18,6 @@ module flash_phy_core
   input                              rst_ni,
   input                              intg_err_i,
   input                              host_req_i,   // host request - read only
-  input mubi4_t                      host_instr_type_i,
   input                              host_scramble_en_i,
   input                              host_ecc_en_i,
   input [BusBankAddrW-1:0]           host_addr_i,
@@ -73,9 +72,6 @@ module flash_phy_core
   // request signals to flash macro
   logic [PhyOps-1:0] reqs;
 
-  // the type of transaction to flash macro
-  mubi4_t muxed_instr_type;
-
   // host select for address
   logic host_sel;
 
@@ -250,7 +246,6 @@ module flash_phy_core
   end // always_comb
 
   // transactions coming from flash controller are always data type
-  assign muxed_instr_type = host_sel ? host_instr_type_i : prim_mubi_pkg::MuBi4False;
   assign muxed_addr = host_sel ? host_addr_i : addr_i;
   assign muxed_part = host_sel ? flash_ctrl_pkg::FlashPartData : part_i;
   assign muxed_scramble_en = host_sel ? host_scramble_en_i : scramble_en_i;
@@ -276,7 +271,6 @@ module flash_phy_core
     .rst_ni,
     .buf_en_i(rd_buf_en_i),
     .req_i(reqs[PhyRead]),
-    .instr_type_i(muxed_instr_type),
     .descramble_i(muxed_scramble_en),
     .ecc_i(muxed_ecc_en),
     .prog_i(reqs[PhyProg]),
@@ -358,14 +352,17 @@ module flash_phy_core
 
   logic flash_pg_erase_req;
   logic flash_bk_erase_req;
+  logic erase_suspend_req;
   flash_phy_erase u_erase (
     .clk_i,
     .rst_ni,
     .pg_erase_req_i(reqs[PhyPgErase]),
     .bk_erase_req_i(reqs[PhyBkErase]),
+    .suspend_req_i(erase_suspend_req_i),
     .ack_o(erase_ack),
     .pg_erase_req_o(flash_pg_erase_req),
     .bk_erase_req_o(flash_bk_erase_req),
+    .suspend_req_o(erase_suspend_req),
     .ack_i(ack),
     .done_i(done)
   );
@@ -414,7 +411,7 @@ module flash_phy_core
     prog_type: prog_type_i,
     pg_erase_req: flash_pg_erase_req,
     bk_erase_req: flash_bk_erase_req,
-    erase_suspend_req: erase_suspend_req_i,
+    erase_suspend_req: erase_suspend_req,
     // high endurance enable does not cause changes to
     // transaction protocol and is forwarded directly to the wrapper
     he: he_en_i,
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_erase.sv b/hw/ip/flash_ctrl/rtl/flash_phy_erase.sv
index e715b5004fa5d..a2f3da3109fe7 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_erase.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_erase.sv
@@ -13,23 +13,27 @@ module flash_phy_erase import flash_phy_pkg::*; (
   // interface with controller
   input pg_erase_req_i,
   input bk_erase_req_i,
+  input suspend_req_i,
   output logic ack_o,
 
   // interface with flash
   output logic pg_erase_req_o,
   output logic bk_erase_req_o,
+  output logic suspend_req_o,
   input ack_i,
   input done_i
 );
 
-  typedef enum logic {
+  typedef enum logic [1:0] {
     StEraseIdle,
-    StEraseBusy
+    StEraseBusy,
+    StEraseSuspend
   } erase_state_e;
 
   erase_state_e state_d, state_q;
 
   logic req_valid;
+  logic suspend_valid;
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
@@ -41,6 +45,7 @@ module flash_phy_erase import flash_phy_pkg::*; (
 
   always_comb begin
     req_valid = 1'b0;
+    suspend_valid = 1'b0;
     ack_o = 1'b0;
     state_d = state_q;
 
@@ -54,6 +59,17 @@ module flash_phy_erase import flash_phy_pkg::*; (
       end
 
       StEraseBusy: begin
+        suspend_valid = '1;
+
+        if (suspend_req_i && ack_i) begin
+          state_d = StEraseSuspend;
+        end else if (done_i) begin
+          ack_o = 1'b1;
+          state_d = StEraseIdle;
+        end
+      end
+
+      StEraseSuspend: begin
         if (done_i) begin
           ack_o = 1'b1;
           state_d = StEraseIdle;
@@ -66,5 +82,6 @@ module flash_phy_erase import flash_phy_pkg::*; (
 
   assign pg_erase_req_o = pg_erase_req_i & req_valid;
   assign bk_erase_req_o = bk_erase_req_i & req_valid;
+  assign suspend_req_o = suspend_req_i & suspend_valid;
 
 endmodule
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv b/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv
index 95665daa9c4aa..8a1cb2ddee4ff 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_pkg.sv
@@ -79,7 +79,6 @@ package flash_phy_pkg;
     logic [BankAddrW-1:0] addr;
     logic descramble;
     logic ecc;
-    prim_mubi_pkg::mubi4_t instr_type;
   } rd_attr_t;
 
   // Flash Operations Supported
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv b/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
index 7ef6abce09a16..5bed40d0cb059 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy_rd.sv
@@ -38,7 +38,6 @@ module flash_phy_rd
 
   // interface with arbitration unit
   input req_i,
-  input mubi4_t instr_type_i,
   input descramble_i,
   input ecc_i,
   input prog_i,
@@ -315,7 +314,7 @@ module flash_phy_rd
       rd_attrs.addr <= addr_i[BusBankAddrW-1:LsbAddrBit];
       rd_attrs.descramble <= descramble_i;
       rd_attrs.ecc <= ecc_i;
-      rd_attrs.instr_type <= instr_type_i;
+
     end else if (rd_done) begin
       rd_busy <= 1'b0;
     end
diff --git a/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv b/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv
index df8fb2511e40d..584652b205ccd 100644
--- a/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv
+++ b/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv
@@ -55,12 +55,13 @@ module prim_generic_flash_bank #(
   localparam int InfoAddrW = $clog2(WordsPerInfoBank);
 
   typedef enum logic [2:0] {
-    StReset    = 'h0,
-    StInit     = 'h1,
-    StIdle     = 'h2,
-    StRead     = 'h3,
-    StProg     = 'h4,
-    StErase    = 'h5
+    StReset     = 'h0,
+    StInit      = 'h1,
+    StIdle      = 'h2,
+    StRead      = 'h3,
+    StProg      = 'h4,
+    StErase     = 'h5,
+    StErSuspend = 'h6
   } state_e;
 
   state_e st_q, st_d;
@@ -330,12 +331,8 @@ module prim_generic_flash_bank #(
 
       StErase: begin
         // Actual erasing of the page
-        if (erase_suspend_req_i) begin
-          st_d = StIdle;
-          pop_cmd = 1'b1;
-          done_o = 1'b1;
-          time_cnt_clr = 1'b1;
-          index_cnt_clr = 1'b1;
+        if (erase_suspend_req_i && ack_o) begin
+          st_d = StErSuspend;
         end else if (index_cnt < index_limit_q || time_cnt < time_limit_q) begin
           mem_req = 1'b1;
           mem_wr = 1'b1;
@@ -349,7 +346,19 @@ module prim_generic_flash_bank #(
           time_cnt_clr = 1'b1;
           index_cnt_clr = 1'b1;
         end
+      end // case: StErase
+
+      // The done can actually be signaled back in `StErase`, but move it
+      // to a different state to better model the ack_o/done_o timing separation
+      StErSuspend: begin
+         done_o = 1'b1;
+         pop_cmd = 1'b1;
+         time_cnt_clr = 1'b1;
+         index_cnt_clr = 1'b1;
+         st_d = StIdle;
       end
+
+
       default: begin
         st_d = StIdle;
       end
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
index 6d691b3d3de24..12856872ccdd1 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
@@ -1122,7 +1122,6 @@ module flash_ctrl
   // flash phy module
   //////////////////////////////////////
   logic flash_host_req;
-  mubi4_t flash_host_instr_type;
   logic flash_host_req_rdy;
   logic flash_host_req_done;
   logic flash_host_rderr;
@@ -1146,7 +1145,7 @@ module flash_ctrl
     .tl_o        (mem_tl_o),
     .en_ifetch_i (flash_exec_en),
     .req_o       (flash_host_req),
-    .req_type_o  (flash_host_instr_type),
+    .req_type_o  (),
     .gnt_i       (flash_host_req_rdy),
     .we_o        (),
     .addr_o      (flash_host_addr),
@@ -1163,7 +1162,6 @@ module flash_ctrl
     .rst_ni,
     .host_req_i        (flash_host_req),
     .host_intg_err_i   (flash_host_intg_err),
-    .host_instr_type_i (flash_host_instr_type),
     .host_addr_i       (flash_host_addr),
     .host_req_rdy_o    (flash_host_req_rdy),
     .host_req_done_o   (flash_host_req_done),

PATCH_EOF
