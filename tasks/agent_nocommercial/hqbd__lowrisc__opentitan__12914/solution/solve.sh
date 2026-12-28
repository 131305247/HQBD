#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
index 94314d5ce8ac6..941e173210c32 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
@@ -18,7 +18,10 @@ module flash_ctrl
   parameter lfsr_perm_t           RndCnstLfsrPerm = RndCnstLfsrPermDefault,
   parameter int                   ProgFifoDepth   = MaxFifoDepth,
   parameter int                   RdFifoDepth     = MaxFifoDepth,
-  parameter bit                   SecScrambleEn   = 1'b1
+  parameter bit                   SecScrambleEn   = 1'b1,
+  parameter int                   ModelOnlyReadLatency   = 1,  // generic model read latency
+  parameter int                   ModelOnlyProgLatency   = 50, // generic model program latency
+  parameter int                   ModelOnlyEraseLatency  = 200 // generic model program latency
 ) (
   input        clk_i,
   input        rst_ni,
@@ -1073,12 +1076,25 @@ module flash_ctrl
     assign hw2reg.ecc_single_err_addr[i].d = {flash_phy_rsp.ecc_addr[i], {BusByteWidth{1'b0}}};
   end
 
+  logic rd_fifo_wr_q;
+  logic prog_fifo_rd_q;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      rd_fifo_wr_q <= '0;
+      prog_fifo_rd_q <= '0;
+    end else begin
+      rd_fifo_wr_q <= rd_fifo_wen & rd_fifo_wready;
+      prog_fifo_rd_q <= prog_fifo_rvalid & prog_fifo_ren;
+    end
+  end
+
   // general interrupt events
   logic [LastIntrIdx-1:0] intr_event;
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(1)
+    .ResetValue(1),
+    .EnSync(0)
   ) u_prog_empty_event (
     .clk_i,
     .rst_ni,
@@ -1103,11 +1119,12 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_prog_lvl_event (
     .clk_i,
     .rst_ni,
-    .d_i(reg2hw.fifo_lvl.prog.q == MaxFifoWidth'(prog_fifo_depth)),
+    .d_i(prog_fifo_rd_q & (reg2hw.fifo_lvl.prog.q == MaxFifoWidth'(prog_fifo_depth))),
     .q_sync_o(),
     .q_posedge_pulse_o(intr_event[ProgLvl]),
     .q_negedge_pulse_o()
@@ -1128,7 +1145,8 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_rd_full_event (
     .clk_i,
     .rst_ni,
@@ -1153,11 +1171,12 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_rd_lvl_event (
     .clk_i,
     .rst_ni,
-    .d_i(reg2hw.fifo_lvl.rd.q == rd_fifo_depth),
+    .d_i(rd_fifo_wr_q & (reg2hw.fifo_lvl.rd.q == rd_fifo_depth)),
     .q_sync_o(),
     .q_posedge_pulse_o(intr_event[RdLvl]),
     .q_negedge_pulse_o()
@@ -1273,7 +1292,10 @@ module flash_ctrl
   );
 
   flash_phy #(
-    .SecScrambleEn(SecScrambleEn)
+    .SecScrambleEn(SecScrambleEn),
+    .ModelOnlyReadLatency(ModelOnlyReadLatency),
+    .ModelOnlyProgLatency(ModelOnlyProgLatency),
+    .ModelOnlyEraseLatency(ModelOnlyEraseLatency)
   ) u_eflash (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
index ee9a8958e3cc7..3e9593efd905d 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
@@ -18,7 +18,10 @@ module flash_ctrl
   parameter lfsr_perm_t           RndCnstLfsrPerm = RndCnstLfsrPermDefault,
   parameter int                   ProgFifoDepth   = MaxFifoDepth,
   parameter int                   RdFifoDepth     = MaxFifoDepth,
-  parameter bit                   SecScrambleEn   = 1'b1
+  parameter bit                   SecScrambleEn   = 1'b1,
+  parameter int                   ModelOnlyReadLatency   = 1,  // generic model read latency
+  parameter int                   ModelOnlyProgLatency   = 50, // generic model program latency
+  parameter int                   ModelOnlyEraseLatency  = 200 // generic model program latency
 ) (
   input        clk_i,
   input        rst_ni,
@@ -1074,12 +1077,25 @@ module flash_ctrl
     assign hw2reg.ecc_single_err_addr[i].d = {flash_phy_rsp.ecc_addr[i], {BusByteWidth{1'b0}}};
   end
 
+  logic rd_fifo_wr_q;
+  logic prog_fifo_rd_q;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      rd_fifo_wr_q <= '0;
+      prog_fifo_rd_q <= '0;
+    end else begin
+      rd_fifo_wr_q <= rd_fifo_wen & rd_fifo_wready;
+      prog_fifo_rd_q <= prog_fifo_rvalid & prog_fifo_ren;
+    end
+  end
+
   // general interrupt events
   logic [LastIntrIdx-1:0] intr_event;
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(1)
+    .ResetValue(1),
+    .EnSync(0)
   ) u_prog_empty_event (
     .clk_i,
     .rst_ni,
@@ -1104,11 +1120,12 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_prog_lvl_event (
     .clk_i,
     .rst_ni,
-    .d_i(reg2hw.fifo_lvl.prog.q == MaxFifoWidth'(prog_fifo_depth)),
+    .d_i(prog_fifo_rd_q & (reg2hw.fifo_lvl.prog.q == MaxFifoWidth'(prog_fifo_depth))),
     .q_sync_o(),
     .q_posedge_pulse_o(intr_event[ProgLvl]),
     .q_negedge_pulse_o()
@@ -1129,7 +1146,8 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_rd_full_event (
     .clk_i,
     .rst_ni,
@@ -1154,11 +1172,12 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_rd_lvl_event (
     .clk_i,
     .rst_ni,
-    .d_i(reg2hw.fifo_lvl.rd.q == rd_fifo_depth),
+    .d_i(rd_fifo_wr_q & (reg2hw.fifo_lvl.rd.q == rd_fifo_depth)),
     .q_sync_o(),
     .q_posedge_pulse_o(intr_event[RdLvl]),
     .q_negedge_pulse_o()
@@ -1274,7 +1293,10 @@ module flash_ctrl
   );
 
   flash_phy #(
-    .SecScrambleEn(SecScrambleEn)
+    .SecScrambleEn(SecScrambleEn),
+    .ModelOnlyReadLatency(ModelOnlyReadLatency),
+    .ModelOnlyProgLatency(ModelOnlyProgLatency),
+    .ModelOnlyEraseLatency(ModelOnlyEraseLatency)
   ) u_eflash (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/flash_ctrl/rtl/flash_phy.sv b/hw/ip/flash_ctrl/rtl/flash_phy.sv
index eb965eb1871e1..b5e564b290be7 100644
--- a/hw/ip/flash_ctrl/rtl/flash_phy.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_phy.sv
@@ -14,7 +14,10 @@ module flash_phy
   import flash_ctrl_pkg::*;
   import prim_mubi_pkg::mubi4_t;
 #(
-  parameter bit SecScrambleEn = 1'b1
+  parameter bit SecScrambleEn = 1'b1,
+  parameter int ModelOnlyReadLatency   = 1,   // generic model read latency
+  parameter int ModelOnlyProgLatency   = 50,  // generic model program latency
+  parameter int ModelOnlyEraseLatency  = 200 // generic model program latency
 )
 (
   input clk_i,
@@ -328,7 +331,10 @@ module flash_phy
     .InfoTypesWidth(InfoTypesWidth),
     .PagesPerBank(PagesPerBank),
     .WordsPerPage(WordsPerPage),
-    .DataWidth(flash_phy_pkg::FullDataWidth)
+    .DataWidth(flash_phy_pkg::FullDataWidth),
+    .ModelOnlyReadLatency(ModelOnlyReadLatency),
+    .ModelOnlyProgLatency(ModelOnlyProgLatency),
+    .ModelOnlyEraseLatency(ModelOnlyEraseLatency)
   ) u_flash (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/prim_generic/rtl/prim_generic_flash.sv b/hw/ip/prim_generic/rtl/prim_generic_flash.sv
index 9a221327b1cfb..c1209271a746d 100644
--- a/hw/ip/prim_generic/rtl/prim_generic_flash.sv
+++ b/hw/ip/prim_generic/rtl/prim_generic_flash.sv
@@ -13,6 +13,9 @@ module prim_generic_flash #(
   parameter int PagesPerBank   = 256,// data pages per bank
   parameter int WordsPerPage   = 256,// words per page
   parameter int DataWidth      = 32, // bits per word
+  parameter int ModelOnlyReadLatency   = 1,   // generic model read latency
+  parameter int ModelOnlyProgLatency   = 50,  // generic model program latency
+  parameter int ModelOnlyEraseLatency  = 200, // generic model program latency
   parameter int TestModeWidth  = 2
 ) (
   input clk_i,
@@ -68,7 +71,10 @@ module prim_generic_flash #(
       .InfoTypesWidth(InfoTypesWidth),
       .PagesPerBank(PagesPerBank),
       .WordsPerPage(WordsPerPage),
-      .DataWidth(DataWidth)
+      .DataWidth(DataWidth),
+      .ModelOnlyReadLatency(ModelOnlyReadLatency),
+      .ModelOnlyProgLatency(ModelOnlyProgLatency),
+      .ModelOnlyEraseLatency(ModelOnlyEraseLatency)
     ) u_prim_flash_bank (
       .clk_i,
       .rst_ni,
diff --git a/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv b/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv
index e488b82aa1ec0..63e715226e329 100644
--- a/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv
+++ b/hw/ip/prim_generic/rtl/prim_generic_flash_bank.sv
@@ -12,6 +12,9 @@ module prim_generic_flash_bank #(
   parameter int PagesPerBank   = 256, // data pages per bank
   parameter int WordsPerPage   = 256, // words per page
   parameter int DataWidth      = 32,  // bits per word
+  parameter int ModelOnlyReadLatency   = 1,   // generic model read latency
+  parameter int ModelOnlyProgLatency   = 50,  // generic model program latency
+  parameter int ModelOnlyEraseLatency  = 200, // generic model program latency
 
   // Derived parameters
   localparam int PageW = $clog2(PagesPerBank),
@@ -43,9 +46,6 @@ module prim_generic_flash_bank #(
 );
 
   // Emulated flash macro values
-  localparam int ReadCycles = 1;
-  localparam int ProgCycles = 50;
-  localparam int PgEraseCycles = 200;
   localparam int BkEraseCycles = 2000;
   localparam int InitCycles = 100;
 
@@ -204,7 +204,7 @@ module prim_generic_flash_bank #(
   end
 
   // if read cycle is only 1, we can expose the unlatched data directly
-  if (ReadCycles == 1) begin : gen_fast_rd_data
+  if (ModelOnlyReadLatency == 1) begin : gen_fast_rd_data
     assign rd_data_o = rd_data_d;
   end else begin : gen_rd_data
     assign rd_data_o = rd_data_q;
@@ -281,7 +281,7 @@ module prim_generic_flash_bank #(
         end else if (pg_erase_req) begin
           st_d = StErase;
           index_limit_d = WordsPerPage;
-          time_limit_d = PgEraseCycles;
+          time_limit_d = ModelOnlyEraseLatency;
         end else if (bk_erase_req) begin
           st_d = StErase;
           index_limit_d = WordsPerBank;
@@ -290,7 +290,7 @@ module prim_generic_flash_bank #(
       end
 
       StRead: begin
-        if (time_cnt < ReadCycles) begin
+        if (time_cnt < ModelOnlyReadLatency) begin
           time_cnt_inc = 1'b1;
 
         end else if (!prog_pend_q) begin
@@ -318,7 +318,7 @@ module prim_generic_flash_bank #(
       StProg: begin
         // if data is already 0, cannot program to 1 without erase
         mem_wdata = cmd_q.prog_data & rd_data_q;
-        if (time_cnt < ProgCycles) begin
+        if (time_cnt < ModelOnlyProgLatency) begin
           mem_req = 1'b1;
           mem_wr = 1'b1;
           time_cnt_inc = 1'b1;
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
index 886384fb0d016..a7d1a72625a67 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
@@ -24,7 +24,10 @@ module flash_ctrl
   parameter lfsr_perm_t           RndCnstLfsrPerm = RndCnstLfsrPermDefault,
   parameter int                   ProgFifoDepth   = MaxFifoDepth,
   parameter int                   RdFifoDepth     = MaxFifoDepth,
-  parameter bit                   SecScrambleEn   = 1'b1
+  parameter bit                   SecScrambleEn   = 1'b1,
+  parameter int                   ModelOnlyReadLatency   = 1,  // generic model read latency
+  parameter int                   ModelOnlyProgLatency   = 50, // generic model program latency
+  parameter int                   ModelOnlyEraseLatency  = 200 // generic model program latency
 ) (
   input        clk_i,
   input        rst_ni,
@@ -1080,12 +1083,25 @@ module flash_ctrl
     assign hw2reg.ecc_single_err_addr[i].d = {flash_phy_rsp.ecc_addr[i], {BusByteWidth{1'b0}}};
   end
 
+  logic rd_fifo_wr_q;
+  logic prog_fifo_rd_q;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      rd_fifo_wr_q <= '0;
+      prog_fifo_rd_q <= '0;
+    end else begin
+      rd_fifo_wr_q <= rd_fifo_wen & rd_fifo_wready;
+      prog_fifo_rd_q <= prog_fifo_rvalid & prog_fifo_ren;
+    end
+  end
+
   // general interrupt events
   logic [LastIntrIdx-1:0] intr_event;
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(1)
+    .ResetValue(1),
+    .EnSync(0)
   ) u_prog_empty_event (
     .clk_i,
     .rst_ni,
@@ -1110,11 +1126,12 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_prog_lvl_event (
     .clk_i,
     .rst_ni,
-    .d_i(reg2hw.fifo_lvl.prog.q == MaxFifoWidth'(prog_fifo_depth)),
+    .d_i(prog_fifo_rd_q & (reg2hw.fifo_lvl.prog.q == MaxFifoWidth'(prog_fifo_depth))),
     .q_sync_o(),
     .q_posedge_pulse_o(intr_event[ProgLvl]),
     .q_negedge_pulse_o()
@@ -1135,7 +1152,8 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_rd_full_event (
     .clk_i,
     .rst_ni,
@@ -1160,11 +1178,12 @@ module flash_ctrl
 
   prim_edge_detector #(
     .Width(1),
-    .ResetValue(0)
+    .ResetValue(0),
+    .EnSync(0)
   ) u_rd_lvl_event (
     .clk_i,
     .rst_ni,
-    .d_i(reg2hw.fifo_lvl.rd.q == rd_fifo_depth),
+    .d_i(rd_fifo_wr_q & (reg2hw.fifo_lvl.rd.q == rd_fifo_depth)),
     .q_sync_o(),
     .q_posedge_pulse_o(intr_event[RdLvl]),
     .q_negedge_pulse_o()
@@ -1280,7 +1299,10 @@ module flash_ctrl
   );
 
   flash_phy #(
-    .SecScrambleEn(SecScrambleEn)
+    .SecScrambleEn(SecScrambleEn),
+    .ModelOnlyReadLatency(ModelOnlyReadLatency),
+    .ModelOnlyProgLatency(ModelOnlyProgLatency),
+    .ModelOnlyEraseLatency(ModelOnlyEraseLatency)
   ) u_eflash (
     .clk_i,
     .rst_ni,

PATCH_EOF
