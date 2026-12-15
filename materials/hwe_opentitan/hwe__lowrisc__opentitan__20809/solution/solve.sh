#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv
index 10167ec739a70..b55d95b373f81 100644
--- a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv
+++ b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_ctrl.sv
@@ -89,11 +89,22 @@ module keymgr_dpe_ctrl
 
   keymgr_dpe_working_state_e state_q, state_d;
   // TODO(#384): Revisit SW-visible state mapping
-  assign working_state_o = (state_q inside {StCtrlDpeReset, StCtrlDpeEntropyReseed,
-                             StCtrlDpeRandom, StCtrlDpeRootKey}) ? StWorkDpeReset :
-                           (state_q == StCtrlDpeAvailable) ? StWorkDpeAvailable :
-                           (state_q inside {StCtrlDpeWipe, StCtrlDpeDisabled}) ? StWorkDpeDisabled :
-                           StWorkDpeInvalid;
+  always_comb begin
+    unique case (state_q)
+      StCtrlDpeReset,
+      StCtrlDpeEntropyReseed,
+      StCtrlDpeRandom,
+      StCtrlDpeRootKey:   working_state_o = StWorkDpeReset;
+
+      StCtrlDpeAvailable: working_state_o = StWorkDpeAvailable;
+
+      StCtrlDpeWipe,
+      StCtrlDpeDisabling,
+      StCtrlDpeDisabled:  working_state_o = StWorkDpeDisabled;
+
+      default:            working_state_o = StWorkDpeInvalid;
+    endcase
+  end
 
   logic [EntropyRndWidth-1:0] cnt;
 
@@ -134,10 +145,11 @@ module keymgr_dpe_ctrl
   logic fsm_at_disabled;
   logic fsm_at_invalid;
 
-  logic adv_req, gen_req, erase_req;
+  logic adv_req, gen_req, erase_req, dis_req;
   assign adv_req   = op_req & (op_i == OpDpeAdvance);
   assign gen_req   = op_req & gen_key_op;
   assign erase_req = op_req & (op_i == OpDpeErase);
+  assign dis_req   = op_req & (op_i == OpDpeDisable);
 
   ///////////////////////////
   //  interaction between operation fsm and software
@@ -179,7 +191,7 @@ module keymgr_dpe_ctrl
   logic random_ack;
 
   // wipe and initialize take precedence
-  assign update_sel = wipe_req                         ? SlotQuickWipeAll   :
+  assign update_sel = wipe_req                         ? SlotWipeAll        :
                       (state_q == StCtrlDpeRandom)     ? SlotDestRandomize  :
                       init_o & en_i & root_key_i.valid ? SlotLoadRoot       : op_update_sel;
 
@@ -187,10 +199,11 @@ module keymgr_dpe_ctrl
   // when in invalid state, always update.
   // when in disabled state, always update unless a fault is encountered.
   // op_update marks the clock cycle where KMAC returns the digest. It is the time to latch the key.
-  assign op_update_sel = op_update & op_fault_err               ? SlotQuickWipeAll :
-                         op_update & (op_err | fsm_at_disabled) ? SlotUpdateIdle   :
-                         op_update & adv_req                    ? SlotLoadFromKmac :
-                         op_update & erase_req                  ? SlotErase        :
+  assign op_update_sel = op_update & op_fault_err               ? SlotWipeAll          :
+                         op_update & dis_req                    ? SlotWipeInternalOnly :
+                         op_update & (op_err | fsm_at_disabled) ? SlotUpdateIdle       :
+                         op_update & adv_req                    ? SlotLoadFromKmac     :
+                         op_update & erase_req                  ? SlotErase            :
                          SlotUpdateIdle;
 
   ///////////////////////////
@@ -245,7 +258,7 @@ module keymgr_dpe_ctrl
   assign active_slot_policy     = active_key_slot_o.key_policy;
 
   assign data_valid_o = op_ack & gen_key_op & ~invalid_op;
-  assign wipe_key_o = update_sel == SlotQuickWipeAll;
+  assign wipe_key_o = update_sel == SlotWipeAll;
 
   logic destination_slot_valid;
   assign destination_slot_valid = key_slots_q[slot_dst_sel_i].valid;
