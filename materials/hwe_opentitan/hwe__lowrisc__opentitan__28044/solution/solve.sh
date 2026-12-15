#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip_templates/otp_ctrl/otp_ctrl.core.tpl b/hw/ip_templates/otp_ctrl/otp_ctrl.core.tpl
index 3d2a0ead39a6f..8c92b6a117d35 100644
--- a/hw/ip_templates/otp_ctrl/otp_ctrl.core.tpl
+++ b/hw/ip_templates/otp_ctrl/otp_ctrl.core.tpl
@@ -25,6 +25,7 @@ filesets:
       - lowrisc:prim:secded
       - lowrisc:prim:edn_req
       - lowrisc:prim:sec_anchor
+      - lowrisc:prim:sum_tree
       # TODO(#27347): prim_pkg is deprecated
       - lowrisc:prim:prim_pkg
       - ${instance_vlnv("lowrisc:ip:pwrmgr_pkg")}
diff --git a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_dai.sv b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_dai.sv
index 27c72d08beb8d..1eaa76601e851 100644
--- a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_dai.sv
+++ b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_dai.sv
@@ -200,43 +200,6 @@ module otp_ctrl_dai
   // after digest and write ops.
   assign dai_rdata_o   = (state_q == IdleSt) ? data_q : '0;
 
-  ///////////////////////
-  // Zeroization Check //
-  ///////////////////////
-
-  // The read-out data is is buffered and replicated, then screened for the
-  // zeroization marker. This is only relevant for the `ZEROIZE` command to
-  // prevent exposing scrambled data to software.
-
-  localparam int ZerFanout = 4;
-
-  // Compose several individual MuBis into a larger MuBi. The resulting
-  // value must always be a valid MuBi constant (either `true` or `false`).
-  logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] otp_rdata_post;
-  mubi4_t [ZerFanout-1:0] zeroized_valid_pre;
-  mubi16_t zeroized_valid;
-  for (genvar k = 0; k < ZerFanout; k++) begin : gen_zeroized_valid_pre
-    prim_buf #(
-      .Width(ScrmblBlockWidth)
-    ) u_rdata_buf (
-      .in_i  ( otp_rdata_i       ),
-      .out_o ( otp_rdata_post[k] )
-    );
-
-    // Interleave MuBi4 chunks to a create higher-order MuBis.
-    // Even indices: (MuBi4True, MuBi4False)
-    // Odd indices:  (MuBi4False, MuBi4True)
-    assign zeroized_valid_pre[k] = (check_zeroized_valid(otp_rdata_post[k]) ^~ (k % 2 == 0)) ?
-        MuBi4True : MuBi4False;
-  end
-
-  prim_sec_anchor_buf #(
-    .Width(MuBi16Width)
-  ) u_zeroized_valid_buf (
-    .in_i  ( zeroized_valid_pre ),
-    .out_o ( {zeroized_valid}   )
-  );
-
   always_comb begin : p_fsm
     state_d = state_q;
 
@@ -783,16 +746,8 @@ module otp_ctrl_dai
             state_d = IdleSt;
 
             if (otp_err == NoError) begin
-              if (PartInfo[part_idx].secret) begin
-                // Only release the zeroized fuse when the read out data reaches
-                // the valid threshold.
-                if (mubi16_test_true_strict(zeroized_valid)) begin
-                  data_en = 1'b1;
-                end
-              // For software partitions, the read out data is always released.
-              end else begin
-                data_en = 1'b1;
-              end
+              // Unconditionally release the `countones` value of the zeroized word.
+              data_en = 1'b1;
               // Flop trigger for the affected partition such that it can disable
               // periodic checks that could fail.
               zer_trigs_d[part_idx] = MuBi8True;
@@ -840,7 +795,7 @@ module otp_ctrl_dai
     // Unconditionally jump into the terminal error state when a zeroization
     // indicator takes on an invalid value.
     for (int k = 0; k < NumPart; k++) begin
-      if (mubi8_test_invalid(zer_trigs_o[k]) || mubi16_test_invalid(zeroized_valid)) begin
+      if (mubi8_test_invalid(zer_trigs_o[k])) begin
         state_d = ErrorSt;
         fsm_err_o = 1'b1;
         error_d = FsmStateError;
