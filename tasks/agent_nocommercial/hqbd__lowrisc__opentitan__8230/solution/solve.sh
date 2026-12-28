#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.hjson b/hw/ip/flash_ctrl/data/flash_ctrl.hjson
index 1d37a7ea88d10..2847f9d64372c 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.hjson
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.hjson
@@ -1499,6 +1499,13 @@
               The flash memory encountered a register integrity error.
             '''
           },
+          { bits: "8",
+            name: "lcmgr_err",
+            desc: '''
+              The life cycle management interface has encountered a fatal error.
+              There is an error with the RMA state machine or counts.
+              '''
+          }
         ]
       },
 
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
index e3fac44fdf08c..1f65cb052cd77 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.hjson.tpl
@@ -1015,6 +1015,13 @@
               The flash memory encountered a register integrity error.
             '''
           },
+          { bits: "8",
+            name: "lcmgr_err",
+            desc: '''
+              The life cycle management interface has encountered a fatal error.
+              There is an error with the RMA state machine or counts.
+              '''
+          }
         ]
       },
 
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
index 4565bef875e12..6c2d3e85a7ff0 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl.sv.tpl
@@ -185,6 +185,7 @@ module flash_ctrl
   flash_lcmgr_phase_e hw_phase;
   logic creator_seed_priv;
   logic owner_seed_priv;
+  logic lcmgr_err;
 
   // Flash control arbitration connections to software interface
   logic sw_ctrl_done;
@@ -457,6 +458,9 @@ module flash_ctrl
     .lfsr_en_o(lfsr_en),
     .rand_i(rand_val),
 
+    // error indication
+    .fatal_err_o(lcmgr_err),
+
     // init ongoing
     .init_busy_o(ctrl_init_busy)
   );
@@ -948,6 +952,7 @@ module flash_ctrl
   assign hw2reg.fault_status.flash_phy_err.d  = 1'b1;
   assign hw2reg.fault_status.reg_intg_err.d   = 1'b1;
   assign hw2reg.fault_status.phy_intg_err.d   = 1'b1;
+  assign hw2reg.fault_status.lcmgr_err.d      = 1'b1;
   assign hw2reg.fault_status.oob_err.de       = hw_err.oob_err;
   assign hw2reg.fault_status.mp_err.de        = hw_err.mp_err;
   assign hw2reg.fault_status.rd_err.de        = hw_err.rd_err;
@@ -956,6 +961,7 @@ module flash_ctrl
   assign hw2reg.fault_status.flash_phy_err.de = hw_err.phy_err;
   assign hw2reg.fault_status.reg_intg_err.de  = intg_err;
   assign hw2reg.fault_status.phy_intg_err.de  = flash_phy_rsp.intg_err;
+  assign hw2reg.fault_status.lcmgr_err.de     = lcmgr_err;
 
   // Correctable ECC count / address
   for (genvar i = 0; i < NumBanks; i++) begin : gen_ecc_single_err_reg
diff --git a/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl b/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
index d41b4bbf973f7..138c2012a6c5b 100644
--- a/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
+++ b/hw/ip/flash_ctrl/data/flash_ctrl_pkg.sv.tpl
@@ -494,5 +494,39 @@ package flash_ctrl_pkg;
     return current_max;
   endfunction // max_info_banks
 
+  // RMA control FSM encoding
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 7 -n 10 \
+  //      -s 3319803877 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: --
+  //  4: --
+  //  5: |||||||||||||||||||| (47.62%)
+  //  6: |||||||||||||||| (38.10%)
+  //  7: |||| (9.52%)
+  //  8: || (4.76%)
+  //  9: --
+  // 10: --
+  //
+  // Minimum Hamming distance: 5
+  // Maximum Hamming distance: 8
+  // Minimum Hamming weight: 3
+  // Maximum Hamming weight: 6
+  //
+  localparam int RmaStateWidth = 10;
+  typedef enum logic [RmaStateWidth-1:0] {
+    StRmaIdle        = 10'b1000000111,
+    StRmaPageSel     = 10'b0110100101,
+    StRmaErase       = 10'b0100011100,
+    StRmaWordSel     = 10'b1011110010,
+    StRmaProgram     = 10'b0000111011,
+    StRmaProgramWait = 10'b0011001000,
+    StRmaRdVerify    = 10'b1101101001
+  } rma_state_e;
 
 endpackage : flash_ctrl_pkg
diff --git a/hw/ip/flash_ctrl/flash_ctrl.core b/hw/ip/flash_ctrl/flash_ctrl.core
index 04667376b3eff..1a52edee05418 100644
--- a/hw/ip/flash_ctrl/flash_ctrl.core
+++ b/hw/ip/flash_ctrl/flash_ctrl.core
@@ -10,6 +10,7 @@ filesets:
     depend:
       - lowrisc:ip:tlul
       - lowrisc:prim:all
+      - lowrisc:prim:count
       - lowrisc:prim:edge_detector
       - lowrisc:prim:secded
       - lowrisc:prim:lfsr
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
index fae6622f2f2eb..f2c45f6028ea7 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl.sv
@@ -185,6 +185,7 @@ module flash_ctrl
   flash_lcmgr_phase_e hw_phase;
   logic creator_seed_priv;
   logic owner_seed_priv;
