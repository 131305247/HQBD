#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/aes/rtl/aes_cipher_control.sv b/hw/ip/aes/rtl/aes_cipher_control.sv
index 7cd503abbf907..7af6724424af1 100644
--- a/hw/ip/aes/rtl/aes_cipher_control.sv
+++ b/hw/ip/aes/rtl/aes_cipher_control.sv
@@ -41,6 +41,7 @@ module aes_cipher_control import aes_pkg::*;
   input  logic                    mux_sel_err_i,
   input  logic                    sp_enc_err_i,
   input  logic                    op_err_i,
+  input  logic                    alert_fatal_i,
   output logic                    alert_o,
 
   // Control signals for masking PRNG
@@ -72,12 +73,7 @@ module aes_cipher_control import aes_pkg::*;
 );
 
   // Signals
-  logic                          [3:0] rnd_ctr_d, rnd_ctr_q;
-  logic                          [3:0] rnd_ctr_rem_d, rnd_ctr_rem_q;
-  logic                          [3:0] rnd_ctr_sum;
-  logic                          [3:0] num_rounds_d, num_rounds_q;
-  logic                                rnd_ctr_parity, rnd_ctr_parity_d, rnd_ctr_parity_q;
-  logic                                rnd_ctr_err, rnd_ctr_err_sum, rnd_ctr_err_parity;
+  logic                          [3:0] rnd_ctr;
   sp2v_e                               crypt_d, crypt_q;
   sp2v_e                               dec_key_gen_d, dec_key_gen_q;
   logic                                prng_reseed_d, prng_reseed_q;
@@ -92,6 +88,7 @@ module aes_cipher_control import aes_pkg::*;
   logic                                mux_sel_err;
   logic                                mr_err;
   logic                                sp_enc_err;
+  logic                                rnd_ctr_err;
 
   // Sparsified FSM signals. These are needed for connecting the individual bits of the Sp2V
   // signals to the single-rail FSMs.
@@ -131,9 +128,7 @@ module aes_cipher_control import aes_pkg::*;
   key_words_sel_e [Sp2VWidth-1:0]      mr_key_words_sel;
   round_key_sel_e [Sp2VWidth-1:0]      mr_round_key_sel;
 
-  logic           [Sp2VWidth-1:0][3:0] mr_rnd_ctr_d;
-  logic           [Sp2VWidth-1:0][3:0] mr_rnd_ctr_rem_d;
-  logic           [Sp2VWidth-1:0][3:0] mr_num_rounds_d;
+  logic           [Sp2VWidth-1:0][3:0] mr_rnd_ctr;
 
   /////////
   // FSM //
@@ -178,6 +173,7 @@ module aes_cipher_control import aes_pkg::*;
         .sp_enc_err_i          ( sp_enc_err               ),
         .rnd_ctr_err_i         ( rnd_ctr_err              ),
         .op_err_i              ( op_err_i                 ),
+        .alert_fatal_i         ( alert_fatal_i            ),
         .alert_o               ( mr_alert[i]              ), // OR-combine
 
         .prng_update_o         ( mr_prng_update[i]        ), // OR-combine
@@ -199,15 +195,10 @@ module aes_cipher_control import aes_pkg::*;
         .key_expand_out_req_i  ( sp_key_expand_out_req[i] ), // Sparsified
         .key_expand_out_ack_o  ( sp_key_expand_out_ack[i] ), // Sparsified
         .key_expand_clear_o    ( mr_key_expand_clear[i]   ), // OR-combine
+        .rnd_ctr_o             ( mr_rnd_ctr[i]            ), // OR-combine
         .key_words_sel_o       ( mr_key_words_sel[i]      ), // OR-combine
         .round_key_sel_o       ( mr_round_key_sel[i]      ), // OR-combine
 
-        .rnd_ctr_q_i           ( rnd_ctr_q                ),
-        .rnd_ctr_d_o           ( mr_rnd_ctr_d[i]          ), // OR-combine
-        .rnd_ctr_rem_q_i       ( rnd_ctr_rem_q            ),
-        .rnd_ctr_rem_d_o       ( mr_rnd_ctr_rem_d[i]      ), // OR-combine
-        .num_rounds_q_i        ( num_rounds_q             ),
-        .num_rounds_d_o        ( mr_num_rounds_d[i]       ), // OR-combine
         .crypt_q_i             ( sp_crypt_q[i]            ), // Sparsified
         .crypt_d_o             ( sp_crypt_d[i]            ), // Sparsified
         .dec_key_gen_q_i       ( sp_dec_key_gen_q[i]      ), // Sparsified