@@ -967,6 +922,30 @@ module otp_ctrl_dai
   assign addr_calc = {cnt, {$clog2(ScrmblBlockWidth/8){1'b0}}} + addr_base;
   assign otp_addr_o = OtpAddrWidth'(addr_calc >> OtpAddrShift);
 
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
+
+  // Count the number of set bits in the read-out word and release it when the `ZEROIZE` command is
+  // invoked.
+
+  logic [$clog2(ScrmblBlockWidth+1)-1:0] otp_rdata_cnt;
+
+  // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+  // not supported by all tools.
+  prim_sum_tree #(
+    .NumSrc(ScrmblBlockWidth),
+    .Saturate(1'b0),
+    .InWidth(1)
+  ) u_countones (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (otp_rdata_i),
+    .valid_i     ({ScrmblBlockWidth{1'b1}}),
+    .sum_value_o (otp_rdata_cnt),
+    .sum_valid_o ()
+  );
+
   ///////////////
   // Registers //
   ///////////////
@@ -991,7 +970,7 @@ module otp_ctrl_dai
         end else if (data_sel == DaiData) begin
           data_q <= dai_wdata_i;
         end else if (data_sel == ZerData) begin
-           data_q <= countones(otp_rdata_i);
+           data_q <= ScrmblBlockWidth'(otp_rdata_cnt);
         end else begin
           data_q <= otp_rdata_i;
         end
@@ -1010,7 +989,6 @@ module otp_ctrl_dai
     .q_o({zer_trigs_o})
   );
 
-
   ////////////////
   // Assertions //
   ////////////////
diff --git a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_buf.sv b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_buf.sv
index f77aeee8ef49d..3b4b90b34bf30 100644
--- a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_buf.sv
+++ b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_buf.sv
@@ -226,6 +226,10 @@ module otp_ctrl_part_buf
     end
   end
 
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
+
   mubi8_t is_zeroized;
 
   if (Info.zeroizable) begin : gen_zeroizable_part
@@ -237,6 +241,7 @@ module otp_ctrl_part_buf
     // Compose several individual MuBis into a larger MuBi. The resulting
     // value must always be a valid MuBi constant (either `true` or `false`).
     logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
+    logic   [ZerFanout-1:0][$clog2(ScrmblBlockWidth+1)-1:0] zer_mrk_cnt;
     mubi4_t [ZerFanout-1:0] is_zeroized_pre;
 
     for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
@@ -247,10 +252,25 @@ module otp_ctrl_part_buf
         .out_o ( zer_mrk_post[k] )
       );
 
+      // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+      // not supported by all tools.
+      prim_sum_tree #(
+        .NumSrc   ( ScrmblBlockWidth ),
+        .Saturate ( 1'b0             ),
+        .InWidth  ( 1                )
+      ) u_countones (
+        .clk_i       ( clk_i                    ),
+        .rst_ni      ( rst_ni                   ),
+        .values_i    ( zer_mrk_post[k]          ),
+        .valid_i     ( {ScrmblBlockWidth{1'b1}} ),
+        .sum_value_o ( zer_mrk_cnt[k]           ),
+        .sum_valid_o (                          )
+      );
+
       // Interleave MuBi4 chunks to create higher-order MuBis.
       // Even indices: (MuBi4True, MuBi4False)
       // Odd indices:  (MuBi4False, MuBi4True)
-      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_post[k]) ^~ (k % 2 == 0)) ?
+      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_cnt[k]) ^~ (k % 2 == 0)) ?
                                   MuBi4True : MuBi4False;
     end
 
diff --git a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
index 20b9f8b18ddfd..251587dcba9c9 100644
--- a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
+++ b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
@@ -181,39 +181,66 @@ module otp_ctrl_part_unbuf
     end
   end
 
-  // Screen the read out data for the zeroization marker. This is only relevant
-  // to determine whether the partition is zeroized upon initialization.
-
-  localparam int ZerFanout = 2;
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
 
-  // Compose several individual MuBis into a larger MuBi. The resulting
-  // value must always be a valid MuBi constant (either `true` or `false`).
-  logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
-  mubi4_t [ZerFanout-1:0] is_zeroized_pre;
   mubi8_t is_zeroized;
 
-  for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
+  if (Info.zeroizable) begin : gen_zeroizable_part
+    // Screen the read out data for the zeroization marker. This is only relevant
+    // to determine whether the partition is zeroized upon initialization.
+
+    localparam int ZerFanout = 2;
+
+    // Compose several individual MuBis into a larger MuBi. The resulting
+    // value must always be a valid MuBi constant (either `true` or `false`).
+    logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
+    logic   [ZerFanout-1:0][$clog2(ScrmblBlockWidth+1)-1:0] zer_mrk_cnt;
+    mubi4_t [ZerFanout-1:0] is_zeroized_pre;
+
+    for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
+      prim_sec_anchor_buf #(
+        .Width(ScrmblBlockWidth)
+      ) u_rdata_buf (
+        .in_i  ( zer_mrk         ),
+        .out_o ( zer_mrk_post[k] )
+      );
+
+      // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+      // not supported by all tools.
+      prim_sum_tree #(
+        .NumSrc   ( ScrmblBlockWidth ),
+        .Saturate ( 1'b0             ),
+        .InWidth  ( 1                )
+      ) u_countones (
+        .clk_i       ( clk_i                    ),
+        .rst_ni      ( rst_ni                   ),
+        .values_i    ( zer_mrk_post[k]          ),
+        .valid_i     ( {ScrmblBlockWidth{1'b1}} ),
+        .sum_value_o ( zer_mrk_cnt[k]           ),
+        .sum_valid_o (                          )
+      );
+
+      // Interleave MuBi4 chunks to create higher-order MuBis.
+      // Even indices: (MuBi4True, MuBi4False)
+      // Odd indices:  (MuBi4False, MuBi4True)
+      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_cnt[k]) ^~ (k % 2 == 0)) ?
+                                  MuBi4True : MuBi4False;
+    end
+
     prim_sec_anchor_buf #(
-      .Width(ScrmblBlockWidth)
-    ) u_rdata_buf (
-      .in_i  ( zer_mrk         ),
-      .out_o ( zer_mrk_post[k] )
+      .Width(MuBi8Width)
+    ) u_is_zeroized_buf (
+      .in_i  ( is_zeroized_pre ),
+      .out_o ( {is_zeroized}   )
     );
-
-    // Interleave MuBi4 chunks to create higher-order MuBis.
-    // Even indices: (MuBi4True, MuBi4False)
-    // Odd indices:  (MuBi4False, MuBi4True)
-    assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_post[k]) ^~ (k % 2 == 0)) ?
-                                MuBi4True : MuBi4False;
+  end else begin : gen_not_zeroizable_part
+    logic unused_bits;
+    assign unused_bits = ^zer_mrk;
+    assign is_zeroized = MuBi8False;
   end
 
