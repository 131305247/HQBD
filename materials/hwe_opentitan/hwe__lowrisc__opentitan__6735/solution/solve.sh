#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/kmac/doc/_index.md b/hw/ip/kmac/doc/_index.md
index b5f45420f7d57..cbbfe8eef85b7 100644
--- a/hw/ip/kmac/doc/_index.md
+++ b/hw/ip/kmac/doc/_index.md
@@ -256,7 +256,97 @@ The refresh does not block the internal entropy expansion operation.
 
 ### Error Report
 
-_TBD_
+This section explains the errors KMAC HWIP raises during the hasing operations, their meanings, and the error handling process.
+
+KMAC HWIP has the error checkers in its internal datapath.
+If the checkers detect errors, whether they are triggered by the SW mis-configure, or HW malfunctions, they report the error to {{< regref "ERR_CODE" >}} and raise an `kmac_error` interrupt.
+Each error code gives debugging information at the lower 24 bits of {{< regref "ERR_CODE" >}}.
+
+Value | Error Code | Description
+------|------------|-------------
+0x01  | KeyNotValid | In KMAC mode with the sideloaded key, the IP raises an error if the sideloaded secret key is not ready.
+0x02  | SwPushedMsgFifo | MsgFifo is updated while not being in the Message Feed state.
+0x03  | SwIssuedCmdInAppActive | SW issued a command while the application interface is being used
+0x04  | WaitTimerExpired | EDN has not responded within the wait timer limit.
+0x05  | IncorrectEntropyMode | When SW sets `entropy_ready`, the `entropy_mode` is neither SW nor EDN.
+0x06  | UnexpectedModeStrength | SHA3 mode and Keccak Strength combination is not expected.
+0x07  | IncorrectFunctionName | In KMAC mode, the PREFIX has the value other than `encoded_string("KMAC")`
+0x08  | SwCmdSequence | SW does not follow the guided sequence, `start` -> `process` -> {`run` ->} `done`
+0x80  | Sha3Control | SW may receive Sha3Control error along with `SwCmdSequence` error. Can be ignored.
+
+#### KeyNotValid (0x01)
+
+The `KeyNotValid` error is raised in the application interface module.
+When a KMAC application requests a hashing operation, the module checks if the sideloaded key is ready.
+If the key is not ready, the module reports `KeyNotValid` error and moves to dead-end state and waits the IP reset.
+
+This error does not provide any additional information.
+
+#### SwPushedMsgFifo (0x02)
+
+The `SwPushedMsgFifo` error happens when the Message FIFO receives TL-UL transactions while the application interface is busy.
+The Message FIFO drops the request.
+
+The IP reports the error with an info field.
+
+Bits    | Name        | Description
+--------|-------------|-------------
+[23:16] | reserved    | all zero
+[15:8]  | kmac_app_st | KMAC_APP FSM state.
+[7:0]   | mux_sel     | Current APP Mux selection. 0: None, 1: SW, 2: App
+
+#### SwIssuedCmdInAppActive (0x03)
+
+If the SW issues any commands while the application interface is being used, the module reports `SwIssuedCmdInAppActive` error.
+The received command does not affect the Application process.
+The request is dropped by the KMAC_APP module.
+
+The lower 3 bits of {{< regref "ERR_CODE" >}} contains the received command from the SW.
+#### WaitTimerExpired (0x04)
+
+The SW may set the EDN wait timer to exit from EDN request state if the response from EDN takes long.
+If the timer expires, the module cancels the transaction and report the `WaitTimerExpired` error.
+
+When this error happens, the state machine in KMAC_ENTROPY module moves to Wait state.
+In that state, it keeps using the pre-generated entropy and asserting the entropy valid signal.
+It asserts the entropy valid signal to complete the current hashing operation.
+If the module does not complete, or flush the pending operation, it creates the back pressure to the message FIFO.
+Then, the SW may not be able to access the KMAC IP at all, as the crossbar is stuck.
+
+The SW may move the state machine to the reset state by issuing {{<regref "CFG.err_processed" >}}.
+
+#### IncorrectEntropyMode (0x05)
+
+If SW misconfigures the entropy mode and let the entropy module prepare the random data, the module reports `IncorrectEntropyMode` error.
+The state machine moves to Wait state after reporting the error.
+
+The SW may move the state machine to the reset state by issuing {{<regref "CFG.err_processed" >}}.
+
+#### UnexpectedModeStrength (0x06)
+
+When the SW issues `Start` command, the KMAC_ERRCHK module checks the {{< regref "CFG.mode" >}} and {{< regref "CFG.kstrength" >}}.
+The KMAC HWIP assumes the combinations of two to be **SHA3-224**, **SHA3-256**, **SHA3-384**, **SHA3-512**, **SHAKE-128**, **SHAKE-256**, **cSHAKE-128**, and **cSHAKE-256**.
+If the combination of the `mode` and `kstrength` does not fall into above, the module reports the `UnexpectedModeStrength` error.
+
+However, the KMAC HWIP proceeds the hashing operation as other combinations does not cause any malfunctions inside the IP.
+The SW may get the incorrect digest value.
+
+#### IncorrectFunctionName (0x07)
+
+If {{< regref "CFG.kmac_en" >}} is set and the SW issues the `Start` command, the KMAC_ERRCHK checks if the {{< regref "PREFIX" >}} has correct function name, `encode_string("KMAC")`.
+If the value does not match to the byte form of `encode_string("KMAC")` (`0x4341_4D4B_2001`), it reports the `IncorrectFunctionName` error.
+
+As same as `UnexpectedModeStrength` error, this error does not block the hashing operation.
+The SW may get the incorrect signature value.
+
+#### SwCmdSequence (0x08)
+
+The KMAC_ERRCHK module checks the SW issued commands if it follows the guideline.
+If the SW issues the command that is not relavant to the current context, the module reports the `SwCmdSequence` error.
+The lower 3bits of the {{< regref "ERR_CODE" >}} contains the received command.
+
+This error, however, does not stop the KMAC HWIP.
+The incorrect command is dropped at the following datapath, SHA3 core.
 
 # Programmers Guide
 
