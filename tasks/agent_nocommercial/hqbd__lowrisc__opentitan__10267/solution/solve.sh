#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/adc_ctrl/rtl/adc_ctrl_core.sv b/hw/ip/adc_ctrl/rtl/adc_ctrl_core.sv
index aa9e646d49f65..ec3edaaa59f1f 100644
--- a/hw/ip/adc_ctrl/rtl/adc_ctrl_core.sv
+++ b/hw/ip/adc_ctrl/rtl/adc_ctrl_core.sv
@@ -179,7 +179,6 @@ module adc_ctrl_core import adc_ctrl_reg_pkg::* ; (
   // Assertions
   //////////////////////
 
-  `ASSERT_INIT(MaxFilters_A, NumAdcFilter <= 32)
-  `ASSERT(OneHotMatch_A, adc_ctrl_done |-> $onehot0(match_pulse))
+  `ASSERT(MaxFilters_A, NumAdcFilter <= 32, clk_aon_i, !rst_aon_ni)
 
 endmodule
diff --git a/hw/ip/adc_ctrl/rtl/adc_ctrl_fsm.sv b/hw/ip/adc_ctrl/rtl/adc_ctrl_fsm.sv
index 38a79db5c67b6..a3699d9ca32f4 100644
--- a/hw/ip/adc_ctrl/rtl/adc_ctrl_fsm.sv
+++ b/hw/ip/adc_ctrl/rtl/adc_ctrl_fsm.sv
@@ -177,6 +177,7 @@ module adc_ctrl_fsm
 
   assign any_fst_lp_match = |fst_lp_match;
 
+  logic ld_match;
   always_ff @(posedge clk_aon_i or negedge rst_aon_ni) begin
     if (!rst_aon_ni) begin
         adc_ctrl_match_q  <= '0;
@@ -184,12 +185,21 @@ module adc_ctrl_fsm
     else if (cfg_fsm_rst_i) begin
         adc_ctrl_match_q  <= '0;
     end
-    else if ((fsm_state_q == LP_EVAL) || (fsm_state_q == NP_EVAL)) begin
+    else if (ld_match) begin
         adc_ctrl_match_q  <= adc_ctrl_match_i;
     end
   end
 
-  assign stay_match = any_fst_lp_match || (adc_ctrl_match_i == adc_ctrl_match_q);
+  // if current match is non-zero
+  // match is previous was 0
+  // match if same as previous match
+  logic np_match;
+  assign np_match = |adc_ctrl_match_i &
+                    ((adc_ctrl_match_i == adc_ctrl_match_q) |
+                    ~|adc_ctrl_match_q);
+
+  assign stay_match = any_fst_lp_match |
+                      np_match;
 
   always_ff @(posedge clk_aon_i or negedge rst_aon_ni) begin
     if (!rst_aon_ni) begin
@@ -217,6 +227,7 @@ module adc_ctrl_fsm
     np_sample_cnt_en = 1'b0;
     adc_ctrl_done_o = 1'b0;
     oneshot_done_o = 1'b0;
+    ld_match = 1'b0;
 
     unique case (fsm_state_q)
       PWRDN: begin
@@ -307,14 +318,15 @@ module adc_ctrl_fsm
         adc_pd_o = 1'b0;
         // do not transition forward until handshake with ADC is complete
         if (!adc_d_val_i) begin
-          if ((lp_sample_cnt_q != cfg_lp_sample_cnt_i) && (stay_match == 1'b1)) begin
+          ld_match = 1'b1;
+          if ((lp_sample_cnt_q < cfg_lp_sample_cnt_i) && stay_match) begin
             fsm_state_d = LP_SLP;
           end
-          else if ((lp_sample_cnt_q != cfg_lp_sample_cnt_i) && (stay_match != 1'b1)) begin
+          else if (!stay_match) begin
             fsm_state_d = LP_SLP;
             lp_sample_cnt_clr = 1'b1;
           end
-          else if ((lp_sample_cnt_q == cfg_lp_sample_cnt_i) && (stay_match == 1'b1)) begin
+          else if ((lp_sample_cnt_q == cfg_lp_sample_cnt_i) && stay_match) begin
             fsm_state_d = NP_0;
             lp_sample_cnt_clr = 1'b1;
           end
@@ -372,14 +384,15 @@ module adc_ctrl_fsm
 
         // do not transition forward until handshake with ADC is complete
         if (!adc_d_val_i) begin
-          if ((np_sample_cnt_q != cfg_np_sample_cnt_i) && (stay_match == 1'b1)) begin
+          ld_match = 1'b1;
+          if ((np_sample_cnt_q < cfg_np_sample_cnt_i) && stay_match) begin
             fsm_state_d = NP_0;
           end
-          else if ((np_sample_cnt_q != cfg_np_sample_cnt_i) && (stay_match != 1'b1)) begin
+          else if (!stay_match) begin
             fsm_state_d = NP_0;
             np_sample_cnt_clr = 1'b1;
           end
-          else if ((np_sample_cnt_q == cfg_np_sample_cnt_i) && (stay_match == 1'b1)) begin
+          else if ((np_sample_cnt_q == cfg_np_sample_cnt_i) && stay_match) begin
             fsm_state_d = NP_DONE;
             np_sample_cnt_clr = 1'b1;
             adc_ctrl_done_o = 1'b1;
@@ -398,5 +411,7 @@ module adc_ctrl_fsm
     endcase
   end
 
+   `ASSERT(NpCntCheckClr_A, ld_match & $rose(stay_match) |->
+     (np_sample_cnt_q == '0), clk_aon_i, !rst_aon_ni)
 
 endmodule

PATCH_EOF