-  prim_sec_anchor_buf #(
-    .Width(MuBi8Width)
-  ) u_is_zeroized_buf (
-    .in_i  ( is_zeroized_pre ),
-    .out_o ( {is_zeroized}   )
-  );
-
   prim_mubi8_sender #(
     .AsyncOn(0)
   ) u_is_zeroized_sender (
diff --git a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv.tpl b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv.tpl
index 732095199bdab..709cc68ae5c4e 100644
--- a/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv.tpl
+++ b/hw/ip_templates/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv.tpl
@@ -86,19 +86,9 @@ package otp_ctrl_top_specific_pkg;
   // stuck-at-0 bits.
   parameter int unsigned ZeroizationValidBound = ScrmblBlockWidth - 6; // 90.625%
 
-  // Count the number of set bits in a word. Effectively implements `$countones` which is not
-  // supported by all tools.
-  function automatic logic [ScrmblBlockWidth-1:0] countones(logic [ScrmblBlockWidth-1:0] word);
-    logic [ScrmblBlockWidth-1:0] count = '0;
-    for (int i = 0; i < ScrmblBlockWidth; i++) begin
-      count = count + word[i];
-    end
-    return count;
-  endfunction : countones
-
   // Check if the zeroization marker fulfills the zeroization criterion.
-  function automatic logic check_zeroized_valid(logic [ScrmblBlockWidth-1:0] word);
-    return countones(word) >= ZeroizationValidBound;
+  function automatic logic check_zeroized_valid(logic [$clog2(ScrmblBlockWidth+1)-1:0] count);
+    return count >= ZeroizationValidBound;
   endfunction : check_zeroized_valid
 
   ////////////////////////////////
diff --git a/hw/top_darjeeling/ip_autogen/otp_ctrl/otp_ctrl.core b/hw/top_darjeeling/ip_autogen/otp_ctrl/otp_ctrl.core
index d5acbece6febd..719f2fc5d3209 100644
--- a/hw/top_darjeeling/ip_autogen/otp_ctrl/otp_ctrl.core
+++ b/hw/top_darjeeling/ip_autogen/otp_ctrl/otp_ctrl.core
@@ -25,6 +25,7 @@ filesets:
       - lowrisc:prim:secded
       - lowrisc:prim:edn_req
       - lowrisc:prim:sec_anchor
+      - lowrisc:prim:sum_tree
       # TODO(#27347): prim_pkg is deprecated
       - lowrisc:prim:prim_pkg
       - lowrisc:darjeeling_ip:pwrmgr_pkg
diff --git a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv
index 27c72d08beb8d..1eaa76601e851 100644
--- a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv
+++ b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv
@@ -200,43 +200,6 @@ module otp_ctrl_dai
   // after digest and write ops.
   assign dai_rdata_o   = (state_q == IdleSt) ? data_q : '0;
 
-  ///////////////////////
-  // Zeroization Check //
-  ///////////////////////
-
-  // The read-out data is is buffered and replicated, then screened for the
-  // zeroization marker. This is only relevant for the `ZEROIZE` command to
-  // prevent exposing scrambled data to software.
-
-  localparam int ZerFanout = 4;
-
-  // Compose several individual MuBis into a larger MuBi. The resulting
-  // value must always be a valid MuBi constant (either `true` or `false`).
-  logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] otp_rdata_post;
-  mubi4_t [ZerFanout-1:0] zeroized_valid_pre;
-  mubi16_t zeroized_valid;
-  for (genvar k = 0; k < ZerFanout; k++) begin : gen_zeroized_valid_pre
-    prim_buf #(
-      .Width(ScrmblBlockWidth)
-    ) u_rdata_buf (
-      .in_i  ( otp_rdata_i       ),
-      .out_o ( otp_rdata_post[k] )
-    );
-
-    // Interleave MuBi4 chunks to a create higher-order MuBis.
-    // Even indices: (MuBi4True, MuBi4False)
-    // Odd indices:  (MuBi4False, MuBi4True)
-    assign zeroized_valid_pre[k] = (check_zeroized_valid(otp_rdata_post[k]) ^~ (k % 2 == 0)) ?
-        MuBi4True : MuBi4False;
-  end
-
-  prim_sec_anchor_buf #(
-    .Width(MuBi16Width)
-  ) u_zeroized_valid_buf (
-    .in_i  ( zeroized_valid_pre ),
-    .out_o ( {zeroized_valid}   )
-  );
-
   always_comb begin : p_fsm
     state_d = state_q;
 