@@ -245,6 +236,7 @@ module aes_cipher_control import aes_pkg::*;
         .sp_enc_err_i          ( sp_enc_err               ),
         .rnd_ctr_err_i         ( rnd_ctr_err              ),
         .op_err_i              ( op_err_i                 ),
+        .alert_fatal_i         ( alert_fatal_i            ),
         .alert_o               ( mr_alert[i]              ), // OR-combine
 
         .prng_update_o         ( mr_prng_update[i]        ), // OR-combine
@@ -266,15 +258,10 @@ module aes_cipher_control import aes_pkg::*;
         .key_expand_out_req_ni ( sp_key_expand_out_req[i] ), // Sparsified
         .key_expand_out_ack_no ( sp_key_expand_out_ack[i] ), // Sparsified
         .key_expand_clear_o    ( mr_key_expand_clear[i]   ), // OR-combine
+        .rnd_ctr_o             ( mr_rnd_ctr[i]            ), // OR-combine
         .key_words_sel_o       ( mr_key_words_sel[i]      ), // OR-combine
         .round_key_sel_o       ( mr_round_key_sel[i]      ), // OR-combine
 
-        .rnd_ctr_q_i           ( rnd_ctr_q                ),
-        .rnd_ctr_d_o           ( mr_rnd_ctr_d[i]          ), // OR-combine
-        .rnd_ctr_rem_q_i       ( rnd_ctr_rem_q            ),
-        .rnd_ctr_rem_d_o       ( mr_rnd_ctr_rem_d[i]      ), // OR-combine
-        .num_rounds_q_i        ( num_rounds_q             ),
-        .num_rounds_d_o        ( mr_num_rounds_d[i]       ), // OR-combine
         .crypt_q_ni            ( sp_crypt_q[i]            ), // Sparsified
         .crypt_d_no            ( sp_crypt_d[i]            ), // Sparsified
         .dec_key_gen_q_ni      ( sp_dec_key_gen_q[i]      ), // Sparsified
@@ -350,15 +337,16 @@ module aes_cipher_control import aes_pkg::*;
   assign mux_sel_err = mux_sel_err_i | mr_err;
 
   // Combine counter signals. We simply OR them together. If the FSMs don't provide the same
-  // outputs, this will be detected by the round counter protection logic below.
+  // outputs, rnd_ctr_err will be set.
   always_comb begin : combine_counter_signals
-    rnd_ctr_d     = '0;
-    rnd_ctr_rem_d = '0;
-    num_rounds_d  = '0;
+    rnd_ctr     = '0;
+    rnd_ctr_err = 1'b0;
     for (int i = 0; i < Sp2VWidth; i++) begin
-      rnd_ctr_d     |= mr_rnd_ctr_d[i];
-      rnd_ctr_rem_d |= mr_rnd_ctr_rem_d[i];
-      num_rounds_d  |= mr_num_rounds_d[i];
+      rnd_ctr |= mr_rnd_ctr[i];
+
+      if (rnd_ctr != mr_rnd_ctr[i]) begin
+        rnd_ctr_err = 1'b1;
+      end
     end
   end
 
@@ -377,7 +365,7 @@ module aes_cipher_control import aes_pkg::*;
   // Use separate signal for key expand operation, forward round.
   assign key_expand_op_o    = (dec_key_gen_d == SP2V_HIGH ||
                                dec_key_gen_q == SP2V_HIGH) ? CIPH_FWD : op_i;
-  assign key_expand_round_o = rnd_ctr_q;
+  assign key_expand_round_o = rnd_ctr;
 
   // Let the main controller know whate we are doing.
   assign crypt_o          = crypt_q;
@@ -386,72 +374,6 @@ module aes_cipher_control import aes_pkg::*;
   assign key_clear_o      = key_clear_q;
   assign data_out_clear_o = data_out_clear_q;
 