@@ -297,7 +310,7 @@ module keymgr_dpe_ctrl
       // 1) Remove DPE contexts that should not be accessible in the later program flow
       // 2) Remove DPE contexts, so that the hardware keymgr slot can be used to derive another DPE
       // context through advance call.
-      // This is different than `SlotQuickWipeAll`, which removes all secrets inside keymgr_DPE when
+      // This is different than `SlotWipeAll`, which removes all secrets inside keymgr_DPE when
       // a fault is observed.
       SlotErase: begin
         for (int j = 0; j < Shares; j++) begin
@@ -307,9 +320,12 @@ module keymgr_dpe_ctrl
         end
       end
 
-      // `SlotQuickWipeAll` is used in a panic/terminal state where keymgr_dpe won't be reused until
-      // next reboot. This is triggered by detection of a fault attack.
-      SlotQuickWipeAll: begin
+      // `SlotWipeAll` and `SlotWipeInternalOnly` overwrite all internal key slots with random bits
+      // from the entropy interface. The former is used in a panic/terminal state; the latter is
+      // used during SW-initiated disablement. (`SlotWipeAll` additionally wipes keys in the
+      // sideload interfaces, but that is outside the scope of this mux.)
+      SlotWipeAll,
+      SlotWipeInternalOnly: begin
         for (int i = 0; i < DpeNumSlots; i++) begin
           // Note that '0 for `key_policy` is a safe default, as it is the most restrictive policy
           key_slots_d[i] = '0;
@@ -480,7 +496,7 @@ module keymgr_dpe_ctrl
         if (!en_i | inv_state) begin
           state_d = StCtrlDpeWipe;
         end else if (disable_cmd) begin
-          state_d = StCtrlDpeDisabled;
+          state_d = StCtrlDpeDisabling;
         end
       end
 
@@ -500,6 +516,11 @@ module keymgr_dpe_ctrl
         state_d = StCtrlDpeInvalid;
       end
 
+      StCtrlDpeDisabling: begin
+        op_req = op_start_i;
+        state_d = StCtrlDpeDisabled;
+      end
+
       // TODO(#384): Revisit allowing transactions during Disabled and Invalid.
       // In previous keymgr, in Disabled or Invalid states, SW can still request advance/generation
       // operations (even though technically that should not happen). This causes keymgr to issue
@@ -558,6 +579,7 @@ module keymgr_dpe_ctrl
     .adv_req_i(adv_req),
     .gen_req_i(gen_req),
     .erase_req_i(erase_req),
+    .dis_req_i(dis_req),
     .op_ack_o(op_ack),
     .op_busy_o(op_busy),
     .op_update_o(op_update),
diff --git a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_op_state_ctrl.sv b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_op_state_ctrl.sv
index c781de9046447..8ab0b420a2aac 100644
--- a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_op_state_ctrl.sv
+++ b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_op_state_ctrl.sv
@@ -17,6 +17,7 @@ module keymgr_dpe_op_state_ctrl
   input adv_req_i,
   input gen_req_i,
   input erase_req_i,
+  input dis_req_i,
 
   // `op_ack_o` signals to the top module that the requested operation is completed
   output logic op_ack_o,
@@ -32,12 +33,35 @@ module keymgr_dpe_op_state_ctrl
 
 );
 