diff --git a/hw/ip/kmac/dv/env/kmac_env_cov.sv b/hw/ip/kmac/dv/env/kmac_env_cov.sv
index e56da96be9230..9c2975b0d4897 100644
--- a/hw/ip/kmac/dv/env/kmac_env_cov.sv
+++ b/hw/ip/kmac/dv/env/kmac_env_cov.sv
@@ -308,7 +308,7 @@ class kmac_env_cov extends cip_base_env_cov #(.CFG_T(kmac_env_cfg));
       bins err_none = {kmac_pkg::ErrNone};
       bins err_key_not_valid = {kmac_pkg::ErrKeyNotValid};
       bins err_sw_pushed_msg_fifo = {kmac_pkg::ErrSwPushedMsgFifo};
-      bins err_sw_pushed_wrong_cmd = {kmac_pkg::ErrSwPushedWrongCmd};
+      bins err_sw_issued_cmd_in_app_active = {kmac_pkg::ErrSwIssuedCmdInAppActive};
       bins err_wait_timer_expired = {kmac_pkg::ErrWaitTimerExpired};
       bins err_incorrect_entropy_mode = {kmac_pkg::ErrIncorrectEntropyMode};
 
diff --git a/hw/ip/kmac/kmac.core b/hw/ip/kmac/kmac.core
index 8fe272875366e..fd43b01d50435 100644
--- a/hw/ip/kmac/kmac.core
+++ b/hw/ip/kmac/kmac.core
@@ -24,6 +24,7 @@ filesets:
       - rtl/kmac_staterd.sv
       - rtl/kmac_app.sv
       - rtl/kmac_entropy.sv
+      - rtl/kmac_errchk.sv
       - rtl/kmac_reg_pkg.sv
       - rtl/kmac_reg_top.sv
       - rtl/kmac.sv