-  //////////////////////////////
-  // Round Counter Protection //
-  //////////////////////////////
-  // To protect the round counter against fault injection, we use two counters:
-  // - rnd_ctr_d/q counts the executed rounds. It is initialized to 0 and counts up.
-  // - rnd_ctr_rem_d/q counts the remaining rounds. It is initialized to num_rounds_q and counts
-  //   down.
-  // In addition, we use one parity bit for the rnd_ctr_d/q counter.
-  //
-  // An alert is signaled and the FSM goes into the terminal error state if
-  // i) the sum of the counters doesn't add up, i.e. rnd_ctr_q + rnd_ctr_rem_q != num_rounds_q, or
-  // ii) the parity information is incorrect.
-
-  // The following primitives are used to place size-only constraints on the
-  // flops in order to prevent optimizations on the protected round counter.
-  prim_flop #(
-    .Width(4),
-    .ResetValue('0)
-  ) u_rnd_ctr_regs (
-    .clk_i,
-    .rst_ni,
-    .d_i ( rnd_ctr_d ),
-    .q_o ( rnd_ctr_q )
-  );
-
-  prim_flop #(
-    .Width(4),
-    .ResetValue('0)
-  ) u_rnd_ctr_rem_regs (
-    .clk_i,
-    .rst_ni,
-    .d_i ( rnd_ctr_rem_d ),
-    .q_o ( rnd_ctr_rem_q )
-  );
-
-  prim_flop #(
-    .Width(4),
-    .ResetValue('0)
-  ) u_num_rounds_regs (
-    .clk_i,
-    .rst_ni,
-    .d_i ( num_rounds_d ),
-    .q_o ( num_rounds_q )
-  );
-
-  prim_flop #(
-    .Width(1),
-    .ResetValue('0)
-  ) u_rnd_ctr_par_reg (
-    .clk_i,
-    .rst_ni,
-    .d_i ( rnd_ctr_parity_d ),
-    .q_o ( rnd_ctr_parity_q )
-  );
-
-  // Generate parity bits and sum.
-  assign rnd_ctr_parity_d = ^rnd_ctr_d;
-  assign rnd_ctr_parity   = ^rnd_ctr_q;
-  assign rnd_ctr_sum      = rnd_ctr_q + rnd_ctr_rem_q;
-
-  // Detect faults.
-  assign rnd_ctr_err_sum    = (rnd_ctr_sum != num_rounds_q)        ? 1'b1 : 1'b0;
-  assign rnd_ctr_err_parity = (rnd_ctr_parity != rnd_ctr_parity_q) ? 1'b1 : 1'b0;
-
-  assign rnd_ctr_err = rnd_ctr_err_sum | rnd_ctr_err_parity;
-
   //////////////////////////////
   // Sparsely Encoded Signals //
   //////////////////////////////
diff --git a/hw/ip/aes/rtl/aes_cipher_control_fsm.sv b/hw/ip/aes/rtl/aes_cipher_control_fsm.sv
index bb391e8badd0d..f481cafb8ab86 100644
--- a/hw/ip/aes/rtl/aes_cipher_control_fsm.sv
+++ b/hw/ip/aes/rtl/aes_cipher_control_fsm.sv
@@ -35,7 +35,9 @@ module aes_cipher_control_fsm import aes_pkg::*;
   input  logic             data_out_clear_i,
   input  logic             mux_sel_err_i,
   input  logic             sp_enc_err_i,
+  input  logic             rnd_ctr_err_i,
   input  logic             op_err_i,
+  input  logic             alert_fatal_i,
   output logic             alert_o,
 
   // Control signals for masking PRNG
@@ -60,17 +62,11 @@ module aes_cipher_control_fsm import aes_pkg::*;
   input  logic             key_expand_out_req_i, // Sparsify using multi-rail.
   output logic             key_expand_out_ack_o, // Sparsify using multi-rail.
   output logic             key_expand_clear_o,
+  output logic [3:0]       rnd_ctr_o,
   output key_words_sel_e   key_words_sel_o,
   output round_key_sel_e   round_key_sel_o,
 
   // Register signals
-  input  logic [3:0]       rnd_ctr_q_i,
-  output logic [3:0]       rnd_ctr_d_o,
-  input  logic [3:0]       rnd_ctr_rem_q_i,
-  output logic [3:0]       rnd_ctr_rem_d_o,
-  input  logic [3:0]       num_rounds_q_i,
-  output logic [3:0]       num_rounds_d_o,
-  input  logic             rnd_ctr_err_i,
   input  logic             crypt_q_i,            // Sparsify using multi-rail.
   output logic             crypt_d_o,            // Sparsify using multi-rail.
   input  logic             dec_key_gen_q_i,      // Sparsify using multi-rail.
@@ -130,10 +126,12 @@ module aes_cipher_control_fsm import aes_pkg::*;
   logic             advance;
   logic       [2:0] cyc_ctr_d, cyc_ctr_q;
   logic             prng_reseed_done_d, prng_reseed_done_q;