@@ -783,16 +746,8 @@ module otp_ctrl_dai
             state_d = IdleSt;
 
             if (otp_err == NoError) begin
-              if (PartInfo[part_idx].secret) begin
-                // Only release the zeroized fuse when the read out data reaches
-                // the valid threshold.
-                if (mubi16_test_true_strict(zeroized_valid)) begin
-                  data_en = 1'b1;
-                end
-              // For software partitions, the read out data is always released.
-              end else begin
-                data_en = 1'b1;
-              end
+              // Unconditionally release the `countones` value of the zeroized word.
+              data_en = 1'b1;
               // Flop trigger for the affected partition such that it can disable
               // periodic checks that could fail.
               zer_trigs_d[part_idx] = MuBi8True;
@@ -840,7 +795,7 @@ module otp_ctrl_dai
     // Unconditionally jump into the terminal error state when a zeroization
     // indicator takes on an invalid value.
     for (int k = 0; k < NumPart; k++) begin
-      if (mubi8_test_invalid(zer_trigs_o[k]) || mubi16_test_invalid(zeroized_valid)) begin
+      if (mubi8_test_invalid(zer_trigs_o[k])) begin
         state_d = ErrorSt;
         fsm_err_o = 1'b1;
         error_d = FsmStateError;
@@ -967,6 +922,30 @@ module otp_ctrl_dai
   assign addr_calc = {cnt, {$clog2(ScrmblBlockWidth/8){1'b0}}} + addr_base;
   assign otp_addr_o = OtpAddrWidth'(addr_calc >> OtpAddrShift);
 
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
+
+  // Count the number of set bits in the read-out word and release it when the `ZEROIZE` command is
+  // invoked.
+
+  logic [$clog2(ScrmblBlockWidth+1)-1:0] otp_rdata_cnt;
+
+  // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+  // not supported by all tools.
+  prim_sum_tree #(
+    .NumSrc(ScrmblBlockWidth),
+    .Saturate(1'b0),
+    .InWidth(1)
+  ) u_countones (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (otp_rdata_i),
+    .valid_i     ({ScrmblBlockWidth{1'b1}}),
+    .sum_value_o (otp_rdata_cnt),
+    .sum_valid_o ()
+  );
+
   ///////////////
   // Registers //
   ///////////////
@@ -991,7 +970,7 @@ module otp_ctrl_dai
         end else if (data_sel == DaiData) begin
           data_q <= dai_wdata_i;
         end else if (data_sel == ZerData) begin
-           data_q <= countones(otp_rdata_i);
+           data_q <= ScrmblBlockWidth'(otp_rdata_cnt);
         end else begin
           data_q <= otp_rdata_i;
         end
@@ -1010,7 +989,6 @@ module otp_ctrl_dai
     .q_o({zer_trigs_o})
   );
 
-
   ////////////////
   // Assertions //
   ////////////////
diff --git a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv
index f77aeee8ef49d..3b4b90b34bf30 100644
--- a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv
+++ b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv
@@ -226,6 +226,10 @@ module otp_ctrl_part_buf
     end
   end
 
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
+
   mubi8_t is_zeroized;
 
   if (Info.zeroizable) begin : gen_zeroizable_part
@@ -237,6 +241,7 @@ module otp_ctrl_part_buf
     // Compose several individual MuBis into a larger MuBi. The resulting
     // value must always be a valid MuBi constant (either `true` or `false`).
     logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
+    logic   [ZerFanout-1:0][$clog2(ScrmblBlockWidth+1)-1:0] zer_mrk_cnt;
     mubi4_t [ZerFanout-1:0] is_zeroized_pre;
 
     for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
@@ -247,10 +252,25 @@ module otp_ctrl_part_buf
         .out_o ( zer_mrk_post[k] )
       );
 
+      // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+      // not supported by all tools.
+      prim_sum_tree #(
+        .NumSrc   ( ScrmblBlockWidth ),
+        .Saturate ( 1'b0             ),
+        .InWidth  ( 1                )
+      ) u_countones (
+        .clk_i       ( clk_i                    ),
+        .rst_ni      ( rst_ni                   ),
+        .values_i    ( zer_mrk_post[k]          ),
+        .valid_i     ( {ScrmblBlockWidth{1'b1}} ),
+        .sum_value_o ( zer_mrk_cnt[k]           ),
+        .sum_valid_o (                          )
+      );
+
       // Interleave MuBi4 chunks to create higher-order MuBis.
       // Even indices: (MuBi4True, MuBi4False)
       // Odd indices:  (MuBi4False, MuBi4True)
-      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_post[k]) ^~ (k % 2 == 0)) ?
+      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_cnt[k]) ^~ (k % 2 == 0)) ?
                                   MuBi4True : MuBi4False;
     end
 
diff --git a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
index 20b9f8b18ddfd..251587dcba9c9 100644
--- a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
+++ b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
@@ -181,39 +181,66 @@ module otp_ctrl_part_unbuf
     end
   end
 
-  // Screen the read out data for the zeroization marker. This is only relevant
-  // to determine whether the partition is zeroized upon initialization.
-
-  localparam int ZerFanout = 2;
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
 
-  // Compose several individual MuBis into a larger MuBi. The resulting
-  // value must always be a valid MuBi constant (either `true` or `false`).
-  logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
-  mubi4_t [ZerFanout-1:0] is_zeroized_pre;
   mubi8_t is_zeroized;
 
-  for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
+  if (Info.zeroizable) begin : gen_zeroizable_part
+    // Screen the read out data for the zeroization marker. This is only relevant
+    // to determine whether the partition is zeroized upon initialization.
+
+    localparam int ZerFanout = 2;
+
+    // Compose several individual MuBis into a larger MuBi. The resulting
+    // value must always be a valid MuBi constant (either `true` or `false`).
+    logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
+    logic   [ZerFanout-1:0][$clog2(ScrmblBlockWidth+1)-1:0] zer_mrk_cnt;
+    mubi4_t [ZerFanout-1:0] is_zeroized_pre;
+
+    for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
+      prim_sec_anchor_buf #(
+        .Width(ScrmblBlockWidth)
+      ) u_rdata_buf (
+        .in_i  ( zer_mrk         ),
+        .out_o ( zer_mrk_post[k] )
+      );
+
+      // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+      // not supported by all tools.
+      prim_sum_tree #(
+        .NumSrc   ( ScrmblBlockWidth ),
+        .Saturate ( 1'b0             ),
+        .InWidth  ( 1                )
+      ) u_countones (
+        .clk_i       ( clk_i                    ),
+        .rst_ni      ( rst_ni                   ),
+        .values_i    ( zer_mrk_post[k]          ),
+        .valid_i     ( {ScrmblBlockWidth{1'b1}} ),
+        .sum_value_o ( zer_mrk_cnt[k]           ),
+        .sum_valid_o (                          )
+      );
+
+      // Interleave MuBi4 chunks to create higher-order MuBis.
+      // Even indices: (MuBi4True, MuBi4False)
+      // Odd indices:  (MuBi4False, MuBi4True)
+      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_cnt[k]) ^~ (k % 2 == 0)) ?
+                                  MuBi4True : MuBi4False;
+    end
+
     prim_sec_anchor_buf #(
-      .Width(ScrmblBlockWidth)
-    ) u_rdata_buf (
-      .in_i  ( zer_mrk         ),
-      .out_o ( zer_mrk_post[k] )
+      .Width(MuBi8Width)
+    ) u_is_zeroized_buf (
+      .in_i  ( is_zeroized_pre ),
+      .out_o ( {is_zeroized}   )
     );
-
-    // Interleave MuBi4 chunks to create higher-order MuBis.
-    // Even indices: (MuBi4True, MuBi4False)
-    // Odd indices:  (MuBi4False, MuBi4True)
-    assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_post[k]) ^~ (k % 2 == 0)) ?
-                                MuBi4True : MuBi4False;
+  end else begin : gen_not_zeroizable_part
+    logic unused_bits;
+    assign unused_bits = ^zer_mrk;
+    assign is_zeroized = MuBi8False;
   end
 