diff --git a/hw/ip/kmac/rtl/kmac.sv b/hw/ip/kmac/rtl/kmac.sv
index 849d83252f378..ba3f1e3484540 100644
--- a/hw/ip/kmac/rtl/kmac.sv
+++ b/hw/ip/kmac/rtl/kmac.sv
@@ -210,6 +210,8 @@ module kmac
   sha3_pkg::sha3_mode_e       reg_sha3_mode,       app_sha3_mode;
   sha3_pkg::keccak_strength_e reg_keccak_strength, app_keccak_strength;
 
+  // Indicating AppIntf is active. This signal is used to check SW error
+  logic app_active;
 
   // Command
   // sw_cmd is the command written by SW
@@ -234,11 +236,14 @@ module kmac
   sha3_pkg::err_t sha3_err;
 
   // KeyMgr Error response
-  kmac_pkg::err_t keymgr_err;
+  kmac_pkg::err_t app_err;
 
   // Entropy Generator Error
   kmac_pkg::err_t entropy_err;
 
+  // Error checker
+  kmac_pkg::err_t errchecker_err;
+
   logic err_processed;
 
   //////////////////////////////////////
@@ -437,21 +442,39 @@ module kmac
   // As of now, only SHA3 error exists. More error codes will be added.
 
   logic event_error;
-  assign event_error =  sha3_err.valid | keymgr_err.valid | entropy_err.valid;
+  assign event_error = sha3_err.valid    | app_err.valid
+                     | entropy_err.valid | errchecker_err.valid;
 
   // Assing error code to the register
   assign hw2reg.err_code.de = event_error;
 
   always_comb begin
-    if (sha3_err.valid) begin
-      hw2reg.err_code.d = {sha3_err.code , sha3_err.info};
-    end else if (keymgr_err.valid) begin
-      hw2reg.err_code.d = {keymgr_err.code, keymgr_err.info};
-    end else if (entropy_err.valid) begin
-      hw2reg.err_code.d = {entropy_err.code, entropy_err.info};
-    end else begin
-      hw2reg.err_code.d = '0;
-    end
+    hw2reg.err_code.d = '0;
+
+    priority case (1'b 1)
+      // app_err has the highest priority. If SW issues an incorrect command
+      // while app is in active state, the error from AppIntf is passed
+      // through.
+      app_err.valid: begin
+        hw2reg.err_code.d = {app_err.code, app_err.info};
+      end
+
+      errchecker_err.valid: begin
+        hw2reg.err_code.d = {errchecker_err.code , errchecker_err.info};
+      end
+
+      sha3_err.valid: begin
+        hw2reg.err_code.d = {sha3_err.code , sha3_err.info};
+      end
+
+      entropy_err.valid: begin
+        hw2reg.err_code.d = {entropy_err.code, entropy_err.info};
+      end
+
+      default: begin
+        hw2reg.err_code.d = '0;
+      end
+    endcase
   end
 
   prim_intr_hw #(.Width(1)) intr_kmac_err (
@@ -752,6 +775,8 @@ module kmac
     .absorbed_i (sha3_absorbed), // from SHA3
     .absorbed_o (event_absorbed), // to SW
 
+    .app_active_o(app_active),
+
     .error_i  (sha3_err.valid),
 
     // Command interface
@@ -759,7 +784,7 @@ module kmac
     .cmd_o    (kmac_cmd),
 
     // Error report
-    .error_o (keymgr_err)
+    .error_o (app_err)
 
   );
 
@@ -807,6 +832,31 @@ module kmac
     .endian_swap_i (reg2hw.cfg.state_endianness.q)
   );
 
