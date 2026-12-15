#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/prim/rtl/prim_mubi12_sync.sv b/hw/ip/prim/rtl/prim_mubi12_sync.sv
index 453cc201f5cbb..c4fab6126fdb7 100644
--- a/hw/ip/prim/rtl/prim_mubi12_sync.sv
+++ b/hw/ip/prim/rtl/prim_mubi12_sync.sv
@@ -27,7 +27,7 @@ module prim_mubi12_sync
   // AsyncOn is set.  If stability checks are on, a 3rd stage of storage is
   // added after the synchronizers and the outputs only updated if the 3rd
   // stage and sychronizer agree.  If they do not agree, the ResetValue is
-  // is output instead.
+  // output instead.
   parameter bit StabilityCheck = 0,
   // Reset value for the sync flops
   parameter mubi12_t ResetValue = MuBi12False
diff --git a/hw/ip/prim/rtl/prim_mubi16_sync.sv b/hw/ip/prim/rtl/prim_mubi16_sync.sv
index 0b052dd205984..6f69a3e31ccb0 100644
--- a/hw/ip/prim/rtl/prim_mubi16_sync.sv
+++ b/hw/ip/prim/rtl/prim_mubi16_sync.sv
@@ -27,7 +27,7 @@ module prim_mubi16_sync
   // AsyncOn is set.  If stability checks are on, a 3rd stage of storage is
   // added after the synchronizers and the outputs only updated if the 3rd
   // stage and sychronizer agree.  If they do not agree, the ResetValue is
-  // is output instead.
+  // output instead.
   parameter bit StabilityCheck = 0,
   // Reset value for the sync flops
   parameter mubi16_t ResetValue = MuBi16False
diff --git a/hw/ip/prim/rtl/prim_mubi4_sync.sv b/hw/ip/prim/rtl/prim_mubi4_sync.sv
index b328cd11995e9..b5836e791610a 100644
--- a/hw/ip/prim/rtl/prim_mubi4_sync.sv
+++ b/hw/ip/prim/rtl/prim_mubi4_sync.sv
@@ -27,7 +27,7 @@ module prim_mubi4_sync
   // AsyncOn is set.  If stability checks are on, a 3rd stage of storage is
   // added after the synchronizers and the outputs only updated if the 3rd
   // stage and sychronizer agree.  If they do not agree, the ResetValue is
-  // is output instead.
+  // output instead.
   parameter bit StabilityCheck = 0,
   // Reset value for the sync flops
   parameter mubi4_t ResetValue = MuBi4False
diff --git a/hw/ip/prim/rtl/prim_mubi8_sync.sv b/hw/ip/prim/rtl/prim_mubi8_sync.sv
index 6ddfea128e45d..45e942974908f 100644
--- a/hw/ip/prim/rtl/prim_mubi8_sync.sv
+++ b/hw/ip/prim/rtl/prim_mubi8_sync.sv
@@ -27,7 +27,7 @@ module prim_mubi8_sync
   // AsyncOn is set.  If stability checks are on, a 3rd stage of storage is
   // added after the synchronizers and the outputs only updated if the 3rd
   // stage and sychronizer agree.  If they do not agree, the ResetValue is
-  // is output instead.
+  // output instead.
   parameter bit StabilityCheck = 0,
   // Reset value for the sync flops
   parameter mubi8_t ResetValue = MuBi8False
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr.sv b/hw/ip/pwrmgr/rtl/pwrmgr.sv
index 11209c8a140aa..e054c0b1342d9 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr.sv
@@ -148,8 +148,8 @@ module pwrmgr
   pwr_flash_t flash_rsp;
   pwr_otp_rsp_t otp_rsp;
 
-  logic rom_ctrl_done;
-  logic rom_ctrl_good;
+  prim_mubi_pkg::mubi4_t rom_ctrl_done;
+  prim_mubi_pkg::mubi4_t rom_ctrl_good;
 
 
   ////////////////////////////
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv b/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv
index de0df84abca07..6e91e5f4ebad3 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr_cdc.sv
@@ -72,8 +72,8 @@ module pwrmgr_cdc import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
   input pwr_ast_rsp_t ast_i,
 
   // rom_ctrl signals