+  logic       [3:0] rnd_ctr_d, rnd_ctr_q;
+  logic       [3:0] num_rounds_d, num_rounds_q;
   logic       [3:0] num_rounds_regular;
 
   // Use separate signal for number of regular rounds.
-  assign num_rounds_regular = num_rounds_q_i - 4'd1;
+  assign num_rounds_regular = num_rounds_q - 4'd1;
 
   // FSM
   always_comb begin : aes_cipher_ctrl_fsm
@@ -166,9 +164,8 @@ module aes_cipher_control_fsm import aes_pkg::*;
 
     // FSM
     aes_cipher_ctrl_ns   = aes_cipher_ctrl_cs;
-    num_rounds_d_o       = num_rounds_q_i;
-    rnd_ctr_d_o          = rnd_ctr_q_i;
-    rnd_ctr_rem_d_o      = rnd_ctr_rem_q_i;
+    num_rounds_d         = num_rounds_q;
+    rnd_ctr_d            = rnd_ctr_q;
     crypt_d_o            = crypt_q_i;
     dec_key_gen_d_o      = dec_key_gen_q_i;
     prng_reseed_d_o      = prng_reseed_q_i;
@@ -231,12 +228,11 @@ module aes_cipher_control_fsm import aes_pkg::*;
                                              KEY_FULL_ENC_INIT;
             key_full_we_o  = 1'b1;
 
-            // Load num_rounds, initialize round counters.
-            num_rounds_d_o = (key_len_i == AES_128) ? 4'd10 :
-                             (key_len_i == AES_192) ? 4'd12 :
-                                                      4'd14;
-            rnd_ctr_rem_d_o    = num_rounds_d_o;
-            rnd_ctr_d_o        = '0;
+            // Load num_rounds, initialize round counter.
+            num_rounds_d = (key_len_i == AES_128) ? 4'd10 :
+                           (key_len_i == AES_192) ? 4'd12 :
+                                                    4'd14;
+            rnd_ctr_d          = '0;
             aes_cipher_ctrl_ns = INIT;
 
           end else begin
@@ -277,15 +273,13 @@ module aes_cipher_control_fsm import aes_pkg::*;
             key_expand_out_ack_o = 1'b1;
             state_we_o           = ~dec_key_gen_q_i;
             key_full_we_o        = 1'b1;
-            rnd_ctr_d_o          = rnd_ctr_q_i     + 4'b0001;
-            rnd_ctr_rem_d_o      = rnd_ctr_rem_q_i - 4'b0001;
+            rnd_ctr_d            = rnd_ctr_q + 4'b0001;
             cyc_ctr_d            = 3'd0;
             aes_cipher_ctrl_ns   = ROUND;
           end
         end else begin
           state_we_o         = ~dec_key_gen_q_i;
-          rnd_ctr_d_o        = rnd_ctr_q_i     + 4'b0001;
-          rnd_ctr_rem_d_o    = rnd_ctr_rem_q_i - 4'b0001;
+          rnd_ctr_d          = rnd_ctr_q + 4'b0001;
           cyc_ctr_d          = 3'd0;
           aes_cipher_ctrl_ns = ROUND;
         end
@@ -328,12 +322,11 @@ module aes_cipher_control_fsm import aes_pkg::*;
           key_full_we_o = 1'b1;
 
           // Update round
-          rnd_ctr_d_o     = rnd_ctr_q_i     + 4'b0001;
-          rnd_ctr_rem_d_o = rnd_ctr_rem_q_i - 4'b0001;
-          cyc_ctr_d       = 3'd0;
+          rnd_ctr_d     = rnd_ctr_q + 4'b0001;
+          cyc_ctr_d     = 3'd0;
 
           // Are we doing the last regular round?
-          if (rnd_ctr_q_i == num_rounds_regular) begin
+          if (rnd_ctr_q >= num_rounds_regular) begin
             aes_cipher_ctrl_ns = FINISH;
 
             if (dec_key_gen_q_i) begin
@@ -351,7 +344,7 @@ module aes_cipher_control_fsm import aes_pkg::*;
                 aes_cipher_ctrl_ns = IDLE;
               end
             end
-          end // rnd_ctr_q_i
+          end // rnd_ctr_q
         end // SubBytes/KeyExpand REQ/ACK
       end
 
@@ -468,8 +461,9 @@ module aes_cipher_control_fsm import aes_pkg::*;
     endcase
 
     // Unconditionally jump into the terminal error state in case a mux selector or a sparsely