+  // Error checker
+  kmac_errchk u_errchk (
+    .clk_i,
+    .rst_ni,
+
+    // Configurations
+    .cfg_mode_i    (reg_sha3_mode      ),
+    .cfg_strength_i(reg_keccak_strength),
+
+    .kmac_en_i      (reg_kmac_en        ),
+    .cfg_prefix_6B_i(reg_ns_prefix[47:0]), // first 6B of PREFIX
+
+    // SW commands
+    .sw_cmd_i(sw_cmd),
+
+    // Status from KMAC_APP
+    .app_active_i(app_active),
+
+    // Status from SHA3 core
+    .sha3_absorbed_i(sha3_absorbed       ),
+    .keccak_done_i  (sha3_block_processed),
+
+    .error_o(errchecker_err)
+  );
+
   // Entropy Generator
   if (EnMasking == 1) begin : gen_entropy
     logic entropy_req, entropy_ack, entropy_fips;
diff --git a/hw/ip/kmac/rtl/kmac_app.sv b/hw/ip/kmac/rtl/kmac_app.sv
index c646575faf9b2..c9b077e975cc7 100644
--- a/hw/ip/kmac/rtl/kmac_app.sv
+++ b/hw/ip/kmac/rtl/kmac_app.sv
@@ -88,6 +88,9 @@ module kmac_app
   // to SW
   output logic absorbed_o,
 
+  // To status
+  output logic app_active_o,
+
   // Error input
   // This error comes from KMAC/SHA3 engine.
   // KeyMgr interface delivers the error signal to KeyMgr to drop the current op
@@ -179,13 +182,6 @@ module kmac_app
     StKeyMgrErrKeyNotValid = 4'b 1111
   } keyctrl_st_e;
 
-  typedef enum logic [2:0] {
-    SelNone = 3'b 000,
-    SelApp = 3'b 101,
-    SelOutLen = 3'b 110,
-    SelSw = 3'b 010
-  } mux_sel_e ;
-
   /////////////
   // Signals //
   /////////////
@@ -214,7 +210,7 @@ module kmac_app
 
   // state output
   // Mux selection signal
-  mux_sel_e mux_sel;
+  app_mux_sel_e mux_sel;
 
   // Error checking logic
 
@@ -487,22 +483,20 @@ module kmac_app
   always_comb begin
     mux_err = '{valid: 1'b 0, code: ErrNone, info: '0};
 
-    if (mux_sel != SelSw) begin
-      if (sw_valid_i) begin
-        // If SW writes message into FIFO
-        mux_err = '{
-          valid: 1'b 1,
-          code: ErrSwPushedMsgFifo,
-          info: 24'({8'h 00, 8'(st), 8'(mux_sel)})
-        };
-      end else if (!(sw_cmd_i inside {CmdNone, CmdStart})) begin
-        // If SW issues command except start
-        mux_err = '{
-          valid: 1'b 1,
-          code: ErrSwPushedWrongCmd,
-          info: 24'(sw_cmd_i)
-        };
-      end
+    if (mux_sel != SelSw && sw_valid_i) begin
+      // If SW writes message into FIFO
+      mux_err = '{
+        valid: 1'b 1,
+        code: ErrSwPushedMsgFifo,
+        info: 24'({8'h 00, 8'(st), 8'(mux_sel)})
+      };
+    end else if (app_active_o && sw_cmd_i != CmdNone) begin
+      // If SW issues command except start
+      mux_err = '{
+        valid: 1'b 1,
+        code: ErrSwIssuedCmdInAppActive,
+        info: 24'(sw_cmd_i)
+      };
     end
   end
 
@@ -618,6 +612,10 @@ module kmac_app
     end
   end
 
+  // Status
+  assign app_active_o = (st inside {StAppCfg, StAppMsg, StAppOutLen,
+                                    StAppProcess, StAppWait});
+
   // Error Reporting ==========================================================
   always_comb begin
     priority casez ({fsm_err.valid, mux_err.valid})
