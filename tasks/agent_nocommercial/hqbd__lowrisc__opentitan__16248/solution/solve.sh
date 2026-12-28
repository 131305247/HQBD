#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/data/keymgr.hjson b/hw/ip/keymgr/data/keymgr.hjson
index 9eb59ea283d22..f7865c05ccf0f 100644
--- a/hw/ip/keymgr/data/keymgr.hjson
+++ b/hw/ip/keymgr/data/keymgr.hjson
@@ -281,8 +281,18 @@
     }
     { name: "OUTPUT_KEYS.CTRL.REDUN",
       desc: '''
-        Software and sideload keys are redundantly controlled. One valid controls the write enable,
-        the other controls the input data (muxed to random).
+        Software and sideload keys are redundantly controlled. Each generate operation
+        creates a valid and a data enable (software and sideload specific).
+
+        In order for a key to be populated into the software register, both the software valid
+        and the software data enable must be asserted.  The same is true for sideload.
+
+        This makes it more difficult for an attack to fault a sideload key into the software key slot.
+        An attacker would need to fault both the software valid and the software data enable.
+
+        During a sideload operation, if an attacker manages to fault the valid but not the data enable,
+        the software key is populated with random data.  If an atacker manages to fault the data enable but
+        not the valid, then the software key retains its previous value.
       '''
     }
     { name: "CTRL.FSM.SPARSE",
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index a587c3240f52d..1ba574b017984 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -247,7 +247,8 @@ module keymgr
   logic op_done;
   logic init;
   logic data_valid;
-  logic data_en;
+  logic data_hw_en;
+  logic data_sw_en;
   logic kmac_done;
   logic kmac_input_invalid;
   logic kmac_cmd_err;
@@ -294,7 +295,8 @@ module keymgr
     .status_o(hw2reg.op_status.d),
     .fault_o(fault_code),
     .error_o(err_code),
-    .data_en_o(data_en),
+    .data_hw_en_o(data_hw_en),
+    .data_sw_en_o(data_sw_en),
     .data_valid_o(data_valid),
     .working_state_o(hw2reg.working_state.d),
     .root_key_i(otp_key_i),
@@ -552,7 +554,7 @@ module keymgr
     .dest_sel_i(dest_sel),
     .hw_key_sel_i(hw_key_sel),
     // SEC_CM: OUTPUT_KEYS.CTRL.REDUN
-    .data_en_i(data_en),
+    .data_en_i(data_hw_en),
     .data_valid_i(data_valid),
     .key_i(kmac_key),
     .data_i(kmac_data),
@@ -581,14 +583,14 @@ module keymgr
     prim_sec_anchor_buf #(
      .Width(32)
     ) u_prim_buf_share0_d (
-      .in_i(~data_en | wipe_key ? data_rand[0] : kmac_data[0][i*32 +: 32]),
+      .in_i(~data_sw_en | wipe_key ? data_rand[0] : kmac_data[0][i*32 +: 32]),
       .out_o(hw2reg.sw_share0_output[i].d)
     );
 
     prim_sec_anchor_buf #(
      .Width(32)
     ) u_prim_buf_share1_d (
-      .in_i(~data_en | wipe_key ? data_rand[1] : kmac_data[1][i*32 +: 32]),
+      .in_i(~data_sw_en | wipe_key ? data_rand[1] : kmac_data[1][i*32 +: 32]),
       .out_o(hw2reg.sw_share1_output[i].d)
     );
 
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index e424275a04934..7d00ea9a91ddc 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -36,7 +36,8 @@ module keymgr_ctrl
   output keymgr_op_status_e status_o,
   output logic [ErrLastPos-1:0] error_o,
   output logic [FaultLastPos-1:0] fault_o,
-  output logic data_en_o,
+  output logic data_hw_en_o,
+  output logic data_sw_en_o,
   output logic data_valid_o,
   output logic wipe_key_o,
   output keymgr_working_state_e working_state_o,
@@ -118,9 +119,11 @@ module keymgr_ctrl
     StCtrlWipe           = 10'b0000110011,
     StCtrlInvalid        = 10'b1011000111
   } state_e;
-
   state_e state_q, state_d;
 
+  // A variable that represents differentiates states before root key and after root key.
+  logic initialized;
+
   // There are two versions of the key state, one for sealing one for attestation
   // Among each version, there are multiple shares
   // Each share is a fixed multiple of the entropy width