-  input rom_ctrl_done_i,
-  output logic rom_ctrl_done_o
+  input prim_mubi_pkg::mubi4_t rom_ctrl_done_i,
+  output prim_mubi_pkg::mubi4_t rom_ctrl_done_o
 
 );
 
@@ -295,14 +295,15 @@ module pwrmgr_cdc import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;
     .q_o(otp_o)
   );
 
-  prim_flop_2sync #(
-    .Width(1),
-    .ResetValue('0)
+  prim_mubi4_sync #(
+    .NumCopies(1),
+    .AsyncOn(1),
+    .StabilityCheck(1)
   ) u_sync_rom_ctrl (
     .clk_i,
     .rst_ni,
-    .d_i(rom_ctrl_done_i),
-    .q_o(rom_ctrl_done_o)
+    .mubi_i(rom_ctrl_done_i),
+    .mubi_o(rom_ctrl_done_o)
   );
 
   ////////////////////////////////
diff --git a/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv b/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
index 1ed379818bd55..3a570ff309cab 100644
--- a/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
+++ b/hw/ip/pwrmgr/rtl/pwrmgr_fsm.sv
@@ -57,8 +57,8 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
   input flash_idle_i,
 
   // rom_ctrl
-  input rom_ctrl_done_i,
-  input rom_ctrl_good_i,
+  input prim_mubi_pkg::mubi4_t rom_ctrl_done_i,
+  input prim_mubi_pkg::mubi4_t rom_ctrl_good_i,
 
   // pinmux
   output logic strap_o,
@@ -68,6 +68,8 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
   output lc_ctrl_pkg::lc_tx_t fetch_en_o
 );
 