+  logic lcmgr_err;
 
   // Flash control arbitration connections to software interface
   logic sw_ctrl_done;
@@ -457,6 +458,9 @@ module flash_ctrl
     .lfsr_en_o(lfsr_en),
     .rand_i(rand_val),
 
+    // error indication
+    .fatal_err_o(lcmgr_err),
+
     // init ongoing
     .init_busy_o(ctrl_init_busy)
   );
@@ -949,6 +953,7 @@ module flash_ctrl
   assign hw2reg.fault_status.flash_phy_err.d  = 1'b1;
   assign hw2reg.fault_status.reg_intg_err.d   = 1'b1;
   assign hw2reg.fault_status.phy_intg_err.d   = 1'b1;
+  assign hw2reg.fault_status.lcmgr_err.d      = 1'b1;
   assign hw2reg.fault_status.oob_err.de       = hw_err.oob_err;
   assign hw2reg.fault_status.mp_err.de        = hw_err.mp_err;
   assign hw2reg.fault_status.rd_err.de        = hw_err.rd_err;
@@ -957,6 +962,7 @@ module flash_ctrl
   assign hw2reg.fault_status.flash_phy_err.de = hw_err.phy_err;
   assign hw2reg.fault_status.reg_intg_err.de  = intg_err;
   assign hw2reg.fault_status.phy_intg_err.de  = flash_phy_rsp.intg_err;
+  assign hw2reg.fault_status.lcmgr_err.de     = lcmgr_err;
 
   // Correctable ECC count / address
   for (genvar i = 0; i < NumBanks; i++) begin : gen_ecc_single_err_reg
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv
index 59d2a99fe25a2..bea0d6132587b 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_core_reg_top.sv
@@ -927,6 +927,7 @@ module flash_ctrl_core_reg_top (
   logic fault_status_flash_phy_err_qs;
   logic fault_status_reg_intg_err_qs;
   logic fault_status_phy_intg_err_qs;
+  logic fault_status_lcmgr_err_qs;
   logic [31:0] err_addr_qs;
   logic ecc_single_err_cnt_we;
   logic [7:0] ecc_single_err_cnt_ecc_single_err_cnt_0_qs;
@@ -9863,6 +9864,31 @@ module flash_ctrl_core_reg_top (
     .qs     (fault_status_phy_intg_err_qs)
   );
 
+  //   F[lcmgr_err]: 8:8
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0)
+  ) u_fault_status_lcmgr_err (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (hw2reg.fault_status.lcmgr_err.de),
+    .d      (hw2reg.fault_status.lcmgr_err.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.fault_status.lcmgr_err.q),
+
+    // to register interface (read)
+    .qs     (fault_status_lcmgr_err_qs)
+  );
+
 
   // R[err_addr]: V(False)
   prim_subreg #(