@@ -445,6 +448,9 @@ module keymgr_ctrl
     // initialization complete
     init_o = 1'b0;
 
+    // Most states are initialized, mark the exceptions
+    initialized = 1'b1;
+
     // during certain states, the otp root key is continuosly loaded
     ld_root_key = 1'b0;
 
@@ -455,6 +461,7 @@ module keymgr_ctrl
     unique case (state_q)
       // Only advance can be called from reset state
       StCtrlReset: begin
+        initialized = 1'b0;
 
         // always use random data for advance, since out of reset state
         // the key state will be randomized.
@@ -474,6 +481,7 @@ module keymgr_ctrl
 
       // reseed entropy
       StCtrlEntropyReseed: begin
+        initialized = 1'b0;
         prng_reseed_req_o = 1'b1;
 
         if (prng_reseed_ack_i) begin
@@ -483,6 +491,7 @@ module keymgr_ctrl
 
       // This state does not accept any command.
       StCtrlRandom: begin
+        initialized = 1'b0;
         random_req = 1'b1;
 
         // when mask population is complete, xor the root_key into the zero share
@@ -497,7 +506,8 @@ module keymgr_ctrl
       // load the root key.
       StCtrlRootKey: begin
         init_o = 1'b1;
-        state_d = inv_state ? StCtrlWipe : StCtrlInit;
+        initialized = 1'b1;
+        state_d = en_i ? StCtrlInit : StCtrlWipe;
       end
 
       // Beginning from the Init state, operations are accepted.
@@ -682,6 +692,9 @@ module keymgr_ctrl
   always_comb begin
     status_o = OpIdle;
     if (op_done_o) begin
+      // It is possible for an operation to finish the same cycle en_i goes low.
+      // The main fsm handling is one cycle behind, but still report operation
+      // fail.
       status_o = |{error_o, fault_o} ? OpDoneFail : OpDoneSuccess;
     end else if (op_start_i) begin
       status_o = OpWip;
@@ -736,12 +749,14 @@ module keymgr_ctrl
   keymgr_data_en_state u_data_en (
     .clk_i,
     .rst_ni,
+    .hw_sel_i(hw_sel_o),
     .adv_en_i(adv_en_o),
     .id_en_i(id_en_o),
     .gen_en_i(gen_en_o),
     .op_done_i(op_done_o),
     .op_start_i,
-    .data_en_o,
+    .data_hw_en_o,
+    .data_sw_en_o,
     .fsm_err_o(data_fsm_err)
   );
 
@@ -774,7 +789,7 @@ module keymgr_ctrl
     .clk_i,
     .rst_ni,
     .invalid_op_i(invalid_op),
-    .disabled_i(disabled),
+    .disabled_i(disabled | (initialized & ~en_i)),
     .invalid_i(invalid),
     .kmac_input_invalid_i,
     .shadowed_update_err_i,
@@ -850,11 +865,11 @@ module keymgr_ctrl
   `ASSERT(CntZero_A, $rose(op_start_i) |-> cnt == '0)
 
   // Whenever a transaction completes, data_en must return to 0 on the next cycle
-  `ASSERT(DataEnDis_A, op_start_i & op_done_o |=> ~data_en_o)
+  `ASSERT(DataEnDis_A, op_start_i & op_done_o |=> ~data_hw_en_o && ~data_sw_en_o)
 
   // Whenever data enable asserts, it must be the case that there was a generate or
   // id operation
-  `ASSERT(DataEn_A, data_en_o |-> (id_en_o | gen_en_o) & ~adv_en_o)
+  `ASSERT(DataEn_A, data_hw_en_o | data_sw_en_o |-> (id_en_o | gen_en_o) & ~adv_en_o)
 
   // Check that the FSM is linear and does not contain any loops
   `ASSERT_FPV_LINEAR_FSM(SecCmCFILinear_A, state_q, state_e)
