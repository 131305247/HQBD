#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv b/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv
index a51a0866aa48c..77efa2240a735 100644
--- a/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv
+++ b/hw/ip/flash_ctrl/rtl/flash_ctrl_lcmgr.sv
@@ -97,32 +97,31 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
   //  2: --
   //  3: --
   //  4: --
-  //  5: |||||||||||||||||||| (55.56%)
-  //  6: |||||||||||||||| (44.44%)
-  //  7: --
-  //  8: --
-  //  9: --
+  //  5: |||||||||||||||||||| (40.00%)
+  //  6: |||||||||||||||| (33.33%)
+  //  7: ||||| (11.11%)
+  //  8: |||||| (13.33%)
+  //  9: | (2.22%)
   // 10: --
+  // 11: --
   //
   // Minimum Hamming distance: 5
-  // Maximum Hamming distance: 6
-  // Minimum Hamming weight: 5
-  // Maximum Hamming weight: 6
+  // Maximum Hamming distance: 9
+  // Minimum Hamming weight: 4
+  // Maximum Hamming weight: 7
   //
-  localparam int StateWidth = 10;
-
-  // progress through and read out the various pieces of content
-  // This FSM should become sparse, especially for StRmaRsp
+  localparam int StateWidth = 11;
   typedef enum logic [StateWidth-1:0] {
-    StIdle          = 10'b1001100110,
-    StReqAddrKey    = 10'b1010101101,
-    StReqDataKey    = 10'b0100110101,
-    StReadSeeds     = 10'b1110010110,
-    StWait          = 10'b1111000001,
-    StEntropyReseed = 10'b0011110011,
-    StRmaWipe       = 10'b0011011100,
-    StRmaRsp        = 10'b0101001111,
-    StInvalid       = 10'b0110101010
+    StIdle          = 11'b01010101111,
+    StReqAddrKey    = 11'b01001110011,
+    StReqDataKey    = 11'b11010000100,
+    StReadSeeds     = 11'b10001010101,
+    StReadEval      = 11'b11110110010,
+    StWait          = 11'b00111101010,
+    StEntropyReseed = 11'b11101001000,
+    StRmaWipe       = 11'b00010011001,
+    StRmaRsp        = 11'b10100100001,
+    StInvalid       = 11'b10100011110
   } lcmgr_state_e;
 
   lcmgr_state_e state_q, state_d;
@@ -399,32 +398,26 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
         info_sel = seed_info_sel;
 
         // we have checked all seeds, proceed
+        addr_cnt_en = rvalid_i;
         if (seed_cnt_q == NumSeeds) begin
           start = 1'b0;
           state_d = StWait;
-
-        // still reading curent seed, increment whenever data returns
-        end else if (!done_i) begin
-          addr_cnt_en = rvalid_i;
-
-        // current seed reading is complete
-        // error is intentionally not used here, as we do not want read seed
-        // failures to stop the software from using flash
-        // When there are upstream failures, the data returned is simply all 1's.
-        // So instead of doing anything explicit, a status is indicated for software.
         end else if (done_i) begin
-          addr_cnt_clr = 1'b1;
-          seed_err_o = 1'b1;
+          seed_err_o = |err_i;
+          state_d = StReadEval;
+        end
+      end // case: StReadSeeds
+
+     StReadEval: begin
+         addr_cnt_clr = 1'b1;
+         state_d = StReadSeeds;
 
-          // we move to the next seed only if current seed is read and validated
-          // if not, flip to validate phase and read seed again
-          if (validate_q) begin
+         if (validate_q) begin
             seed_cnt_en = 1'b1;
             validate_d = 1'b0;
-          end else begin
+         end else begin
             validate_d = 1'b1;
-          end
-        end
+         end
       end
 
       // Waiting for an rma entry command
@@ -609,14 +602,14 @@ module flash_ctrl_lcmgr import flash_ctrl_pkg::*; #(
   // On - no errors
   // Off - errors were observed
   logic [lc_ctrl_pkg::TxWidth-1:0] err_sts_raw_q;
-  assign err_sts_q = lc_ctrl_pkg::lc_tx_t'(state_raw_q);
+  assign err_sts_q = lc_ctrl_pkg::lc_tx_t'(err_sts_raw_q);
   assign err_sts_d = err_sts_set && (err_sts_q != lc_ctrl_pkg::Off) ? lc_ctrl_pkg::Off : err_sts_q;
   // This primitive is used to place a size-only constraint on the flops in order to prevent
   // optimizations. Without this Vivado may infer combo loops. For details, see
   // https://github.com/lowRISC/opentitan/issues/10204
   prim_flop #(
     .Width(lc_ctrl_pkg::TxWidth),