@@ -11888,6 +11914,7 @@ module flash_ctrl_core_reg_top (
         reg_rdata_next[5] = fault_status_flash_phy_err_qs;
         reg_rdata_next[6] = fault_status_reg_intg_err_qs;
         reg_rdata_next[7] = fault_status_phy_intg_err_qs;
+        reg_rdata_next[8] = fault_status_lcmgr_err_qs;
       end
 
       addr_hit[86]: begin
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv
index 53b8e1f84dc5d..6a6387065418b 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv
@@ -50,6 +50,9 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
   // indicate to memory protection what phase the hw interface is in
   output flash_lcmgr_phase_e phase_o,
 
+  // fatal errors
+  output logic fatal_err_o,
+
   // error status to registers
   output logic seed_err_o,
 
@@ -265,7 +268,6 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
 
   ///////////////////////////////
   // Hardware Interface FSM
-  // TODO: Merge the read/verify mechanism with RMA later
   ///////////////////////////////
   always_comb begin
 
@@ -439,6 +441,7 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
   logic page_cnt_incr;
   logic page_cnt_clr;
   logic word_cnt_incr;
+  logic word_cnt_ld;
   logic word_cnt_clr;
   logic prog_cnt_en;
   logic rd_cnt_en;
@@ -451,45 +454,62 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
   assign end_page = RmaWipeEntries[rma_wipe_idx].start_page +
                     RmaWipeEntries[rma_wipe_idx].num_pages;
 
-  typedef enum logic [2:0] {
-    StRmaIdle,
-    StRmaPageSel,
-    StRmaErase,
-    StRmaWordSel,
-    StRmaProgram,
-    StRmaProgramWait,
-    StRmaRdVerify
-  } rma_state_e;
-
   rma_state_e rma_state_d, rma_state_q;
+  // This primitive is used to place a size-only constraint on the
+  // flops in order to prevent FSM state encoding optimizations.
+  logic [RmaStateWidth-1:0] rma_state_raw_q;
+  assign rma_state_q = rma_state_e'(rma_state_raw_q);
+  prim_flop #(
+    .Width(RmaStateWidth),
+    .ResetValue(RmaStateWidth'(StRmaIdle))
+  ) u_state_regs (
+    .clk_i,
+    .rst_ni,
+    .d_i ( rma_state_d     ),
+    .q_o ( rma_state_raw_q )
+  );
 
-  always_ff @(posedge clk_i or negedge rst_ni) begin
-    if (!rst_ni) begin
-      rma_state_q <= StRmaIdle;
-    end else begin
-      rma_state_q <= rma_state_d;
-    end
-  end
+  logic page_err_q, page_err_d;
+  prim_count #(
+    .Width(PageCntWidth),
+    .OutSelDnCnt(1'b0),
+    .CntStyle(prim_count_pkg::DupCnt)
+  ) u_page_cnt (
+    .clk_i,
+    .rst_ni,
+    .clr_i(page_cnt_clr),
+    .set_i(page_cnt_ld),
+    .set_cnt_i(RmaWipeEntries[rma_wipe_idx].start_page),
+    .en_i(page_cnt_incr),
+    .step_i(PageCntWidth'(1)),
+    .cnt_o(page_cnt),
+    .err_o(page_err_d)
+  );
 
-  always_ff @(posedge clk_i or negedge rst_ni) begin
-    if (!rst_ni) begin
-      page_cnt <= '0;
-    end else if (page_cnt_clr) begin
-      page_cnt <= '0;
-    end else if (page_cnt_ld) begin
-      page_cnt <= RmaWipeEntries[rma_wipe_idx].start_page;
-    end else if (page_cnt_incr) begin
-      page_cnt <= page_cnt + 1'b1;
-    end
-  end
+  logic word_err_q, word_err_d;
+  prim_count #(
+    .Width(WordCntWidth),
+    .OutSelDnCnt(1'b0),
+    .CntStyle(prim_count_pkg::CrossCnt)
+  ) u_word_cnt (
+    .clk_i,
+    .rst_ni,
+    .clr_i(word_cnt_clr),
+    .set_i(word_cnt_ld),
+    .set_cnt_i(WordCntWidth'(BusWordsPerPage)),
+    .en_i(word_cnt_incr),
+    .step_i(WordCntWidth'(WidthMultiple)),
+    .cnt_o(word_cnt),
+    .err_o(word_err_d)
+  );
 
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
-      word_cnt <= '0;
-    end else if (word_cnt_clr) begin
-      word_cnt <= '0;
-    end else if (word_cnt_incr) begin
-      word_cnt <= word_cnt + WidthMultiple;
+      page_err_q <= '0;
+      word_err_q <= '0;
+    end else begin
+      page_err_q <= page_err_q | page_err_d;
+      word_err_q <= word_err_q | word_err_d;
     end
   end
 
@@ -552,6 +572,7 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
 
 
   //fsm for handling the actual wipe
+  logic fsm_err;
   always_comb begin
     rma_state_d = rma_state_q;
     rma_wipe_done = 1'b0;
@@ -561,11 +582,13 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
     page_cnt_ld = 1'b0;
     page_cnt_incr = 1'b0;
     page_cnt_clr = 1'b0;
+    word_cnt_ld = 1'b0;
     word_cnt_incr = 1'b0;
     word_cnt_clr = 1'b0;
     prog_cnt_en = 1'b0;
     rd_cnt_en = 1'b0;
     beat_cnt_clr = 1'b0;
+    fsm_err = 1'b0;
 
     unique case (rma_state_q)
 
@@ -591,6 +614,7 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
         rma_op = FlashOpErase;
         if (done_i) begin
           err_sts_set = |err_i;
+          word_cnt_ld = 1'b1;
           rma_state_d = StRmaWordSel;
         end
       end
@@ -644,6 +668,7 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
 
       default: begin
         err_sts_set = 1'b1;
+        fsm_err = 1'b1;
       end
 
     endcase // unique case (rma_state_q)
@@ -669,6 +694,9 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
 
   assign rma_ack_o = rma_ack_q;
 
+  // all of these are considered fatal errors
+  assign fatal_err_o = page_err_q | word_err_q | fsm_err;
+
   logic unused_seed_valid;
   assign unused_seed_valid = otp_key_rsp_i.seed_valid;
 
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
index 2cd594816fbca..220b95b4aebe8 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_pkg.sv
@@ -494,5 +494,38 @@ package flash_ctrl_pkg;
     return current_max;
   endfunction // max_info_banks
 
+  // RMA control FSM encoding
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 7 -n 10   //      -s 3319803877 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: --
+  //  4: --
+  //  5: |||||||||||||||||||| (47.62%)
+  //  6: |||||||||||||||| (38.10%)
+  //  7: |||| (9.52%)
+  //  8: || (4.76%)
+  //  9: --
+  // 10: --
+  //
+  // Minimum Hamming distance: 5
+  // Maximum Hamming distance: 8
+  // Minimum Hamming weight: 3
+  // Maximum Hamming weight: 6
+  //
+  localparam int RmaStateWidth = 10;
+  typedef enum logic [RmaStateWidth-1:0] {
+    StRmaIdle        = 10'b1000000111,
+    StRmaPageSel     = 10'b0110100101,
+    StRmaErase       = 10'b0100011100,
+    StRmaWordSel     = 10'b1011110010,
+    StRmaProgram     = 10'b0000111011,
+    StRmaProgramWait = 10'b0011001000,
+    StRmaRdVerify    = 10'b1101101001
+  } rma_state_e;
 
 endpackage : flash_ctrl_pkg
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_pkg.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_pkg.sv
index 2d8ce154c2f6c..776e5e69b477c 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_pkg.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_reg_pkg.sv
@@ -384,6 +384,9 @@ package flash_ctrl_reg_pkg;
     struct packed {
       logic        q;
     } phy_intg_err;
+    struct packed {
+      logic        q;
+    } lcmgr_err;
   } flash_ctrl_reg2hw_fault_status_reg_t;
 
   typedef struct packed {
@@ -557,6 +560,10 @@ package flash_ctrl_reg_pkg;
       logic        d;
       logic        de;
     } phy_intg_err;
+    struct packed {
+      logic        d;
+      logic        de;
+    } lcmgr_err;
   } flash_ctrl_hw2reg_fault_status_reg_t;
 
   typedef struct packed {
@@ -591,26 +598,26 @@ package flash_ctrl_reg_pkg;
 
   // Register -> HW type for core interface
   typedef struct packed {
-    flash_ctrl_reg2hw_intr_state_reg_t intr_state; // [552:547]
-    flash_ctrl_reg2hw_intr_enable_reg_t intr_enable; // [546:541]
-    flash_ctrl_reg2hw_intr_test_reg_t intr_test; // [540:529]
-    flash_ctrl_reg2hw_alert_test_reg_t alert_test; // [528:525]
-    flash_ctrl_reg2hw_flash_disable_reg_t flash_disable; // [524:524]
-    flash_ctrl_reg2hw_init_reg_t init; // [523:523]
-    flash_ctrl_reg2hw_control_reg_t control; // [522:503]
-    flash_ctrl_reg2hw_addr_reg_t addr; // [502:471]
-    flash_ctrl_reg2hw_prog_type_en_reg_t prog_type_en; // [470:469]
-    flash_ctrl_reg2hw_erase_suspend_reg_t erase_suspend; // [468:468]
-    flash_ctrl_reg2hw_mp_region_cfg_mreg_t [7:0] mp_region_cfg; // [467:260]
-    flash_ctrl_reg2hw_default_region_reg_t default_region; // [259:254]
-    flash_ctrl_reg2hw_bank0_info0_page_cfg_mreg_t [9:0] bank0_info0_page_cfg; // [253:184]
-    flash_ctrl_reg2hw_bank0_info1_page_cfg_mreg_t [0:0] bank0_info1_page_cfg; // [183:177]
-    flash_ctrl_reg2hw_bank0_info2_page_cfg_mreg_t [1:0] bank0_info2_page_cfg; // [176:163]
-    flash_ctrl_reg2hw_bank1_info0_page_cfg_mreg_t [9:0] bank1_info0_page_cfg; // [162:93]
-    flash_ctrl_reg2hw_bank1_info1_page_cfg_mreg_t [0:0] bank1_info1_page_cfg; // [92:86]
-    flash_ctrl_reg2hw_bank1_info2_page_cfg_mreg_t [1:0] bank1_info2_page_cfg; // [85:72]
-    flash_ctrl_reg2hw_mp_bank_cfg_mreg_t [1:0] mp_bank_cfg; // [71:70]
-    flash_ctrl_reg2hw_fault_status_reg_t fault_status; // [69:62]
+    flash_ctrl_reg2hw_intr_state_reg_t intr_state; // [553:548]
+    flash_ctrl_reg2hw_intr_enable_reg_t intr_enable; // [547:542]
+    flash_ctrl_reg2hw_intr_test_reg_t intr_test; // [541:530]
+    flash_ctrl_reg2hw_alert_test_reg_t alert_test; // [529:526]
+    flash_ctrl_reg2hw_flash_disable_reg_t flash_disable; // [525:525]
+    flash_ctrl_reg2hw_init_reg_t init; // [524:524]
+    flash_ctrl_reg2hw_control_reg_t control; // [523:504]
+    flash_ctrl_reg2hw_addr_reg_t addr; // [503:472]
+    flash_ctrl_reg2hw_prog_type_en_reg_t prog_type_en; // [471:470]
+    flash_ctrl_reg2hw_erase_suspend_reg_t erase_suspend; // [469:469]
+    flash_ctrl_reg2hw_mp_region_cfg_mreg_t [7:0] mp_region_cfg; // [468:261]
+    flash_ctrl_reg2hw_default_region_reg_t default_region; // [260:255]
+    flash_ctrl_reg2hw_bank0_info0_page_cfg_mreg_t [9:0] bank0_info0_page_cfg; // [254:185]
+    flash_ctrl_reg2hw_bank0_info1_page_cfg_mreg_t [0:0] bank0_info1_page_cfg; // [184:178]
+    flash_ctrl_reg2hw_bank0_info2_page_cfg_mreg_t [1:0] bank0_info2_page_cfg; // [177:164]
+    flash_ctrl_reg2hw_bank1_info0_page_cfg_mreg_t [9:0] bank1_info0_page_cfg; // [163:94]
+    flash_ctrl_reg2hw_bank1_info1_page_cfg_mreg_t [0:0] bank1_info1_page_cfg; // [93:87]
+    flash_ctrl_reg2hw_bank1_info2_page_cfg_mreg_t [1:0] bank1_info2_page_cfg; // [86:73]
+    flash_ctrl_reg2hw_mp_bank_cfg_mreg_t [1:0] mp_bank_cfg; // [72:71]
+    flash_ctrl_reg2hw_fault_status_reg_t fault_status; // [70:62]
     flash_ctrl_reg2hw_ecc_single_err_cnt_mreg_t [1:0] ecc_single_err_cnt; // [61:46]
     flash_ctrl_reg2hw_phy_err_cfg_reg_t phy_err_cfg; // [45:45]
     flash_ctrl_reg2hw_phy_alert_cfg_reg_t phy_alert_cfg; // [44:43]
@@ -621,14 +628,14 @@ package flash_ctrl_reg_pkg;
 
   // HW -> register type for core interface
   typedef struct packed {
-    flash_ctrl_hw2reg_intr_state_reg_t intr_state; // [157:146]
-    flash_ctrl_hw2reg_ctrl_regwen_reg_t ctrl_regwen; // [145:145]
-    flash_ctrl_hw2reg_control_reg_t control; // [144:143]
-    flash_ctrl_hw2reg_erase_suspend_reg_t erase_suspend; // [142:141]
-    flash_ctrl_hw2reg_op_status_reg_t op_status; // [140:137]
-    flash_ctrl_hw2reg_status_reg_t status; // [136:127]
-    flash_ctrl_hw2reg_err_code_reg_t err_code; // [126:115]
-    flash_ctrl_hw2reg_fault_status_reg_t fault_status; // [114:99]
+    flash_ctrl_hw2reg_intr_state_reg_t intr_state; // [159:148]
+    flash_ctrl_hw2reg_ctrl_regwen_reg_t ctrl_regwen; // [147:147]
+    flash_ctrl_hw2reg_control_reg_t control; // [146:145]
+    flash_ctrl_hw2reg_erase_suspend_reg_t erase_suspend; // [144:143]
+    flash_ctrl_hw2reg_op_status_reg_t op_status; // [142:139]
+    flash_ctrl_hw2reg_status_reg_t status; // [138:129]
+    flash_ctrl_hw2reg_err_code_reg_t err_code; // [128:117]
+    flash_ctrl_hw2reg_fault_status_reg_t fault_status; // [116:99]
     flash_ctrl_hw2reg_err_addr_reg_t err_addr; // [98:66]
     flash_ctrl_hw2reg_ecc_single_err_cnt_mreg_t [1:0] ecc_single_err_cnt; // [65:48]
     flash_ctrl_hw2reg_ecc_single_err_addr_mreg_t [1:0] ecc_single_err_addr; // [47:6]
@@ -942,7 +949,7 @@ package flash_ctrl_reg_pkg;
     4'b 0001, // index[82] FLASH_CTRL_OP_STATUS
     4'b 0001, // index[83] FLASH_CTRL_STATUS
     4'b 0001, // index[84] FLASH_CTRL_ERR_CODE
-    4'b 0001, // index[85] FLASH_CTRL_FAULT_STATUS
+    4'b 0011, // index[85] FLASH_CTRL_FAULT_STATUS
     4'b 1111, // index[86] FLASH_CTRL_ERR_ADDR
     4'b 0011, // index[87] FLASH_CTRL_ECC_SINGLE_ERR_CNT
     4'b 0111, // index[88] FLASH_CTRL_ECC_SINGLE_ERR_ADDR_0
diff --git a/hw/ip/prim/rtl/prim_count.sv b/hw/ip/prim/rtl/prim_count.sv
index 4c675e6364ea4..218e7cd1d4074 100644
--- a/hw/ip/prim/rtl/prim_count.sv
+++ b/hw/ip/prim/rtl/prim_count.sv
@@ -35,7 +35,7 @@ module prim_count import prim_count_pkg::*; #(
   input set_i,
   input [Width-1:0] set_cnt_i,
   input en_i,
-  input [Width-1:0] step_i,
+  input [Width-1:0] step_i, // increment/decrement step when enabled
   output logic [Width-1:0] cnt_o,
   output logic err_o
 );
@@ -140,11 +140,14 @@ module prim_count import prim_count_pkg::*; #(
   `ASSERT(SimulClrSet_A, clr_i || set_i |-> clr_i != set_i)
 
   // Max value must be an integer multiple of the step size during cross count
-  `ASSERT(DownCntStepInt_A, (CntStyle == CrossCnt) & cmp_valid |-> max_val % step_i == 0)
+  `ASSERT(DownCntStepInt_A, (CntStyle == CrossCnt) & (cmp_valid == CmpValid)
+    |-> max_val % step_i == 0)
 
   // If using DupCnt, the count can never overflow
   logic [Width:0] unused_cnt;
-  assign unused_cnt = up_cnt_d[0] + step_i;
-  `ASSERT(UpCntOverFlow_A, (CntStyle == DupCnt) & cmp_valid |-> ~unused_cnt[Width])
+  assign unused_cnt = up_cnt_q[0] + step_i;
+  logic unused_incr_cnt;
+  assign unused_incr_cnt = (CntStyle == DupCnt) & (cmp_valid == CmpValid) & !clr_i & !set_i;
+  `ASSERT(UpCntOverFlow_A, unused_incr_cnt |-> ~unused_cnt[Width])
 
 endmodule // keymgr_cnt
diff --git a/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson b/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
index b2bf7277d335c..02534658a31a9 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
+++ b/hw/top_earlgrey/ip/flash_ctrl/data/autogen/flash_ctrl.hjson
@@ -1505,6 +1505,13 @@
               The flash memory encountered a register integrity error.
             '''
           },
+          { bits: "8",
+            name: "lcmgr_err",
+            desc: '''
+              The life cycle management interface has encountered a fatal error.
+              There is an error with the RMA state machine or counts.
+              '''
+          }
         ]
       },
 
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
index bbcd48ac53b9a..eca04f960fe0d 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl.sv
@@ -191,6 +191,7 @@ module flash_ctrl
   flash_lcmgr_phase_e hw_phase;
   logic creator_seed_priv;
   logic owner_seed_priv;
+  logic lcmgr_err;
 
   // Flash control arbitration connections to software interface
   logic sw_ctrl_done;
@@ -463,6 +464,9 @@ module flash_ctrl
     .lfsr_en_o(lfsr_en),
     .rand_i(rand_val),
 
+    // error indication
+    .fatal_err_o(lcmgr_err),
+
     // init ongoing
     .init_busy_o(ctrl_init_busy)
   );
@@ -955,6 +959,7 @@ module flash_ctrl
   assign hw2reg.fault_status.flash_phy_err.d  = 1'b1;
   assign hw2reg.fault_status.reg_intg_err.d   = 1'b1;
   assign hw2reg.fault_status.phy_intg_err.d   = 1'b1;
+  assign hw2reg.fault_status.lcmgr_err.d      = 1'b1;
   assign hw2reg.fault_status.oob_err.de       = hw_err.oob_err;
   assign hw2reg.fault_status.mp_err.de        = hw_err.mp_err;
   assign hw2reg.fault_status.rd_err.de        = hw_err.rd_err;
@@ -963,6 +968,7 @@ module flash_ctrl
   assign hw2reg.fault_status.flash_phy_err.de = hw_err.phy_err;
   assign hw2reg.fault_status.reg_intg_err.de  = intg_err;
   assign hw2reg.fault_status.phy_intg_err.de  = flash_phy_rsp.intg_err;
+  assign hw2reg.fault_status.lcmgr_err.de     = lcmgr_err;
 
   // Correctable ECC count / address
   for (genvar i = 0; i < NumBanks; i++) begin : gen_ecc_single_err_reg
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv
index 59d2a99fe25a2..bea0d6132587b 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_core_reg_top.sv
@@ -927,6 +927,7 @@ module flash_ctrl_core_reg_top (
   logic fault_status_flash_phy_err_qs;
   logic fault_status_reg_intg_err_qs;
   logic fault_status_phy_intg_err_qs;
+  logic fault_status_lcmgr_err_qs;
   logic [31:0] err_addr_qs;
   logic ecc_single_err_cnt_we;
   logic [7:0] ecc_single_err_cnt_ecc_single_err_cnt_0_qs;
@@ -9863,6 +9864,31 @@ module flash_ctrl_core_reg_top (
     .qs     (fault_status_phy_intg_err_qs)
   );
 
+  //   F[lcmgr_err]: 8:8
+  prim_subreg #(
+    .DW      (1),
+    .SwAccess(prim_subreg_pkg::SwAccessRO),
+    .RESVAL  (1'h0)
+  ) u_fault_status_lcmgr_err (
+    .clk_i   (clk_i),
+    .rst_ni  (rst_ni),
+
+    // from register interface
+    .we     (1'b0),
+    .wd     ('0),
+
+    // from internal hardware
+    .de     (hw2reg.fault_status.lcmgr_err.de),
+    .d      (hw2reg.fault_status.lcmgr_err.d),
+
+    // to internal hardware
+    .qe     (),
+    .q      (reg2hw.fault_status.lcmgr_err.q),
+
+    // to register interface (read)
+    .qs     (fault_status_lcmgr_err_qs)
+  );
+
 
   // R[err_addr]: V(False)
   prim_subreg #(
@@ -11888,6 +11914,7 @@ module flash_ctrl_core_reg_top (
         reg_rdata_next[5] = fault_status_flash_phy_err_qs;
         reg_rdata_next[6] = fault_status_reg_intg_err_qs;
         reg_rdata_next[7] = fault_status_phy_intg_err_qs;
+        reg_rdata_next[8] = fault_status_lcmgr_err_qs;
       end
 
       addr_hit[86]: begin
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
index 972f9cdfd7c91..a75e52825b229 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_pkg.sv
@@ -500,5 +500,38 @@ package flash_ctrl_pkg;
     return current_max;
   endfunction // max_info_banks
 
+  // RMA control FSM encoding
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 7 -n 10   //      -s 3319803877 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: --
+  //  4: --
+  //  5: |||||||||||||||||||| (47.62%)
+  //  6: |||||||||||||||| (38.10%)
+  //  7: |||| (9.52%)
+  //  8: || (4.76%)
+  //  9: --
+  // 10: --
+  //
+  // Minimum Hamming distance: 5
+  // Maximum Hamming distance: 8
+  // Minimum Hamming weight: 3
+  // Maximum Hamming weight: 6
+  //
+  localparam int RmaStateWidth = 10;
+  typedef enum logic [RmaStateWidth-1:0] {
+    StRmaIdle        = 10'b1000000111,
+    StRmaPageSel     = 10'b0110100101,
+    StRmaErase       = 10'b0100011100,
+    StRmaWordSel     = 10'b1011110010,
+    StRmaProgram     = 10'b0000111011,
+    StRmaProgramWait = 10'b0011001000,
+    StRmaRdVerify    = 10'b1101101001
+  } rma_state_e;
 
 endpackage : flash_ctrl_pkg
diff --git a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_reg_pkg.sv b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_reg_pkg.sv
index 7a10dce62afbb..563fa8c530466 100644
--- a/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_reg_pkg.sv
+++ b/hw/top_earlgrey/ip/flash_ctrl/rtl/autogen/flash_ctrl_reg_pkg.sv
@@ -384,6 +384,9 @@ package flash_ctrl_reg_pkg;
     struct packed {
       logic        q;
     } phy_intg_err;
+    struct packed {
+      logic        q;
+    } lcmgr_err;
   } flash_ctrl_reg2hw_fault_status_reg_t;
 
   typedef struct packed {
@@ -557,6 +560,10 @@ package flash_ctrl_reg_pkg;
       logic        d;
       logic        de;
     } phy_intg_err;
+    struct packed {
+      logic        d;
+      logic        de;
+    } lcmgr_err;
   } flash_ctrl_hw2reg_fault_status_reg_t;
 
   typedef struct packed {
@@ -591,26 +598,26 @@ package flash_ctrl_reg_pkg;
 
   // Register -> HW type for core interface
   typedef struct packed {
-    flash_ctrl_reg2hw_intr_state_reg_t intr_state; // [552:547]
-    flash_ctrl_reg2hw_intr_enable_reg_t intr_enable; // [546:541]
-    flash_ctrl_reg2hw_intr_test_reg_t intr_test; // [540:529]
-    flash_ctrl_reg2hw_alert_test_reg_t alert_test; // [528:525]
-    flash_ctrl_reg2hw_flash_disable_reg_t flash_disable; // [524:524]
-    flash_ctrl_reg2hw_init_reg_t init; // [523:523]
-    flash_ctrl_reg2hw_control_reg_t control; // [522:503]
-    flash_ctrl_reg2hw_addr_reg_t addr; // [502:471]
-    flash_ctrl_reg2hw_prog_type_en_reg_t prog_type_en; // [470:469]
-    flash_ctrl_reg2hw_erase_suspend_reg_t erase_suspend; // [468:468]
-    flash_ctrl_reg2hw_mp_region_cfg_mreg_t [7:0] mp_region_cfg; // [467:260]
-    flash_ctrl_reg2hw_default_region_reg_t default_region; // [259:254]
-    flash_ctrl_reg2hw_bank0_info0_page_cfg_mreg_t [9:0] bank0_info0_page_cfg; // [253:184]
-    flash_ctrl_reg2hw_bank0_info1_page_cfg_mreg_t [0:0] bank0_info1_page_cfg; // [183:177]
-    flash_ctrl_reg2hw_bank0_info2_page_cfg_mreg_t [1:0] bank0_info2_page_cfg; // [176:163]
-    flash_ctrl_reg2hw_bank1_info0_page_cfg_mreg_t [9:0] bank1_info0_page_cfg; // [162:93]
-    flash_ctrl_reg2hw_bank1_info1_page_cfg_mreg_t [0:0] bank1_info1_page_cfg; // [92:86]
-    flash_ctrl_reg2hw_bank1_info2_page_cfg_mreg_t [1:0] bank1_info2_page_cfg; // [85:72]
-    flash_ctrl_reg2hw_mp_bank_cfg_mreg_t [1:0] mp_bank_cfg; // [71:70]
-    flash_ctrl_reg2hw_fault_status_reg_t fault_status; // [69:62]
+    flash_ctrl_reg2hw_intr_state_reg_t intr_state; // [553:548]
+    flash_ctrl_reg2hw_intr_enable_reg_t intr_enable; // [547:542]
+    flash_ctrl_reg2hw_intr_test_reg_t intr_test; // [541:530]
+    flash_ctrl_reg2hw_alert_test_reg_t alert_test; // [529:526]
+    flash_ctrl_reg2hw_flash_disable_reg_t flash_disable; // [525:525]
+    flash_ctrl_reg2hw_init_reg_t init; // [524:524]
+    flash_ctrl_reg2hw_control_reg_t control; // [523:504]
+    flash_ctrl_reg2hw_addr_reg_t addr; // [503:472]
+    flash_ctrl_reg2hw_prog_type_en_reg_t prog_type_en; // [471:470]
+    flash_ctrl_reg2hw_erase_suspend_reg_t erase_suspend; // [469:469]
+    flash_ctrl_reg2hw_mp_region_cfg_mreg_t [7:0] mp_region_cfg; // [468:261]
+    flash_ctrl_reg2hw_default_region_reg_t default_region; // [260:255]
+    flash_ctrl_reg2hw_bank0_info0_page_cfg_mreg_t [9:0] bank0_info0_page_cfg; // [254:185]
+    flash_ctrl_reg2hw_bank0_info1_page_cfg_mreg_t [0:0] bank0_info1_page_cfg; // [184:178]
+    flash_ctrl_reg2hw_bank0_info2_page_cfg_mreg_t [1:0] bank0_info2_page_cfg; // [177:164]
+    flash_ctrl_reg2hw_bank1_info0_page_cfg_mreg_t [9:0] bank1_info0_page_cfg; // [163:94]
+    flash_ctrl_reg2hw_bank1_info1_page_cfg_mreg_t [0:0] bank1_info1_page_cfg; // [93:87]
+    flash_ctrl_reg2hw_bank1_info2_page_cfg_mreg_t [1:0] bank1_info2_page_cfg; // [86:73]
+    flash_ctrl_reg2hw_mp_bank_cfg_mreg_t [1:0] mp_bank_cfg; // [72:71]
+    flash_ctrl_reg2hw_fault_status_reg_t fault_status; // [70:62]
     flash_ctrl_reg2hw_ecc_single_err_cnt_mreg_t [1:0] ecc_single_err_cnt; // [61:46]
     flash_ctrl_reg2hw_phy_err_cfg_reg_t phy_err_cfg; // [45:45]
     flash_ctrl_reg2hw_phy_alert_cfg_reg_t phy_alert_cfg; // [44:43]
@@ -621,14 +628,14 @@ package flash_ctrl_reg_pkg;
 
   // HW -> register type for core interface
   typedef struct packed {
-    flash_ctrl_hw2reg_intr_state_reg_t intr_state; // [157:146]
-    flash_ctrl_hw2reg_ctrl_regwen_reg_t ctrl_regwen; // [145:145]
-    flash_ctrl_hw2reg_control_reg_t control; // [144:143]
-    flash_ctrl_hw2reg_erase_suspend_reg_t erase_suspend; // [142:141]
-    flash_ctrl_hw2reg_op_status_reg_t op_status; // [140:137]
-    flash_ctrl_hw2reg_status_reg_t status; // [136:127]
-    flash_ctrl_hw2reg_err_code_reg_t err_code; // [126:115]
-    flash_ctrl_hw2reg_fault_status_reg_t fault_status; // [114:99]
+    flash_ctrl_hw2reg_intr_state_reg_t intr_state; // [159:148]
+    flash_ctrl_hw2reg_ctrl_regwen_reg_t ctrl_regwen; // [147:147]
+    flash_ctrl_hw2reg_control_reg_t control; // [146:145]
+    flash_ctrl_hw2reg_erase_suspend_reg_t erase_suspend; // [144:143]
+    flash_ctrl_hw2reg_op_status_reg_t op_status; // [142:139]
+    flash_ctrl_hw2reg_status_reg_t status; // [138:129]
+    flash_ctrl_hw2reg_err_code_reg_t err_code; // [128:117]
+    flash_ctrl_hw2reg_fault_status_reg_t fault_status; // [116:99]
     flash_ctrl_hw2reg_err_addr_reg_t err_addr; // [98:66]
     flash_ctrl_hw2reg_ecc_single_err_cnt_mreg_t [1:0] ecc_single_err_cnt; // [65:48]
     flash_ctrl_hw2reg_ecc_single_err_addr_mreg_t [1:0] ecc_single_err_addr; // [47:6]
@@ -942,7 +949,7 @@ package flash_ctrl_reg_pkg;
     4'b 0001, // index[82] FLASH_CTRL_OP_STATUS
     4'b 0001, // index[83] FLASH_CTRL_STATUS
     4'b 0001, // index[84] FLASH_CTRL_ERR_CODE
-    4'b 0001, // index[85] FLASH_CTRL_FAULT_STATUS
+    4'b 0011, // index[85] FLASH_CTRL_FAULT_STATUS
     4'b 1111, // index[86] FLASH_CTRL_ERR_ADDR
     4'b 0011, // index[87] FLASH_CTRL_ECC_SINGLE_ERR_CNT
     4'b 0111, // index[88] FLASH_CTRL_ECC_SINGLE_ERR_ADDR_0

PATCH_EOF