diff --git a/hw/ip/keymgr/rtl/keymgr_data_en_state.sv b/hw/ip/keymgr/rtl/keymgr_data_en_state.sv
index 3b1cd5c81d1ff..36079987bd6ff 100644
--- a/hw/ip/keymgr/rtl/keymgr_data_en_state.sv
+++ b/hw/ip/keymgr/rtl/keymgr_data_en_state.sv
@@ -13,17 +13,27 @@ module keymgr_data_en_state
 (
   input clk_i,
   input rst_ni,
-
+  input prim_mubi_pkg::mubi4_t hw_sel_i,
   input adv_en_i,
   input id_en_i,
   input gen_en_i,
   input op_done_i,
   input op_start_i,
-  output logic data_en_o,
+  output logic data_hw_en_o,
+  output logic data_sw_en_o,
   output logic fsm_err_o
 );
 
-  // This is a separate data path from the FSM used to control the data_en_o output
+  import prim_mubi_pkg::mubi4_test_true_strict;
+  import prim_mubi_pkg::mubi4_test_true_loose;
+  import prim_mubi_pkg::mubi4_test_false_strict;
+  import prim_mubi_pkg::mubi4_test_false_loose;
+
+  // This is a separate data path from the FSM used to control the data_en outputs
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 6 -n 10 \
+  //      -s 2015444891 --language=sv
+  //
   // Hamming distance histogram:
   //
   //  0: --
@@ -31,25 +41,26 @@ module keymgr_data_en_state
   //  2: --
   //  3: --
   //  4: --
-  //  5: |||||||||||||||||||| (50.00%)
-  //  6: |||||||||||||||| (40.00%)
-  //  7: |||| (10.00%)
+  //  5: |||||||||||||||| (33.33%)
+  //  6: |||||||||||||||||||| (40.00%)
+  //  7: ||||||||||||| (26.67%)
   //  8: --
   //  9: --
   // 10: --
   //
   // Minimum Hamming distance: 5
   // Maximum Hamming distance: 7
-  // Minimum Hamming weight: 5
+  // Minimum Hamming weight: 2
   // Maximum Hamming weight: 7
   //
   localparam int DataStateWidth = 10;
   typedef enum logic [DataStateWidth-1:0] {
-    StCtrlDataIdle    = 10'b1001110111,
-    StCtrlDataEn      = 10'b1110001011,
-    StCtrlDataDis     = 10'b0110100110,
-    StCtrlDataWait    = 10'b1010111000,
-    StCtrlDataInvalid = 10'b1111010100
+    StCtrlDataIdle    = 10'b1000010000,
+    StCtrlDataHqbdn    = 10'b0001100100,
+    StCtrlDataSwEn    = 10'b1110101110,
+    StCtrlDataDis     = 10'b0010011111,
+    StCtrlDataWait    = 10'b0111110011,
+    StCtrlDataInvalid = 10'b1111001001
   } state_e;
 
   state_e state_d, state_q;
@@ -66,23 +77,37 @@ module keymgr_data_en_state
   // supposedly being an advance call will force the path to disable again.
   always_comb begin
     state_d = state_q;
-    data_en_o = 1'b0;
     fsm_err_o = 1'b0;
+    data_hw_en_o = 1'b0;
+    data_sw_en_o = 1'b0;
     unique case (state_q)
 
       StCtrlDataIdle: begin
         if (adv_en_i) begin
           state_d = StCtrlDataDis;
+        end else if ((id_en_i || gen_en_i) && mubi4_test_true_strict(hw_sel_i)) begin
+          state_d = StCtrlDataHqbdn;
+        end else if ((id_en_i || gen_en_i) && mubi4_test_false_strict(hw_sel_i)) begin
+          state_d = StCtrlDataSwEn;
         end else if (id_en_i || gen_en_i) begin
-          state_d = StCtrlDataEn;
+          state_d = StCtrlDataDis;
+        end
+      end
+
+      StCtrlDataHqbdn: begin
+        data_hw_en_o = 1'b1;
+        if (op_done_i) begin
+          state_d = StCtrlDataWait;
+        end else if (adv_en_i || mubi4_test_false_loose(hw_sel_i)) begin
+          state_d = StCtrlDataDis;
         end
       end
 
-      StCtrlDataEn: begin
-        data_en_o = 1'b1;
+      StCtrlDataSwEn: begin
+        data_sw_en_o = 1'b1;
         if (op_done_i) begin
           state_d = StCtrlDataWait;
-        end else if (adv_en_i) begin
+        end else if (adv_en_i || mubi4_test_true_loose(hw_sel_i)) begin
           state_d = StCtrlDataDis;
         end
       end

PATCH_EOF