-    // encoded signal becomes invalid, or in case we have detected a fault in the round counter.
-    if (mux_sel_err_i || sp_enc_err_i || rnd_ctr_err_i || op_err_i) begin
+    // encoded signal becomes invalid, in case we have detected a fault in the round counter,
+    // or if a fatal alert has been triggered.
+    if (mux_sel_err_i || sp_enc_err_i || rnd_ctr_err_i || op_err_i || alert_fatal_i) begin
       aes_cipher_ctrl_ns = ERROR;
     end
   end
@@ -492,11 +486,17 @@ module aes_cipher_control_fsm import aes_pkg::*;
   always_ff @(posedge clk_i or negedge rst_ni) begin : reg_fsm
     if (!rst_ni) begin
       prng_reseed_done_q <= 1'b0;
+      rnd_ctr_q          <= '0;
+      num_rounds_q       <= '0;
     end else begin
       prng_reseed_done_q <= prng_reseed_done_d;
+      rnd_ctr_q          <= rnd_ctr_d;
+      num_rounds_q       <= num_rounds_d;
     end
   end
 
+  assign rnd_ctr_o = rnd_ctr_q;
+
   if (SBoxImpl == SBoxImplDom) begin : gen_reg_cyc_ctr
     always_ff @(posedge clk_i or negedge rst_ni) begin : reg_cyc_ctr
       if (!rst_ni) begin
diff --git a/hw/ip/aes/rtl/aes_cipher_control_fsm_n.sv b/hw/ip/aes/rtl/aes_cipher_control_fsm_n.sv
index fe20f413d2559..94686e10cc4b6 100644
--- a/hw/ip/aes/rtl/aes_cipher_control_fsm_n.sv
+++ b/hw/ip/aes/rtl/aes_cipher_control_fsm_n.sv
@@ -40,6 +40,7 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
   input  logic             sp_enc_err_i,
   input  logic             rnd_ctr_err_i,
   input  logic             op_err_i,
+  input  logic             alert_fatal_i,
   output logic             alert_o,
 
   // Control signals for masking PRNG
@@ -64,16 +65,11 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
   input  logic             key_expand_out_req_ni, // Sparsify using multi-rail.
   output logic             key_expand_out_ack_no, // Sparsify using multi-rail.
   output logic             key_expand_clear_o,
+  output logic [3:0]       rnd_ctr_o,
   output key_words_sel_e   key_words_sel_o,
   output round_key_sel_e   round_key_sel_o,
 
   // Register signals
-  input  logic [3:0]       rnd_ctr_q_i,
-  output logic [3:0]       rnd_ctr_d_o,
-  input  logic [3:0]       rnd_ctr_rem_q_i,
-  output logic [3:0]       rnd_ctr_rem_d_o,
-  input  logic [3:0]       num_rounds_q_i,
-  output logic [3:0]       num_rounds_d_o,
   input  logic             crypt_q_ni,            // Sparsify using multi-rail.
   output logic             crypt_d_no,            // Sparsify using multi-rail.
   input  logic             dec_key_gen_q_ni,      // Sparsify using multi-rail.
@@ -105,12 +101,10 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
     sp_enc_err_i,
     rnd_ctr_err_i,
     op_err_i,
+    alert_fatal_i,
     prng_reseed_ack_i,
     sub_bytes_out_req_ni,
     key_expand_out_req_ni,
-    rnd_ctr_q_i,
-    rnd_ctr_rem_q_i,
-    num_rounds_q_i,
     crypt_q_ni,
     dec_key_gen_q_ni,
     prng_reseed_q_i,
@@ -135,12 +129,10 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
     sp_enc_err_i,
     rnd_ctr_err_i,
     op_err_i,
+    alert_fatal_i,
     prng_reseed_ack_i,
     sub_bytes_out_req_ni,
     key_expand_out_req_ni,
-    rnd_ctr_q_i,
-    rnd_ctr_rem_q_i,
-    num_rounds_q_i,
     crypt_q_ni,
     dec_key_gen_q_ni,
     prng_reseed_q_i,
@@ -172,12 +164,10 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
   logic                 sp_enc_err;
   logic                 rnd_ctr_err;
   logic                 op_err;
+  logic                 alert_fatal;
   logic                 prng_reseed_ack;
   logic                 sub_bytes_out_req_n;
   logic                 key_expand_out_req_n;
-  logic [3:0]           rnd_ctr_q;
-  logic [3:0]           rnd_ctr_rem_q;
-  logic [3:0]           num_rounds_q;
   logic                 crypt_q_n;
   logic                 dec_key_gen_q_n;
   logic                 prng_reseed_q;