-    .ResetValue(lc_ctrl_pkg::On)
+    .ResetValue(lc_ctrl_pkg::TxWidth'(lc_ctrl_pkg::On))
   ) u_prim_flop_err_sts (
     .clk_i,
     .rst_ni,
diff --git a/hw/ip/prim/rtl/prim_count.sv b/hw/ip/prim/rtl/prim_count.sv
index 7fcbd95004003..0bd65ccf713d8 100644
--- a/hw/ip/prim/rtl/prim_count.sv
+++ b/hw/ip/prim/rtl/prim_count.sv
@@ -67,8 +67,6 @@ module prim_count import prim_count_pkg::*; #(
   logic set_up_cnt;
   assign set_up_cnt = set_i & (CntStyle == DupCnt);
 
-
-  cmp_valid_e cmp_valid;
   logic [CntCopies-1:0][Width-1:0] up_cnt_d, up_cnt_d_buf;
   logic [CntCopies-1:0][Width-1:0] up_cnt_q;
   logic [Width-1:0] max_val;
@@ -77,6 +75,8 @@ module prim_count import prim_count_pkg::*; #(
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
       max_val <= '{default: '1};
+    end else if (clr_i) begin
+      max_val <= '{default: '1};
     end else if (set_i && (CntStyle == CrossCnt)) begin
       max_val <= set_cnt_i;
     end
@@ -111,22 +111,12 @@ module prim_count import prim_count_pkg::*; #(
     logic [Width-1:0] down_cnt;
     logic [Width-1:0] sum;
 
-    always_ff @(posedge clk_i or negedge rst_ni) begin
-      if (!rst_ni) begin
-        cmp_valid <= CmpInvalid;
-      end else if (clr_i) begin
-        cmp_valid <= CmpInvalid;
-      end else if ((cmp_valid == CmpInvalid) && set_i) begin
-        cmp_valid <= CmpValid;
-      end
-    end
-
     // down-count
     always_ff @(posedge clk_i or negedge rst_ni) begin
       if (!rst_ni) begin
-        down_cnt <= '0;
+        down_cnt <= '{default: '1};
       end else if (clr_i) begin
-        down_cnt <= '0;
+        down_cnt <= '{default: '1};
       end else if (set_i) begin
         down_cnt <= set_cnt_i;
       end else if (en_i && (down_cnt > '0)) begin
@@ -140,26 +130,25 @@ module prim_count import prim_count_pkg::*; #(
     assign err   = (max_val != sum) | msb;
 
     `ASSERT(CrossCntErrForward_A,
-            (cmp_valid == CmpValid) && ((down_cnt + up_cnt_q[0]) != {1'b0, max_val}) |-> err_o)
+            ((down_cnt + up_cnt_q[0]) != {1'b0, max_val}) |-> err_o)
     `ASSERT(CrossCntErrBackward_A, err_o |->
-            (cmp_valid == CmpValid) && ((down_cnt + up_cnt_q[0]) != {1'b0, max_val}))
+            ((down_cnt + up_cnt_q[0]) != {1'b0, max_val}))
 
     // Down counter assumption to control underflow
     // We can also constrain the down counter underflow via `down_cnt % step_i == 0`.
     // However, modulo operation can be very complex for formal analysis.
-    `ASSUME(DownCntStepInt_A, cmp_valid == CmpValid |-> down_cnt == 0 || down_cnt >= step_i)
+    `ASSUME(DownCntStepInt_A, down_cnt == 0 || down_cnt >= step_i)
 
     // Up counter assumption to control overflow
       logic [Width:0] unused_cnt;
       assign unused_cnt = up_cnt_q[0] + step_i;
       logic unused_incr_cnt;
-      assign unused_incr_cnt = (cmp_valid == CmpValid) & !clr_i & !set_i;
+      assign unused_incr_cnt = !clr_i & !set_i & en_i;
 
       `ASSUME(UpCntOverFlow_A, unused_incr_cnt && !err |-> ~unused_cnt[Width])
 
   end else if (CntStyle == DupCnt) begin : gen_dup_cnt_hardening
     // duplicate count compare is always valid
-    assign cmp_valid = CmpValid;
     assign cnt_o = up_cnt_q[0];
     assign err   = (up_cnt_q[0] != up_cnt_q[1]);
 
@@ -167,11 +156,7 @@ module prim_count import prim_count_pkg::*; #(
     `ASSERT(DupCntErrBackward_A, err_o |-> up_cnt_q[0] != up_cnt_q[1])
   end
 
-  // If the compare flag is not a valid enum, treat it like an error
-  // If cmp_valid == CmpInvalid we cannot make a valid comparison and thus
-  // don't set err_o (this happens when the down_cnt is cleared to zero)
-  assign err_o = (cmp_valid == CmpValid)   ?  err :
-                 (cmp_valid == CmpInvalid) ?  '0  : 1'b1;
+  assign err_o = err;
 
   // ASSERTIONS AND ASSUMPTIONS
   `ifdef INC_ASSERT
@@ -191,7 +176,7 @@ module prim_count import prim_count_pkg::*; #(
   // Clear and set should not be seen at the same time
   `ASSUME(SimulClrSet_A, clr_i || set_i |-> clr_i != set_i)
 
-  `ASSERT(OutClr_A, clr_i |=> cnt_o == 0)
+  `ASSERT(OutClr_A, clr_i |=> OutSelDnCnt ? &cnt_o : cnt_o == 0)
 
   // When `en_i` is set without `clr_i` and `set_i`, and counter does not reach max/min value,
   // we expect `cnt_o` to increment or decrement base on `step_i`.

PATCH_EOF