+  import prim_mubi_pkg::mubi4_test_true_strict;
+
   // The code below always assumes the always on domain is index 0
   `ASSERT_INIT(AlwaysOnIndex_A, ALWAYS_ON_DOMAIN == 0)
 
@@ -308,7 +310,8 @@ module pwrmgr_fsm import pwrmgr_pkg::*; import pwrmgr_reg_pkg::*;(
         rst_sys_req_d = '0;
         reset_cause_d = ResetNone;
 
-        if (rom_ctrl_done_i && rom_ctrl_good_i) begin
+        if (mubi4_test_true_strict(rom_ctrl_done_i) &&
+            mubi4_test_true_strict(rom_ctrl_good_i)) begin
           state_d = FastPwrStateActive;
         end
       end
diff --git a/hw/ip/rom_ctrl/dv/cov/rom_ctrl_cov_if.sv b/hw/ip/rom_ctrl/dv/cov/rom_ctrl_cov_if.sv
index a2b3be8f4801e..90d4e1a8b6f7b 100644
--- a/hw/ip/rom_ctrl/dv/cov/rom_ctrl_cov_if.sv
+++ b/hw/ip/rom_ctrl/dv/cov/rom_ctrl_cov_if.sv
@@ -21,6 +21,10 @@ interface rom_ctrl_cov_if (
   bit en_full_cov = 1'b1;
   bit en_intg_cov = 1'b1;
 
+  bit pwrmgr_data_invalid = prim_mubi_pkg::mubi4_test_invalid(pwrmgr_data_o.good);
+  bit pwrmgr_data_good = prim_mubi_pkg::mubi4_test_true_strict(pwrmgr_data_o.good);
+  bit pwrmgr_data_done = prim_mubi_pkg::mubi4_test_true_strict(pwrmgr_data_o.done);
+
   /////////////////////////////////////
   // KMAC APP interface cover points //
   /////////////////////////////////////
@@ -58,14 +62,14 @@ interface rom_ctrl_cov_if (
     option.per_instance = 1;
 
     // Cover rom requests around the time of check completion
-    cp_rom_req_check: coverpoint {rom_tl_i.a_valid, pwrmgr_data_o.done} {
+    cp_rom_req_check: coverpoint {rom_tl_i.a_valid, pwrmgr_data_done} {
       bins req_before_done = (2'b10 => 2'b11);
       bins req_and_done    = (2'b00 => 2'b11);
       bins req_after_done  = (2'b01 => 2'b10);
     }
 
     // Cover csr requests around the time of check completion
-    cp_regs_req_check: coverpoint {regs_tl_i.a_valid, pwrmgr_data_o.done} {
+    cp_regs_req_check: coverpoint {regs_tl_i.a_valid, pwrmgr_data_done} {
       bins req_before_done = (2'b10 => 2'b11);
       bins req_and_done    = (2'b00 => 2'b11);
       bins req_after_done  = (2'b01 => 2'b10);
@@ -84,9 +88,17 @@ interface rom_ctrl_cov_if (
     option.per_instance = 1;
 
     // Cover the check pass and fail case
-    cp_rom_check_condition: coverpoint pwrmgr_data_o.good iff (pwrmgr_data_o.done) {
-      bins check_pass = {1'b1};
-      bins check_fail = {1'b0};
+    cp_rom_check_condition: coverpoint pwrmgr_data_good
+      iff (pwrmgr_data_done) {
+      bins check_pass = {1};
+      bins check_fail = {0};
+    }
+
+    // Cover the invalid case
+    cp_rom_invalid_condition: coverpoint pwrmgr_data_invalid
+      iff (pwrmgr_data_done) {
+      bins check_valid = {1};
+      bins check_invalid = {0};
     }
 
   endgroup
diff --git a/hw/ip/rom_ctrl/dv/env/rom_ctrl_scoreboard.sv b/hw/ip/rom_ctrl/dv/env/rom_ctrl_scoreboard.sv
index e826c43121061..abcfd36d2c975 100644
--- a/hw/ip/rom_ctrl/dv/env/rom_ctrl_scoreboard.sv
+++ b/hw/ip/rom_ctrl/dv/env/rom_ctrl_scoreboard.sv
@@ -13,7 +13,7 @@ class rom_ctrl_scoreboard extends cip_base_scoreboard #(
   bit [DIGEST_SIZE-1:0]          expected_digest;
   bit [kmac_pkg::AppDigestW-1:0] kmac_digest;
   bit                            rom_check_complete;
-  bit                            digest_good;
+  prim_mubi_pkg::mubi4_t         digest_good;
   bit                            pwrmgr_complete;
   bit                            keymgr_complete;
 
@@ -90,7 +90,8 @@ class rom_ctrl_scoreboard extends cip_base_scoreboard #(
       kmac_digest = kmac_rsp.rsp_digest_share0 ^ kmac_rsp.rsp_digest_share1;
       get_expected_digest();
       update_ral_digests();
-      digest_good = (kmac_digest[DIGEST_SIZE-1:0] == expected_digest);
+      digest_good = prim_mubi_pkg::mubi4_bool_to_mubi(
+                    kmac_digest[DIGEST_SIZE-1:0] == expected_digest);
       rom_check_complete = 1'b1;
     end
   endtask
@@ -132,7 +133,7 @@ class rom_ctrl_scoreboard extends cip_base_scoreboard #(
       @(cfg.rom_ctrl_vif.pwrmgr_data or cfg.rom_ctrl_vif.keymgr_data or cfg.under_reset);
       if (cfg.under_reset) continue;
       // Check data sent to pwrmgr
-      if (cfg.rom_ctrl_vif.pwrmgr_data.done) begin
+      if (prim_mubi_pkg::mubi4_test_true_strict(cfg.rom_ctrl_vif.pwrmgr_data.done)) begin
         `DV_CHECK_EQ(pwrmgr_complete, 1'b0, "Spurious pwrmgr signal")
         `DV_CHECK_EQ(cfg.rom_ctrl_vif.pwrmgr_data.good, digest_good, "Incorrect pwrmgr result")
         pwrmgr_complete = 1'b1;
diff --git a/hw/ip/rom_ctrl/rom_ctrl_pkg.core b/hw/ip/rom_ctrl/rom_ctrl_pkg.core
index d1ce9f3279321..1e61784c98972 100644
--- a/hw/ip/rom_ctrl/rom_ctrl_pkg.core
+++ b/hw/ip/rom_ctrl/rom_ctrl_pkg.core
@@ -9,6 +9,7 @@ filesets:
   files_rtl:
     depend:
       - lowrisc:prim:assert
+      - lowrisc:prim:mubi
     files:
       - rtl/rom_ctrl_pkg.sv
       - rtl/rom_ctrl_reg_pkg.sv
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl.sv
index baeb68314f9b0..1f362f863aca1 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl.sv
@@ -318,7 +318,7 @@ module rom_ctrl
     assign exp_digest_de = 1'b0;
     assign exp_digest_idx = '0;
 
-    assign pwrmgr_data_o = '{done: 1'b1, good: 1'b1};
+    assign pwrmgr_data_o = PWRMGR_DATA_DEFAULT;
     // Send something other than '1 or '0 because the key manager has an "all ones" and an "all
     // zeros" check.
     assign keymgr_data_o = '{data: {128{2'b10}}, valid: 1'b1};
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
index 9ba3def2b813d..c50b665407002 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_fsm.sv
@@ -53,6 +53,8 @@ module rom_ctrl_fsm
   output logic                       alert_o
 );
 
+  import prim_mubi_pkg::mubi4_bool_to_mubi;
+
   localparam int AW = vbits(RomDepth);
   localparam int TAW = vbits(TopCount);
 
@@ -228,7 +230,8 @@ module rom_ctrl_fsm
   assign exp_digest_idx_o = rel_addr;
 
   // Pass the 'done' and 'good' signals directly from the checker
-  assign pwrmgr_data_o = '{done: (state_q == Done), good: checker_good};
+  assign pwrmgr_data_o = '{done: mubi4_bool_to_mubi(state_q == Done),
+                           good: mubi4_bool_to_mubi(checker_good)};
 
   // Pass the digest all-at-once to the keymgr
   assign keymgr_data_o = '{data: digest_i, valid: (state_q == Done)};
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_pkg.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_pkg.sv
index d0ddd8b596e96..326db5c55cf63 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_pkg.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_pkg.sv
@@ -9,13 +9,13 @@ package rom_ctrl_pkg;
   parameter int AlertFatal = 0;
 
   typedef struct packed {
-    logic done;
-    logic good;
+    prim_mubi_pkg::mubi4_t done;
+    prim_mubi_pkg::mubi4_t good;
   } pwrmgr_data_t;
 
   parameter pwrmgr_data_t PWRMGR_DATA_DEFAULT = '{
-    done: 1'b1,
-    good: 1'b1
+    done: prim_mubi_pkg::MuBi4True,
+    good: prim_mubi_pkg::MuBi4True
   };
 
   typedef struct packed {
diff --git a/util/design/data/prim_mubi_sync.sv.tpl b/util/design/data/prim_mubi_sync.sv.tpl
index e44a0ce10a785..3d0f5ba76bfe2 100644
--- a/util/design/data/prim_mubi_sync.sv.tpl
+++ b/util/design/data/prim_mubi_sync.sv.tpl
@@ -27,7 +27,7 @@ module prim_mubi${n_bits}_sync
   // AsyncOn is set.  If stability checks are on, a 3rd stage of storage is
   // added after the synchronizers and the outputs only updated if the 3rd
   // stage and sychronizer agree.  If they do not agree, the ResetValue is
-  // is output instead.
+  // output instead.
   parameter bit StabilityCheck = 0,
   // Reset value for the sync flops
   parameter mubi${n_bits}_t ResetValue = MuBi${n_bits}False

PATCH_EOF