@@ -198,12 +188,10 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
           sp_enc_err,
           rnd_ctr_err,
           op_err,
+          alert_fatal,
           prng_reseed_ack,
           sub_bytes_out_req_n,
           key_expand_out_req_n,
-          rnd_ctr_q,
-          rnd_ctr_rem_q,
-          num_rounds_q,
           crypt_q_n,
           dec_key_gen_q_n,
           prng_reseed_q,
@@ -232,9 +220,7 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
   logic             key_expand_clear;
   key_words_sel_e   key_words_sel;
   round_key_sel_e   round_key_sel;
-  logic [3:0]       rnd_ctr_d;
-  logic [3:0]       rnd_ctr_rem_d;
-  logic [3:0]       num_rounds_d;
+  logic [3:0]       rnd_ctr;
   logic             crypt_d;
   logic             dec_key_gen_d;
   logic             prng_reseed_d;
@@ -274,6 +260,7 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
     .sp_enc_err_i          ( sp_enc_err            ),
     .rnd_ctr_err_i         ( rnd_ctr_err           ),
     .op_err_i              ( op_err                ),
+    .alert_fatal_i         ( alert_fatal           ),
     .alert_o               ( alert                 ),
 
     .prng_update_o         ( prng_update           ),
@@ -295,15 +282,10 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
     .key_expand_out_req_i  ( ~key_expand_out_req_n ), // Invert for regular FSM.
     .key_expand_out_ack_o  ( key_expand_out_ack    ), // Invert below for negated output.
     .key_expand_clear_o    ( key_expand_clear      ),
+    .rnd_ctr_o             ( rnd_ctr               ),
     .key_words_sel_o       ( key_words_sel         ),
     .round_key_sel_o       ( round_key_sel         ),
 
-    .rnd_ctr_q_i           ( rnd_ctr_q             ),
-    .rnd_ctr_d_o           ( rnd_ctr_d             ),
-    .rnd_ctr_rem_q_i       ( rnd_ctr_rem_q         ),
-    .rnd_ctr_rem_d_o       ( rnd_ctr_rem_d         ),
-    .num_rounds_q_i        ( num_rounds_q          ),
-    .num_rounds_d_o        ( num_rounds_d          ),
     .crypt_q_i             ( ~crypt_q_n            ), // Invert for regular FSM.
     .crypt_d_o             ( crypt_d               ), // Invert below for negated output.
     .dec_key_gen_q_i       ( ~dec_key_gen_q_n      ), // Invert for regular FSM.
@@ -338,11 +320,9 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
     key_expand_en_no,
     key_expand_out_ack_no,
     key_expand_clear_o,
+    rnd_ctr_o,
     key_words_sel_o,
     round_key_sel_o,
-    rnd_ctr_d_o,
-    rnd_ctr_rem_d_o,
-    num_rounds_d_o,
     crypt_d_no,
     dec_key_gen_d_no,
     key_clear_d_o,
@@ -372,11 +352,9 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
     ~key_expand_en,
     ~key_expand_out_ack,
     key_expand_clear,
+    rnd_ctr,
     key_words_sel,
     round_key_sel,
-    rnd_ctr_d,
-    rnd_ctr_rem_d,
-    num_rounds_d,
     ~crypt_d,
     ~dec_key_gen_d,
     key_clear_d,
@@ -410,11 +388,9 @@ module aes_cipher_control_fsm_n import aes_pkg::*;
           key_expand_en_no,
           key_expand_out_ack_no,
           key_expand_clear_o,
+          rnd_ctr_o,
           key_words_sel_o,
           round_key_sel_o,
-          rnd_ctr_d_o,
-          rnd_ctr_rem_d_o,
-          num_rounds_d_o,
           crypt_d_no,
           dec_key_gen_d_no,
           key_clear_d_o,
diff --git a/hw/ip/aes/rtl/aes_cipher_control_fsm_p.sv b/hw/ip/aes/rtl/aes_cipher_control_fsm_p.sv
index a31c2eb5d3177..4422f41fa92bc 100644
--- a/hw/ip/aes/rtl/aes_cipher_control_fsm_p.sv
+++ b/hw/ip/aes/rtl/aes_cipher_control_fsm_p.sv
@@ -36,6 +36,7 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
   input  logic             sp_enc_err_i,
   input  logic             rnd_ctr_err_i,
   input  logic             op_err_i,
+  input  logic             alert_fatal_i,
   output logic             alert_o,
 
   // Control signals for masking PRNG