-  prim_sec_anchor_buf #(
-    .Width(MuBi8Width)
-  ) u_is_zeroized_buf (
-    .in_i  ( is_zeroized_pre ),
-    .out_o ( {is_zeroized}   )
-  );
-
   prim_mubi8_sender #(
     .AsyncOn(0)
   ) u_is_zeroized_sender (
diff --git a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv
index 34f35b8b02849..b548b60e14c26 100644
--- a/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv
+++ b/hw/top_darjeeling/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv
@@ -86,19 +86,9 @@ package otp_ctrl_top_specific_pkg;
   // stuck-at-0 bits.
   parameter int unsigned ZeroizationValidBound = ScrmblBlockWidth - 6; // 90.625%
 
-  // Count the number of set bits in a word. Effectively implements `$countones` which is not
-  // supported by all tools.
-  function automatic logic [ScrmblBlockWidth-1:0] countones(logic [ScrmblBlockWidth-1:0] word);
-    logic [ScrmblBlockWidth-1:0] count = '0;
-    for (int i = 0; i < ScrmblBlockWidth; i++) begin
-      count = count + word[i];
-    end
-    return count;
-  endfunction : countones
-
   // Check if the zeroization marker fulfills the zeroization criterion.
-  function automatic logic check_zeroized_valid(logic [ScrmblBlockWidth-1:0] word);
-    return countones(word) >= ZeroizationValidBound;
+  function automatic logic check_zeroized_valid(logic [$clog2(ScrmblBlockWidth+1)-1:0] count);
+    return count >= ZeroizationValidBound;
   endfunction : check_zeroized_valid
 
   ////////////////////////////////
diff --git a/hw/top_earlgrey/ip_autogen/otp_ctrl/otp_ctrl.core b/hw/top_earlgrey/ip_autogen/otp_ctrl/otp_ctrl.core
index f4a5a62f47e0f..bc45b73564072 100644
--- a/hw/top_earlgrey/ip_autogen/otp_ctrl/otp_ctrl.core
+++ b/hw/top_earlgrey/ip_autogen/otp_ctrl/otp_ctrl.core
@@ -25,6 +25,7 @@ filesets:
       - lowrisc:prim:secded
       - lowrisc:prim:edn_req
       - lowrisc:prim:sec_anchor
+      - lowrisc:prim:sum_tree
       # TODO(#27347): prim_pkg is deprecated
       - lowrisc:prim:prim_pkg
       - lowrisc:earlgrey_ip:pwrmgr_pkg
diff --git a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv
index 27c72d08beb8d..1eaa76601e851 100644
--- a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv
+++ b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_dai.sv
@@ -200,43 +200,6 @@ module otp_ctrl_dai
   // after digest and write ops.
   assign dai_rdata_o   = (state_q == IdleSt) ? data_q : '0;
 
-  ///////////////////////
-  // Zeroization Check //
-  ///////////////////////
-
-  // The read-out data is is buffered and replicated, then screened for the
-  // zeroization marker. This is only relevant for the `ZEROIZE` command to
-  // prevent exposing scrambled data to software.
-
-  localparam int ZerFanout = 4;
-
-  // Compose several individual MuBis into a larger MuBi. The resulting
-  // value must always be a valid MuBi constant (either `true` or `false`).
-  logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] otp_rdata_post;
-  mubi4_t [ZerFanout-1:0] zeroized_valid_pre;
-  mubi16_t zeroized_valid;
-  for (genvar k = 0; k < ZerFanout; k++) begin : gen_zeroized_valid_pre
-    prim_buf #(
-      .Width(ScrmblBlockWidth)
-    ) u_rdata_buf (
-      .in_i  ( otp_rdata_i       ),
-      .out_o ( otp_rdata_post[k] )
-    );
-
-    // Interleave MuBi4 chunks to a create higher-order MuBis.
-    // Even indices: (MuBi4True, MuBi4False)
-    // Odd indices:  (MuBi4False, MuBi4True)
-    assign zeroized_valid_pre[k] = (check_zeroized_valid(otp_rdata_post[k]) ^~ (k % 2 == 0)) ?
-        MuBi4True : MuBi4False;
-  end
-
-  prim_sec_anchor_buf #(
-    .Width(MuBi16Width)
-  ) u_zeroized_valid_buf (
-    .in_i  ( zeroized_valid_pre ),
-    .out_o ( {zeroized_valid}   )
-  );
-
   always_comb begin : p_fsm
     state_d = state_q;
 
