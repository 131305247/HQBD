#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/lc_ctrl/doc/programmers_guide.md b/hw/ip/lc_ctrl/doc/programmers_guide.md
index 38509042488b4..7bfb761d0a83e 100644
--- a/hw/ip/lc_ctrl/doc/programmers_guide.md
+++ b/hw/ip/lc_ctrl/doc/programmers_guide.md
@@ -12,7 +12,7 @@ Hence the following programming sequences apply to both SW running on the device
 3. Claim exclusive access to the transition interface by writing `kMuBi8True` to the [`CLAIM_TRANSITION_IF`](../data/lc_ctrl.hjson#claim_transition_if) register, and reading it back. If the value read back equals to `kMuBi8True`, the hardware mutex has successfully been claimed and SW can proceed to step 4. If the value read back equals to 0, the mutex has already been claimed by the other interface (either CSR or TAP), and SW should try claiming the mutex again.
 Note that all transition interface registers are protected by the hardware-governed [`TRANSITION_REGWEN`](../data/lc_ctrl.hjson#transition_regwen) register, which will only be set to 1 if the mutex has been claimed successfully.
 
-4. If required, software can switch to the external clock via the [`OTP_VENDOR_TEST_CTRL.EXT_CLK_EN`](../data/lc_ctrl.hjson#otp_vendor_test_ctrl#ext_clk_en) register in `RAW`, `TEST*` and `RMA` life cycle states.
+4. If required, software can switch to the external clock via the [`TRANSITION_CTRL.EXT_CLK_EN`](../data/lc_ctrl.hjson#otp_vendor_test_ctrl#ext_clk_en) register in `RAW`, `TEST*` and `RMA` life cycle states.
    This setting is ignored in the `PROD*` and `DEV` states.
 
 5. Write the desired target state to [`TRANSITION_TARGET`](../data/lc_ctrl.hjson#transition_target). For conditional transitions, the corresponding token has to be written to [`TRANSITION_TOKEN`](../data/lc_ctrl.hjson#transition_token). For all unconditional transitions, the token registers have to be set to zero.
@@ -45,20 +45,23 @@ On production silicon this option will be disabled.
    If the value read back equals to `kMuBi8True`, the hardware mutex has successfully been claimed and SW can proceed to step 4. If the value read back equals to 0, the mutex has already been claimed by the other interface (either CSR or TAP), and SW should try claiming the mutex again.
    Note that all transition interface registers are protected by the hardware-governed [`TRANSITION_REGWEN`](../data/lc_ctrl.hjson#transition_regwen) register, which will only be set to 1 if the mutex has been claimed successfully.
 
-4. To request a volatile `RAW` -> `TEST_UNLOCKED0` transition SW should set the [`OTP_VENDOR_TEST_CTRL.VOLATILE_RAW_UNLOCK`](../data/lc_ctrl.hjson#otp_vendor_test_ctrl#volatile_raw_unlock) to 1.
+4. To request a volatile `RAW` -> `TEST_UNLOCKED0` transition SW should set the [`TRANSITION_CTRL.VOLATILE_RAW_UNLOCK`](../data/lc_ctrl.hjson#otp_vendor_test_ctrl#volatile_raw_unlock) to 1.
    Software can check whether volatile unlock is supported by reading the register after writing 1 to it.
    If the mechanism is available, the register reads back as 1, otherwise it reads back 0.
 
-5. If required, software can switch to the external clock via the [`OTP_VENDOR_TEST_CTRL.EXT_CLK_EN`](../data/lc_ctrl.hjson#otp_vendor_test_ctrl#ext_clk_en) register.
+5. If required, software can switch to the external clock via the [`TRANSITION_CTRL.EXT_CLK_EN`](../data/lc_ctrl.hjson#otp_vendor_test_ctrl#ext_clk_en) register.
 
 6. Write `TEST_UNLOCKED0` to [`TRANSITION_TARGET`](../data/lc_ctrl.hjson#transition_target).
    The [`TRANSITION_TOKEN`](../data/lc_ctrl.hjson#transition_token) needs to be set to the **hashed** unlock token value, since the value written will not be passed through KMAC in this case.
 
 7. An optional, but recommended step is to read back and verify the values written in steps 4. - 6. before proceeding with step 8.
 
-8. Write 1 to the [`TRANSITION_CMD.START`](../data/lc_ctrl.hjson#transition_cmd) register to initiate the life cycle transition.
+8. If the goal is to gain access to either of the TAPs that are only available in `TEST_UNLOCKED*` life cycle states, the hardware straps should be applied before proceeding to the next step.
+   The pinmux will resample them if the volatile unlock operation is successful and steer the TAP selection demux accordingly.
 
-9. Poll the [`STATUS`](../data/lc_ctrl.hjson#status) register and wait until either [`STATUS.TRANSITION_SUCCESSFUL`](../data/lc_ctrl.hjson#status) or any of the error bits is asserted.
+9. Write 1 to the [`TRANSITION_CMD.START`](../data/lc_ctrl.hjson#transition_cmd) register to initiate the life cycle transition.
+
+10. Poll the [`STATUS`](../data/lc_ctrl.hjson#status) register and wait until either [`STATUS.TRANSITION_SUCCESSFUL`](../data/lc_ctrl.hjson#status) or any of the error bits is asserted.
    The [`TRANSITION_REGWEN`](../data/lc_ctrl.hjson#transition_regwen) register will be set to 0 while a transition is in progress in order to prevent any accidental modifications of the transition interface registers during this phase.
 
 Note that if a volatile `RAW` unlock operation has been performed, it is not necessary to reset the chip and the life cycle controller accepts further transition commands.
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
index de4011ecf73be..009c93345de0d 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_fsm.sv
@@ -167,6 +167,9 @@ module lc_ctrl_fsm
   // Strap sample override signal.
   logic set_strap_en_override;
 
+  // Registers whether volatile unlock has been successful
+  prim_mubi_pkg::mubi8_t volatile_raw_unlock_success_d, volatile_raw_unlock_success_q;
+
   // SEC_CM: MAIN.CTRL_FLOW.CONSISTENCY
   always_comb begin : p_fsm
     // FSM default state assignments.
@@ -198,6 +201,7 @@ module lc_ctrl_fsm
     // SecVolatileRawUnlockEn AT COMPILETIME FOR PRODUCTION DEVICES.
     // ---------------------------------------------------------------
     set_strap_en_override = 1'b0;
+    volatile_raw_unlock_success_d = volatile_raw_unlock_success_q;
     // ----------- VOLATILE_TEST_UNLOCKED CODE SECTION END -----------
 
     // These signals remain asserted once set to On.
@@ -238,8 +242,8 @@ module lc_ctrl_fsm
         // Note that if the volatile unlock mechanism is available,
         // we have to stop fetching the OTP value after a volatile unlock has succeeded.
         // Otherwise we unconditionally fetch from OTP in this state.
-        if (!(SecVolatileRawUnlockEn && lc_state_q == LcStTestUnlocked0 && lc_cnt_q == LcCnt1) ||
-            !trans_success_o) begin
+        if (!(SecVolatileRawUnlockEn && lc_state_q == LcStTestUnlocked0 && lc_cnt_q != LcCnt0) ||
+            prim_mubi_pkg::mubi8_test_false_loose(volatile_raw_unlock_success_q)) begin
           // Continuously fetch LC state vector from OTP.
           // The state is locked in once a transition is started.
           lc_state_d    = lc_state_i;
@@ -265,13 +269,21 @@ module lc_ctrl_fsm
               !trans_invalid_error_o) begin
             // 128bit token check (without passing it through the KMAC)
             if (unhashed_token_i == RndCnstRawUnlockTokenHashed) begin
-              // we stay in Idle, but update the life cycle state register (volatile).
+              // We stay in Idle, but update the life cycle state register (volatile).
               lc_state_d = LcStTestUnlocked0;
-              lc_cnt_d = LcCnt1;
+              // If the count is 0, we set it to 1 - otherwise we just leave it as is so that the
+              // register value is in sync with what has been programmed to OTP already (there may
+              // have been unsuccessul raw unlock attempts before that already incremented it).
+              lc_cnt_d = (lc_cnt_q == LcCnt0) ? LcCnt1 : lc_cnt_q;
               // Re-sample the DFT straps in the pinmux.
               // This signal will be delayed by several cycles so that the LC_CTRL signals
               // have time to propagate.
               set_strap_en_override = 1'b1;
+              // We have to remember that the transition was successful in order to correctly
+              // disable the continuos sampling of the life cycle state vector coming from OTP.
+              volatile_raw_unlock_success_d = prim_mubi_pkg::MuBi8True;
+              // Indicate that the transition was successful.
+              trans_success_o = 1'b1;
             end else begin
               token_invalid_error_o = 1'b1;
               fsm_state_d = PostTransSt;
@@ -564,22 +576,26 @@ module lc_ctrl_fsm
     // that the life cycle signals have time to propagate (for good measure).
     localparam int NumStrapDelayRegs = 10;
     logic [NumStrapDelayRegs-1:0] strap_en_override_q;
-    always_ff @(posedge clk_i or negedge rst_ni) begin : p_strap_delay_regs
+    always_ff @(posedge clk_i or negedge rst_ni) begin : p_volatile_raw_unlock_reg
       if(!rst_ni) begin
         strap_en_override_q <= '0;
+        volatile_raw_unlock_success_q <= prim_mubi_pkg::MuBi8False;
       end else begin
         strap_en_override_q <= {strap_en_override_q[NumStrapDelayRegs-2:0],
                                 // This is a set-reg that will stay high until the next reset.
                                 set_strap_en_override || strap_en_override_q[0]};
+        volatile_raw_unlock_success_q <= volatile_raw_unlock_success_d;
       end
     end
 
     assign strap_en_override_o = strap_en_override_q[NumStrapDelayRegs-1];
   end else begin : gen_no_strap_delay_regs
     // In this case we tie the strap sampling off.
-    logic unused_set_strap_en_override;
-    assign unused_set_strap_en_override = set_strap_en_override;
+    logic unused_sigs;
+    assign unused_sigs = ^{set_strap_en_override,
+                           volatile_raw_unlock_success_d};
     assign strap_en_override_o = 1'b0;
+    assign volatile_raw_unlock_success_q = prim_mubi_pkg::MuBi8False;
   end
   // ----------- VOLATILE_TEST_UNLOCKED CODE SECTION END -----------
 
diff --git a/hw/ip/pinmux/rtl/pinmux.sv b/hw/ip/pinmux/rtl/pinmux.sv
index 339d026ad46ff..1852f699d5bc0 100644
--- a/hw/ip/pinmux/rtl/pinmux.sv
+++ b/hw/ip/pinmux/rtl/pinmux.sv
@@ -297,6 +297,11 @@ module pinmux
 
     // Detect a change from 0 -> 1 on the override signal (it will stay at 1 afterwards).
     assign strap_en = strap_en_i || (strap_en_override_d && !strap_en_override_q);
+
+    // The strap sampling override shall be set to high exactly once.
+    `ASSUME(LcCtrlStrapSampleOverrideOnce_A,
+        $rose(strap_en_override_i) |-> always strap_en_override_i)
+
   end else begin : gen_no_strap_override
     logic unused_strap_en_override;
     assign unused_strap_en_override = strap_en_override_i;
@@ -625,4 +630,9 @@ module pinmux
 
   // Alert assertions for reg_we onehot check
   `ASSERT_PRIM_REG_WE_ONEHOT_ERROR_TRIGGER_ALERT(RegWeOnehotCheck_A, u_reg, alert_tx_o[0])
+
+  // The strap sampling enable input shall be pulsed high for exactly one cycle after cold boot.
+  `ASSUME(PwrMgrStrapSampleOnce0_A, strap_en_i |=> !strap_en_i)
+  `ASSUME(PwrMgrStrapSampleOnce1_A, $fell(strap_en_i) |-> always !strap_en_i)
+
 endmodule : pinmux
diff --git a/hw/ip/pinmux/rtl/pinmux_strap_sampling.sv b/hw/ip/pinmux/rtl/pinmux_strap_sampling.sv
index 3b6684ebd66fb..02f2501b96a7b 100644
--- a/hw/ip/pinmux/rtl/pinmux_strap_sampling.sv
+++ b/hw/ip/pinmux/rtl/pinmux_strap_sampling.sv
@@ -434,10 +434,6 @@ module pinmux_strap_sampling
   `ASSERT_INIT(dft_strap1_idxRange_A, TargetCfg.dft_strap1_idx >= 0 &&
                                       TargetCfg.dft_strap1_idx < NumIOs)
 
-  // The strap sampling enable input shall be pulsed high for exactly one cycle after cold boot.
-  `ASSUME(PwrMgrStrapSampleOnce0_A, strap_en_i |=> !strap_en_i)
-  `ASSUME(PwrMgrStrapSampleOnce1_A, $fell(strap_en_i) |-> always !strap_en_i)
-
   `ASSERT(RvTapOff0_A, lc_hw_debug_en_i == Off ##2 strap_en_i |=> rv_jtag_o == '0)
   `ASSERT(RvTapOff1_A, pinmux_hw_debug_en[0] == Off |-> rv_jtag_o == '0)
   `ASSERT(DftTapOff0_A, lc_dft_en_i == Off |-> ##2 dft_jtag_o == '0)

PATCH_EOF