@@ -60,16 +61,11 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
   input  logic             key_expand_out_req_i,  // Sparsify using multi-rail.
   output logic             key_expand_out_ack_o,  // Sparsify using multi-rail.
   output logic             key_expand_clear_o,
+  output logic [3:0]       rnd_ctr_o,
   output key_words_sel_e   key_words_sel_o,
   output round_key_sel_e   round_key_sel_o,
 
   // Register signals
-  input  logic [3:0]       rnd_ctr_q_i,
-  output logic [3:0]       rnd_ctr_d_o,
-  input  logic [3:0]       rnd_ctr_rem_q_i,
-  output logic [3:0]       rnd_ctr_rem_d_o,
-  input  logic [3:0]       num_rounds_q_i,
-  output logic [3:0]       num_rounds_d_o,
   input  logic             crypt_q_i,             // Sparsify using multi-rail.
   output logic             crypt_d_o,             // Sparsify using multi-rail.
   input  logic             dec_key_gen_q_i,       // Sparsify using multi-rail.
@@ -101,12 +97,10 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
     sp_enc_err_i,
     rnd_ctr_err_i,
     op_err_i,
+    alert_fatal_i,
     prng_reseed_ack_i,
     sub_bytes_out_req_i,
     key_expand_out_req_i,
-    rnd_ctr_q_i,
-    rnd_ctr_rem_q_i,
-    num_rounds_q_i,
     crypt_q_i,
     dec_key_gen_q_i,
     prng_reseed_q_i,
@@ -131,12 +125,10 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
     sp_enc_err_i,
     rnd_ctr_err_i,
     op_err_i,
+    alert_fatal_i,
     prng_reseed_ack_i,
     sub_bytes_out_req_i,
     key_expand_out_req_i,
-    rnd_ctr_q_i,
-    rnd_ctr_rem_q_i,
-    num_rounds_q_i,
     crypt_q_i,
     dec_key_gen_q_i,
     prng_reseed_q_i,
@@ -168,12 +160,10 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
   logic                 sp_enc_err;
   logic                 rnd_ctr_err;
   logic                 op_err;
+  logic                 alert_fatal;
   logic                 prng_reseed_ack;
   logic                 sub_bytes_out_req;
   logic                 key_expand_out_req;
-  logic [3:0]           rnd_ctr_q;
-  logic [3:0]           rnd_ctr_rem_q;
-  logic [3:0]           num_rounds_q;
   logic                 crypt_q;
   logic                 dec_key_gen_q;
   logic                 prng_reseed_q;
@@ -194,12 +184,10 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
           sp_enc_err,
           rnd_ctr_err,
           op_err,
+          alert_fatal,
           prng_reseed_ack,
           sub_bytes_out_req,
           key_expand_out_req,
-          rnd_ctr_q,
-          rnd_ctr_rem_q,
-          num_rounds_q,
           crypt_q,
           dec_key_gen_q,
           prng_reseed_q,
@@ -226,11 +214,9 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
   logic             key_expand_en;
   logic             key_expand_out_ack;
   logic             key_expand_clear;
+  logic [3:0]       rnd_ctr;
   key_words_sel_e   key_words_sel;
   round_key_sel_e   round_key_sel;
-  logic [3:0]       rnd_ctr_d;
-  logic [3:0]       rnd_ctr_rem_d;
-  logic [3:0]       num_rounds_d;
   logic             crypt_d;
   logic             dec_key_gen_d;
   logic             prng_reseed_d;
@@ -266,6 +252,7 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
     .sp_enc_err_i          ( sp_enc_err             ),
     .rnd_ctr_err_i         ( rnd_ctr_err            ),
     .op_err_i              ( op_err                 ),
+    .alert_fatal_i         ( alert_fatal            ),
     .alert_o               ( alert                  ),
 
     .prng_update_o         ( prng_update            ),
@@ -287,15 +274,10 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
     .key_expand_out_req_i  ( key_expand_out_req     ),
     .key_expand_out_ack_o  ( key_expand_out_ack     ),
     .key_expand_clear_o    ( key_expand_clear       ),
+    .rnd_ctr_o             ( rnd_ctr                ),
     .key_words_sel_o       ( key_words_sel          ),
     .round_key_sel_o       ( round_key_sel          ),
 