@@ -783,16 +746,8 @@ module otp_ctrl_dai
             state_d = IdleSt;
 
             if (otp_err == NoError) begin
-              if (PartInfo[part_idx].secret) begin
-                // Only release the zeroized fuse when the read out data reaches
-                // the valid threshold.
-                if (mubi16_test_true_strict(zeroized_valid)) begin
-                  data_en = 1'b1;
-                end
-              // For software partitions, the read out data is always released.
-              end else begin
-                data_en = 1'b1;
-              end
+              // Unconditionally release the `countones` value of the zeroized word.
+              data_en = 1'b1;
               // Flop trigger for the affected partition such that it can disable
               // periodic checks that could fail.
               zer_trigs_d[part_idx] = MuBi8True;
@@ -840,7 +795,7 @@ module otp_ctrl_dai
     // Unconditionally jump into the terminal error state when a zeroization
     // indicator takes on an invalid value.
     for (int k = 0; k < NumPart; k++) begin
-      if (mubi8_test_invalid(zer_trigs_o[k]) || mubi16_test_invalid(zeroized_valid)) begin
+      if (mubi8_test_invalid(zer_trigs_o[k])) begin
         state_d = ErrorSt;
         fsm_err_o = 1'b1;
         error_d = FsmStateError;
@@ -967,6 +922,30 @@ module otp_ctrl_dai
   assign addr_calc = {cnt, {$clog2(ScrmblBlockWidth/8){1'b0}}} + addr_base;
   assign otp_addr_o = OtpAddrWidth'(addr_calc >> OtpAddrShift);
 
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
+
+  // Count the number of set bits in the read-out word and release it when the `ZEROIZE` command is
+  // invoked.
+
+  logic [$clog2(ScrmblBlockWidth+1)-1:0] otp_rdata_cnt;
+
+  // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+  // not supported by all tools.
+  prim_sum_tree #(
+    .NumSrc(ScrmblBlockWidth),
+    .Saturate(1'b0),
+    .InWidth(1)
+  ) u_countones (
+    .clk_i       (clk_i),
+    .rst_ni      (rst_ni),
+    .values_i    (otp_rdata_i),
+    .valid_i     ({ScrmblBlockWidth{1'b1}}),
+    .sum_value_o (otp_rdata_cnt),
+    .sum_valid_o ()
+  );
+
   ///////////////
   // Registers //
   ///////////////
@@ -991,7 +970,7 @@ module otp_ctrl_dai
         end else if (data_sel == DaiData) begin
           data_q <= dai_wdata_i;
         end else if (data_sel == ZerData) begin
-           data_q <= countones(otp_rdata_i);
+           data_q <= ScrmblBlockWidth'(otp_rdata_cnt);
         end else begin
           data_q <= otp_rdata_i;
         end
@@ -1010,7 +989,6 @@ module otp_ctrl_dai
     .q_o({zer_trigs_o})
   );
 
-
   ////////////////
   // Assertions //
   ////////////////
diff --git a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv
index f77aeee8ef49d..3b4b90b34bf30 100644
--- a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv
+++ b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_buf.sv
@@ -226,6 +226,10 @@ module otp_ctrl_part_buf
     end
   end
 
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
+
   mubi8_t is_zeroized;
 
   if (Info.zeroizable) begin : gen_zeroizable_part
@@ -237,6 +241,7 @@ module otp_ctrl_part_buf
     // Compose several individual MuBis into a larger MuBi. The resulting
     // value must always be a valid MuBi constant (either `true` or `false`).
     logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
+    logic   [ZerFanout-1:0][$clog2(ScrmblBlockWidth+1)-1:0] zer_mrk_cnt;
     mubi4_t [ZerFanout-1:0] is_zeroized_pre;
 
     for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
@@ -247,10 +252,25 @@ module otp_ctrl_part_buf
         .out_o ( zer_mrk_post[k] )
       );
 
+      // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+      // not supported by all tools.
+      prim_sum_tree #(
+        .NumSrc   ( ScrmblBlockWidth ),
+        .Saturate ( 1'b0             ),
+        .InWidth  ( 1                )
+      ) u_countones (
+        .clk_i       ( clk_i                    ),
+        .rst_ni      ( rst_ni                   ),
+        .values_i    ( zer_mrk_post[k]          ),
+        .valid_i     ( {ScrmblBlockWidth{1'b1}} ),
+        .sum_value_o ( zer_mrk_cnt[k]           ),
+        .sum_valid_o (                          )
+      );
+
       // Interleave MuBi4 chunks to create higher-order MuBis.
       // Even indices: (MuBi4True, MuBi4False)
       // Odd indices:  (MuBi4False, MuBi4True)
-      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_post[k]) ^~ (k % 2 == 0)) ?
+      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_cnt[k]) ^~ (k % 2 == 0)) ?
                                   MuBi4True : MuBi4False;
     end
 
diff --git a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
index 20b9f8b18ddfd..251587dcba9c9 100644
--- a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
+++ b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_part_unbuf.sv
@@ -181,39 +181,66 @@ module otp_ctrl_part_unbuf
     end
   end
 
-  // Screen the read out data for the zeroization marker. This is only relevant
-  // to determine whether the partition is zeroized upon initialization.
-
-  localparam int ZerFanout = 2;
+  ///////////////////////
+  // Zeroization Logic //
+  ///////////////////////
 
-  // Compose several individual MuBis into a larger MuBi. The resulting
-  // value must always be a valid MuBi constant (either `true` or `false`).
-  logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
-  mubi4_t [ZerFanout-1:0] is_zeroized_pre;
   mubi8_t is_zeroized;
 
-  for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
+  if (Info.zeroizable) begin : gen_zeroizable_part
+    // Screen the read out data for the zeroization marker. This is only relevant
+    // to determine whether the partition is zeroized upon initialization.
+
+    localparam int ZerFanout = 2;
+
+    // Compose several individual MuBis into a larger MuBi. The resulting
+    // value must always be a valid MuBi constant (either `true` or `false`).
+    logic   [ZerFanout-1:0][ScrmblBlockWidth-1:0] zer_mrk_post;
+    logic   [ZerFanout-1:0][$clog2(ScrmblBlockWidth+1)-1:0] zer_mrk_cnt;
+    mubi4_t [ZerFanout-1:0] is_zeroized_pre;
+
+    for (genvar k = 0; k < ZerFanout; k++) begin : gen_is_zeroized_pre
+      prim_sec_anchor_buf #(
+        .Width(ScrmblBlockWidth)
+      ) u_rdata_buf (
+        .in_i  ( zer_mrk         ),
+        .out_o ( zer_mrk_post[k] )
+      );
+
+      // Use the `prim_sum_tree` primitive to emulate the SystemVerilog function $countones which is
+      // not supported by all tools.
+      prim_sum_tree #(
+        .NumSrc   ( ScrmblBlockWidth ),
+        .Saturate ( 1'b0             ),
+        .InWidth  ( 1                )
+      ) u_countones (
+        .clk_i       ( clk_i                    ),
+        .rst_ni      ( rst_ni                   ),
+        .values_i    ( zer_mrk_post[k]          ),
+        .valid_i     ( {ScrmblBlockWidth{1'b1}} ),
+        .sum_value_o ( zer_mrk_cnt[k]           ),
+        .sum_valid_o (                          )
+      );
+
+      // Interleave MuBi4 chunks to create higher-order MuBis.
+      // Even indices: (MuBi4True, MuBi4False)
+      // Odd indices:  (MuBi4False, MuBi4True)
+      assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_cnt[k]) ^~ (k % 2 == 0)) ?
+                                  MuBi4True : MuBi4False;
+    end
+
     prim_sec_anchor_buf #(
-      .Width(ScrmblBlockWidth)
-    ) u_rdata_buf (
-      .in_i  ( zer_mrk         ),
-      .out_o ( zer_mrk_post[k] )
+      .Width(MuBi8Width)
+    ) u_is_zeroized_buf (
+      .in_i  ( is_zeroized_pre ),
+      .out_o ( {is_zeroized}   )
     );
-
-    // Interleave MuBi4 chunks to create higher-order MuBis.
-    // Even indices: (MuBi4True, MuBi4False)
-    // Odd indices:  (MuBi4False, MuBi4True)
-    assign is_zeroized_pre[k] = (check_zeroized_valid(zer_mrk_post[k]) ^~ (k % 2 == 0)) ?
-                                MuBi4True : MuBi4False;
+  end else begin : gen_not_zeroizable_part
+    logic unused_bits;
+    assign unused_bits = ^zer_mrk;
+    assign is_zeroized = MuBi8False;
   end
 
-  prim_sec_anchor_buf #(
-    .Width(MuBi8Width)
-  ) u_is_zeroized_buf (
-    .in_i  ( is_zeroized_pre ),
-    .out_o ( {is_zeroized}   )
-  );
-
   prim_mubi8_sender #(
     .AsyncOn(0)
   ) u_is_zeroized_sender (
diff --git a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv
index 495525629d360..3435e864429b3 100644
--- a/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv
+++ b/hw/top_earlgrey/ip_autogen/otp_ctrl/rtl/otp_ctrl_top_specific_pkg.sv
@@ -86,19 +86,9 @@ package otp_ctrl_top_specific_pkg;
   // stuck-at-0 bits.
   parameter int unsigned ZeroizationValidBound = ScrmblBlockWidth - 6; // 90.625%
 
-  // Count the number of set bits in a word. Effectively implements `$countones` which is not
-  // supported by all tools.
-  function automatic logic [ScrmblBlockWidth-1:0] countones(logic [ScrmblBlockWidth-1:0] word);
-    logic [ScrmblBlockWidth-1:0] count = '0;
-    for (int i = 0; i < ScrmblBlockWidth; i++) begin
-      count = count + word[i];
-    end
-    return count;
-  endfunction : countones
-
   // Check if the zeroization marker fulfills the zeroization criterion.
-  function automatic logic check_zeroized_valid(logic [ScrmblBlockWidth-1:0] word);
-    return countones(word) >= ZeroizationValidBound;
+  function automatic logic check_zeroized_valid(logic [$clog2(ScrmblBlockWidth+1)-1:0] count);
+    return count >= ZeroizationValidBound;
   endfunction : check_zeroized_valid
 
   ////////////////////////////////

PATCH_EOF