diff --git a/hw/ip/kmac/rtl/kmac_errchk.sv b/hw/ip/kmac/rtl/kmac_errchk.sv
new file mode 100644
index 0000000000000..34f108c36095f
--- /dev/null
+++ b/hw/ip/kmac/rtl/kmac_errchk.sv
@@ -0,0 +1,300 @@
+// Copyright lowRISC contributors.
+// Licensed under the Apache License, Version 2.0, see LICENSE for details.
+// SPDX-License-Identifier: Apache-2.0
+//
+// KMAC Error Checking logic
+//
+// `kmac_err` module checks the SW introduced errors.
+//  1. SW command sequencing error.
+//  2. SW configuration error.
+//
+// ## SW Command Sequencing Error
+//
+// KMAC assumes the application interface and the SW register interface to
+// follow the specific sequence. It expects the requester to send the `Start`
+// command then push the message body. The `Process` command follows the message
+// body. The SW may issue `Run` command if it needs the digest result more than
+// a block rate. Then SW completes the hash operation with `Done` command.
+//
+// This `kmac_err` module checks if the SW issues the correct command. If not,
+// it reports the error via ERR_CODE register.
+//
+// However, the logic does not prevent the error-ed command to be propagated.
+// The unexpected commands are filtered by each individual submodule.
+//
+// st := { Idle, MsgFeed, Processing, Absorbed, Squeeze}
+//
+// allowed := {
+//   Idle :      { Start     },
+//   MsgFeed:    { Process   },
+//   Processing: { None      },
+//   Absorbed:   { Run, Done },
+//   Squeeze:    { None      }
+// }
+//
+// ## SW Configuration Error
+//
+// `kmac_errchk` module checks if SW configured correct combinations of the
+// configuration registers when the hashing operation begins.
+//
+// 1. Mode & Strength combinations
+// 2. Kmac Prefix
+// * sideload & key_valid -> Checker in kmac_core
+
+module kmac_errchk
+  import kmac_pkg::*;
+  import sha3_pkg::sha3_mode_e;
+  import sha3_pkg::keccak_strength_e;
+(
+  input clk_i,
+  input rst_ni,
+
+  // Configurations
+  input sha3_mode_e       cfg_mode_i,
+  input keccak_strength_e cfg_strength_i,
+
+  input        kmac_en_i,
+  input [47:0] cfg_prefix_6B_i, // first 6B of PREFIX
+
+  // SW commands
+  input kmac_cmd_e sw_cmd_i,
+
+  // Status from KMAC_APP
+  input app_active_i,
+
+  // Status from SHA3 core
+  input sha3_absorbed_i,
+  input keccak_done_i,
+
+  output err_t error_o
+);
+
+  // sha3_pkg::sha3_mode_e
+  import sha3_pkg::L128;
+  import sha3_pkg::L224;
+  import sha3_pkg::L256;
+  import sha3_pkg::L384;
+  import sha3_pkg::L512;
+
+  // sha3_pkg::keccak_strength_e
+  import sha3_pkg::Sha3;
+  import sha3_pkg::Shake;
+  import sha3_pkg::CShake;
+
+  /////////////////
+  // Definitions //
+  /////////////////
+  typedef enum logic [2:0] {
+    StIdle,
+    StMsgFeed,
+    StProcessing,
+    StAbsorbed,
+    StSqueezing
+  } st_e;
+  st_e st, st_d;
+
+  /////////////
+  // Signals //
+  /////////////
+
+  // `err_swsequence` occurs when SW issues wrong command
+  logic err_swsequence;
+
+  // `err_modestrength` occcurs when Mode & Strength combinations are not
+  // allowed. This error does not block the hashing operation.
+  logic err_modestrength;
+
+  // `err_prefix` occurs when the first 6B of !!PREFIX is not
+  // `encode_string("KMAC")` and kmac is enabled. This error does not block the
+  // KMAC operation.
+  logic err_prefix;
+
+  ///////////////////
+  // Error Checker //
+  ///////////////////
+
+  // SW sequence Error
+  // info field: Current state, Received command
+  always_comb begin
+    err_swsequence = 1'b 0;
+
+    unique case (st)
+      StIdle: begin
+        // Allow Start command only
+        if (!(sw_cmd_i inside {CmdNone, CmdStart})) begin
+          err_swsequence = 1'b 1;
+        end
+      end
+
+      StMsgFeed: begin
+        // Allow Process only
+        if (!(sw_cmd_i inside {CmdNone, CmdProcess})) begin
+          err_swsequence = 1'b 1;
+        end
+      end
+
+      StProcessing: begin
+        if (sw_cmd_i != CmdNone) begin
+          err_swsequence = 1'b 1;
+        end
+      end
+
+      StAbsorbed: begin
+        // Allow ManualRun and Done
+        if (!(sw_cmd_i inside {CmdNone, CmdManualRun, CmdDone})) begin
+          err_swsequence = 1'b 1;
+        end
+      end
+
+      StSqueezing: begin
+        if (sw_cmd_i != CmdNone) begin
+          err_swsequence = 1'b 1;
+        end
+      end
+
+      default: begin
+        err_swsequence = 1'b 0;
+      end
+    endcase
+  end
+
+  // Mode & Strength
+  always_comb begin : check_modestrength
+    err_modestrength = 1'b 0;
+
+    if (st == StIdle && st_d == StMsgFeed) begin
+      // When moving to the next stage, checks the config
+      if (!((cfg_mode_i == Sha3 &&
+             cfg_strength_i inside {L224, L256, L384, L512}) ||
+            ((cfg_mode_i == Shake || cfg_mode_i == CShake) &&
+             (cfg_strength_i inside {L128, L256})))) begin
+        err_modestrength = 1'b 1;
+      end
+    end
+  end : check_modestrength
+
+
+  // Check prefix 6B is `encode_string("KMAC")`
+  always_comb begin : check_prefix
+    err_prefix = 1'b 0;
+
+    if (st == StIdle && st_d == StMsgFeed && kmac_en_i) begin
+      if (cfg_prefix_6B_i != EncodedStringKMAC) begin
+        err_prefix = 1'b 1;
+      end
+    end
+  end : check_prefix
+
+
+  // Return error code
+  err_t err;
+  always_comb begin : err_return
+    err = '{valid: 1'b0, code: ErrNone, info: '0};
+
+    priority case (1'b 1)
+      err_swsequence: begin
+        err = '{ valid: 1'b 1,
+                 code: ErrSwCmdSequence,
+                 info: {5'h0,
+                        {err_swsequence, err_modestrength, err_prefix},
+                        8'h0,
+                        {1'b0, st, sw_cmd_i}
+                       }
+               };
+      end
+
+      err_modestrength: begin
+        err = '{ valid: 1'b 1,
+                 code:  ErrUnexpectedModeStrength,
+                 info:  { 5'h 0,
+                          {err_swsequence, err_modestrength, err_prefix},
+                          8'h 0,
+                          {2'b 00, cfg_mode_i},
+                          {1'b 0,  cfg_strength_i}
+                        }
+               };
+      end
+
+      err_prefix: begin
+        err = '{ valid: 1'b 1,
+                 code:  ErrIncorrectFunctionName,
+                 info:  { 5'h 0,
+                          {err_swsequence, err_modestrength, err_prefix},
+                          16'h 0000
+                        }
+               };
+      end
+
+      default: begin
+        err = '{valid: 1'b0, code: ErrNone, info: '0};
+      end
+    endcase
+  end : err_return
+
+  assign error_o = err;
+
+  // If below failed, revise err_swsequence error response info field.
+  `ASSERT_INIT(ExpectedStSwCmdBits_A, $bits(st) == 3 && $bits(sw_cmd_i) == 4)
+
+  // If failed, revise err_modestrength error info field.
+  `ASSERT_INIT(ExpectedModeStrengthBits_A,
+               $bits(cfg_mode_i) == 2 && $bits(cfg_strength_i) == 3)
+
+
+  ///////////////////
+  // State Machine //
+  ///////////////////
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      st <= StIdle;
+    end else begin
+      st <= st_d;
+    end
+  end
+
+  always_comb begin : next_state
+    st_d = st;
+
+    unique case (st)
+      StIdle: begin
+        if (!app_active_i && sw_cmd_i == CmdStart) begin
+          // Proceed to the next state only when the SW issues the Start command
+          // in a valid period.
+          st_d = StMsgFeed;
+        end
+      end
+
+      StMsgFeed: begin
+        if (sw_cmd_i == CmdProcess) begin
+          st_d = StProcessing;
+        end
+      end
+
+      StProcessing: begin
+        if (sha3_absorbed_i) begin
+          st_d = StAbsorbed;
+        end
+      end
+
+      StAbsorbed: begin
+        if (sw_cmd_i == CmdManualRun) begin
+          st_d = StSqueezing;
+        end else if (sw_cmd_i == CmdDone) begin
+          st_d = StIdle;
+        end
+      end
+
+      StSqueezing: begin
+        if (keccak_done_i) begin
+          st_d = StAbsorbed;
+        end
+      end
+
+      default: begin
+        st_d = StIdle;
+      end
+    endcase
+  end : next_state
+  `ASSERT_KNOWN(StKnown_A, st)
+
+endmodule : kmac_errchk
diff --git a/hw/ip/kmac/rtl/kmac_pkg.sv b/hw/ip/kmac/rtl/kmac_pkg.sv
index 645cd862afb71..4d022515f2fb1 100644
--- a/hw/ip/kmac/rtl/kmac_pkg.sv
+++ b/hw/ip/kmac/rtl/kmac_pkg.sv
@@ -118,6 +118,9 @@ package kmac_pkg;
     AppKMAC   = 2
   } app_mode_e;
 
+  // Predefined encoded_string
+  parameter logic [15:0] EncodedStringEmpty = 16'h 0001;
+  parameter logic [47:0] EncodedStringKMAC = 48'h 4341_4D4B_2001;
   parameter int unsigned NSPrefixW = sha3_pkg::NSRegisterSize*8;
 
   typedef struct packed {
@@ -164,6 +167,17 @@ package kmac_pkg;
     }
   };
 
+  // Exporting the app internal mux selection enum into the package. So that DV
+  // can use this enum in its scoreboard.
+  typedef enum logic [2:0] {
+    SelNone   = 3'b 000,
+    SelApp    = 3'b 101,
+    SelOutLen = 3'b 110,
+    SelSw     = 3'b 010
+  } app_mux_sel_e ;
+
+
+
   // MsgWidth : 64
   // MsgStrbW : 8
   parameter int unsigned AppDigestW = 256;
@@ -227,9 +241,9 @@ package kmac_pkg;
     //   - Sw writes data into Msg FIFO when KeyMgr is in operating
     ErrSwPushedMsgFifo = 8'h 02,
 
-    // ErrSwPushWrongCmd
-    //  - Sw writes any command except CmdStart when Idle.
-    ErrSwPushedWrongCmd = 8'h 03,
+    // ErrSwIssuedCmdInAppActive
+    //  - Sw writes any command while AppIntf is in active.
+    ErrSwIssuedCmdInAppActive = 8'h 03,
 
     // ErrWaitTimerExpired
     // Entropy Wait timer expired. Something wrong on EDN i/f
@@ -237,7 +251,16 @@ package kmac_pkg;
 
     // ErrIncorrectEntropyMode
     // Incorrect Entropy mode when entropy is ready
-    ErrIncorrectEntropyMode = 8'h 05
+    ErrIncorrectEntropyMode = 8'h 05,
+
+    // ErrUnexpectedModeStrength
+    ErrUnexpectedModeStrength = 8'h 06,
+
+    // ErrIncorrectFunctionName "KMAC"
+    ErrIncorrectFunctionName = 8'h 07,
+
+    // ErrSwCmdSequence
+    ErrSwCmdSequence = 8'h 08
   } err_code_e;
 
   typedef struct packed {

PATCH_EOF