-    .rnd_ctr_q_i           ( rnd_ctr_q              ),
-    .rnd_ctr_d_o           ( rnd_ctr_d              ),
-    .rnd_ctr_rem_q_i       ( rnd_ctr_rem_q          ),
-    .rnd_ctr_rem_d_o       ( rnd_ctr_rem_d          ),
-    .num_rounds_q_i        ( num_rounds_q           ),
-    .num_rounds_d_o        ( num_rounds_d           ),
     .crypt_q_i             ( crypt_q                ),
     .crypt_d_o             ( crypt_d                ),
     .dec_key_gen_q_i       ( dec_key_gen_q          ),
@@ -330,11 +312,9 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
     key_expand_en_o,
     key_expand_out_ack_o,
     key_expand_clear_o,
+    rnd_ctr_o,
     key_words_sel_o,
     round_key_sel_o,
-    rnd_ctr_d_o,
-    rnd_ctr_rem_d_o,
-    num_rounds_d_o,
     crypt_d_o,
     dec_key_gen_d_o,
     key_clear_d_o,
@@ -362,11 +342,9 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
     key_expand_en,
     key_expand_out_ack,
     key_expand_clear,
+    rnd_ctr,
     key_words_sel,
     round_key_sel,
-    rnd_ctr_d,
-    rnd_ctr_rem_d,
-    num_rounds_d,
     crypt_d,
     dec_key_gen_d,
     key_clear_d,
@@ -400,11 +378,9 @@ module aes_cipher_control_fsm_p import aes_pkg::*;
           key_expand_en_o,
           key_expand_out_ack_o,
           key_expand_clear_o,
+          rnd_ctr_o,
           key_words_sel_o,
           round_key_sel_o,
-          rnd_ctr_d_o,
-          rnd_ctr_rem_d_o,
-          num_rounds_d_o,
           crypt_d_o,
           dec_key_gen_d_o,
           key_clear_d_o,
diff --git a/hw/ip/aes/rtl/aes_cipher_core.sv b/hw/ip/aes/rtl/aes_cipher_core.sv
index ca031d1a661c0..c6a65731da4cc 100644
--- a/hw/ip/aes/rtl/aes_cipher_core.sv
+++ b/hw/ip/aes/rtl/aes_cipher_core.sv
@@ -131,6 +131,7 @@ module aes_cipher_core import aes_pkg::*;
   output logic                        key_clear_o,
   input  logic                        data_out_clear_i, // Re-use the cipher core muxes.
   output logic                        data_out_clear_o,
+  input  logic                        alert_fatal_i,
   output logic                        alert_o,
 
   // Pseudo-random data for register clearing
@@ -543,6 +544,7 @@ module aes_cipher_core import aes_pkg::*;
     .mux_sel_err_i        ( mux_sel_err         ),
     .sp_enc_err_i         ( sp_enc_err_q        ),
     .op_err_i             ( op_err              ),
+    .alert_fatal_i        ( alert_fatal_i       ),
     .alert_o              ( alert_o             ),
 
     .prng_update_o        ( prd_masking_upd     ),
diff --git a/hw/ip/aes/rtl/aes_core.sv b/hw/ip/aes/rtl/aes_core.sv
index 671e0d4108729..2212b2bdb0054 100644
--- a/hw/ip/aes/rtl/aes_core.sv
+++ b/hw/ip/aes/rtl/aes_core.sv
@@ -432,6 +432,7 @@ module aes_core
     .key_clear_o        ( cipher_key_clear_busy      ),
     .data_out_clear_i   ( cipher_data_out_clear      ),
     .data_out_clear_o   ( cipher_data_out_clear_busy ),
+    .alert_fatal_i      ( alert_fatal_o              ),
     .alert_o            ( cipher_alert               ),
 
     .prd_clearing_i     ( cipher_prd_clearing        ),
diff --git a/hw/ip/csrng/rtl/csrng_block_encrypt.sv b/hw/ip/csrng/rtl/csrng_block_encrypt.sv
index 66fe30603b842..1b898f02aab78 100644
--- a/hw/ip/csrng/rtl/csrng_block_encrypt.sv
+++ b/hw/ip/csrng/rtl/csrng_block_encrypt.sv
@@ -104,6 +104,7 @@ module csrng_block_encrypt import csrng_pkg::*; #(
     .key_len_i          ( aes_pkg::AES_256           ),
     .crypt_i            ( aes_pkg::SP2V_HIGH         ), // Enable
     .crypt_o            ( cipher_crypt_busy          ),
+    .alert_fatal_i      ( 1'b0                       ),
     .alert_o            ( block_encrypt_aes_cipher_sm_err_o),
     .dec_key_gen_i      ( aes_pkg::SP2V_LOW          ), // Disable
     .dec_key_gen_o      (                            ),

PATCH_EOF