-  localparam int OpStateWidth = 8;
-  typedef enum logic [OpStateWidth-1:0] {
-    StIdle   = 8'b10010101,
-    StAdv    = 8'b00101000,
-    StErase  = 8'b01000011,
-    StWait   = 8'b11111110
+  // Encoding generated with:
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 5 -n 9 \
+  //      -s 1155716906 --language=sv
+  //
+  // Hamming distance histogram:
+  //
+  //  0: --
+  //  1: --
+  //  2: --
+  //  3: --
+  //  4: --
+  //  5: |||||||||||||||||||| (60.00%)
+  //  6: ||||||||||||| (40.00%)
+  //  7: --
+  //  8: --
+  //  9: --
+  //
+  // Minimum Hamming distance: 5
+  // Maximum Hamming distance: 6
+  // Minimum Hamming weight: 3
+  // Maximum Hamming weight: 5
+  //
+  localparam int StateWidth = 9;
+  typedef enum logic [StateWidth-1:0] {
+    StIdle  = 9'b011001110,
+    StAdv   = 9'b010010011,
+    StErase = 9'b101011001,
+    StWait  = 9'b110100000,
+    StDis   = 9'b000101101
   } state_e;
 
   state_e state_q, state_d;
@@ -60,7 +84,9 @@ module keymgr_dpe_op_state_ctrl
 
     unique case (state_q)
       StIdle: begin
-        if (adv_req_i) begin
+        if (dis_req_i) begin
+          state_d = StDis;
+        end else if (adv_req_i) begin
           state_d = StAdv;
         end else if (gen_req_i) begin
           state_d = StWait;
@@ -69,10 +95,12 @@ module keymgr_dpe_op_state_ctrl
         end
       end
 
-      // Erasing happens in a single clock cycle in keymgr slot MUX of ctrl, therefore:
+      // Erasing and disabling happens in a single clock cycle in keymgr slot MUX of ctrl,
+      // therefore:
       // `op_update_o` signal is used as input to MUX (so that MUX is activated to update the slot)
       // `op_ack_o` signal is used to communicate successful completion of command
-      StErase:begin
+      StErase,
+      StDis: begin
         op_ack_o = 1'b1;
         op_update_o = 1'b1;
         state_d = StIdle;
diff --git a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_pkg.sv b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_pkg.sv
index f8705549f89d3..b66e9afe597f6 100644
--- a/hw/ip/keymgr_dpe/rtl/keymgr_dpe_pkg.sv
+++ b/hw/ip/keymgr_dpe/rtl/keymgr_dpe_pkg.sv
@@ -25,8 +25,8 @@ package keymgr_dpe_pkg;
   } keymgr_dpe_ops_e;
 
   // Encoding generated with:
-  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 8 -n 10 \
-  //      -s 4101887575 --language=sv
+  // $ ./util/design/sparse-fsm-encode.py -d 5 -m 9 -n 10 \
+  //      -s 3359281180 --language=sv
   //
   // Hamming distance histogram:
   //
@@ -35,28 +35,29 @@ package keymgr_dpe_pkg;
   //  2: --
   //  3: --
   //  4: --
-  //  5: |||||||||||||||||||| (50.00%)
-  //  6: |||||||||||||| (35.71%)
-  //  7: || (7.14%)
-  //  8: || (7.14%)
+  //  5: |||||||||||||||||||| (52.78%)
+  //  6: ||||||||||||||| (41.67%)
+  //  7: | (2.78%)
+  //  8: | (2.78%)
   //  9: --
   // 10: --
   //
   // Minimum Hamming distance: 5
   // Maximum Hamming distance: 8
-  // Minimum Hamming weight: 2
+  // Minimum Hamming weight: 3
   // Maximum Hamming weight: 8
   //
   localparam int StateWidth = 10;
   typedef enum logic [StateWidth-1:0] {
-    StCtrlDpeReset          = 10'b1001010101,
-    StCtrlDpeEntropyReseed  = 10'b0100000100,
-    StCtrlDpeRandom         = 10'b0010110011,
-    StCtrlDpeRootKey        = 10'b1111110110,
-    StCtrlDpeAvailable      = 10'b0111101000,
-    StCtrlDpeWipe           = 10'b0001001011,
-    StCtrlDpeInvalid        = 10'b1100111001,
-    StCtrlDpeDisabled       = 10'b1010001110
+    StCtrlDpeReset         = 10'b1000011111,
+    StCtrlDpeEntropyReseed = 10'b1111000011,
+    StCtrlDpeRandom        = 10'b0001110010,
+    StCtrlDpeRootKey       = 10'b0110101010,
+    StCtrlDpeAvailable     = 10'b0111111101,
+    StCtrlDpeWipe          = 10'b0001000101,
+    StCtrlDpeDisabling     = 10'b1010110001,
+    StCtrlDpeDisabled      = 10'b1100100100,
+    StCtrlDpeInvalid       = 10'b1101011000
   } keymgr_dpe_working_state_e;
 
   // Enumeration for working state exposed to software
@@ -89,7 +90,8 @@ package keymgr_dpe_pkg;
     SlotLoadRoot,
     SlotLoadFromKmac,
     SlotErase,
-    SlotQuickWipeAll
+    SlotWipeInternalOnly,
+    SlotWipeAll
   } keymgr_dpe_key_update_e;
 
   localparam keymgr_dpe_policy_t DEFAULT_UDS_POLICY = '{

PATCH_EOF
