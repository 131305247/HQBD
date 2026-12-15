#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/data/keymgr.hjson b/hw/ip/keymgr/data/keymgr.hjson
index 6c373a9d6687b..3ca2922e74f36 100644
--- a/hw/ip/keymgr/data/keymgr.hjson
+++ b/hw/ip/keymgr/data/keymgr.hjson
@@ -91,9 +91,21 @@
       act:     "rcv"
       package: "rom_ctrl_pkg"
     },
+    { struct:  "logic"
+      type:    "uni"
+      name:    "kmac_en_masking"
+      act:     "rcv"
+    },
   ],
 
   param_list: [
+    { name:      "KmacEnMasking",
+      desc:      "Flag indicating with kmac masking is enabled",
+      type:      "bit",
+      default:   "1",
+      local:     "false",
+      expose:    "true",
+    }
     // Random netlist constants
     { name:      "RndCnstLfsrSeed",
       desc:      "Compile-time random bits for initial LFSR seed",
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index 43a19f1cb445c..50a9f216232a7 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -12,6 +12,7 @@ module keymgr
   import keymgr_reg_pkg::*;
 #(
   parameter logic [NumAlerts-1:0] AlertAsyncOn = {NumAlerts{1'b1}},
+  parameter bit KmacEnMasking                  = 1'b1,
   parameter lfsr_seed_t RndCnstLfsrSeed        = RndCnstLfsrSeedDefault,
   parameter lfsr_perm_t RndCnstLfsrPerm        = RndCnstLfsrPermDefault,
   parameter rand_perm_t RndCnstRandPerm        = RndCnstRandPermDefault,
@@ -44,6 +45,12 @@ module keymgr
   output kmac_pkg::app_req_t kmac_data_o,
   input  kmac_pkg::app_rsp_t kmac_data_i,
 
+  // whether kmac is masked
+  // Note this input is not driving ANY logic directly.  Instead it is only used
+  // as part of assertions.  This is done because if boundary optimization were
+  // ever disabled, it would provide a VERY obvious location for attacks.
+  input kmac_en_masking_i,
+
   // the following signals should eventually be wrapped into structs from other modules
   input lc_ctrl_pkg::lc_tx_t lc_keymgr_en_i,
   input lc_ctrl_pkg::lc_keymgr_div_t lc_keymgr_div_i,
@@ -214,7 +221,9 @@ module keymgr
 
   logic ctrl_state_intg_err;
 
-  keymgr_ctrl u_ctrl (
+  keymgr_ctrl #(
+    .KmacEnMasking(KmacEnMasking)
+  ) u_ctrl (
     .clk_i,
     .rst_ni,
     .en_i(lc_keymgr_en[KeyMgrEnCtrl] == lc_ctrl_pkg::On),
@@ -490,7 +499,6 @@ module keymgr
     assign hw2reg.sw_share1_output[i].de = wipe_key | data_valid & (key_sel == SwKey);
   end
 
-
   /////////////////////////////////////
   //  Alerts and Interrupts
   /////////////////////////////////////
@@ -620,6 +628,11 @@ module keymgr
   `ASSERT_KNOWN(KmacKeyKnownO_A, kmac_key_o.valid)
   `ASSERT_KNOWN(KmacDataKnownO_A, kmac_data_o)
 
+  // kmac parameter consistency
+  // Both modules must be consistent with regards to masking assumptions
+  logic unused_kmac_en_masking;
+  assign unused_kmac_en_masking = kmac_en_masking_i;
+  `ASSERT_INIT(KmacMaskCheck_A, KmacEnMasking == kmac_en_masking_i)
 
 
 endmodule // keymgr
diff --git a/hw/ip/keymgr/rtl/keymgr_ctrl.sv b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
index 39267810cd80d..99ac24532e60c 100644
--- a/hw/ip/keymgr/rtl/keymgr_ctrl.sv
+++ b/hw/ip/keymgr/rtl/keymgr_ctrl.sv
@@ -7,7 +7,9 @@
 
 `include "prim_assert.sv"
 
-module keymgr_ctrl import keymgr_pkg::*; (
+module keymgr_ctrl import keymgr_pkg::*; #(
+  parameter bit KmacEnMasking = 1'b1
+) (
   input clk_i,
   input rst_ni,
 
@@ -180,7 +182,8 @@ module keymgr_ctrl import keymgr_pkg::*; (
   assign sw_binding_unlock_o = adv_en_o & op_ack & ~|error_o;
 
   // check incoming kmac data validity
-  assign kmac_out_valid = valid_data_chk(kmac_data_i[0]) & valid_data_chk(kmac_data_i[1]);
+  assign kmac_out_valid = valid_data_chk(kmac_data_i[0]) &
+                          (~KmacEnMasking | valid_data_chk(kmac_data_i[1]));
 
   // error definition
   assign op_fault_err_d = |fault_o | ~kmac_out_valid | op_fault_err_q;
@@ -277,8 +280,13 @@ module keymgr_ctrl import keymgr_pkg::*; (
       KeyUpdateRoot: begin
         if (root_key_valid_q) begin
           for (int i = 0; i < CDIs; i++) begin
-            key_state_d[i][0] = root_key_i.key_share0;
-            key_state_d[i][1] = root_key_i.key_share1;
+            if (KmacEnMasking) begin : gen_two_share_key
+              key_state_d[i][0] = root_key_i.key_share0;
+              key_state_d[i][1] = root_key_i.key_share1;
+            end else begin : gen_one_share_key
+              key_state_d[i][0] = root_key_i.key_share0 ^ root_key_i.key_share1;
+              key_state_d[i][1] = '0;
+            end
           end
         end
       end
diff --git a/hw/ip/keymgr/rtl/keymgr_input_checks.sv b/hw/ip/keymgr/rtl/keymgr_input_checks.sv
index 8419c959acab4..77420cf2f7b55 100644
--- a/hw/ip/keymgr/rtl/keymgr_input_checks.sv
+++ b/hw/ip/keymgr/rtl/keymgr_input_checks.sv
@@ -8,7 +8,9 @@
 `include "prim_assert.sv"
 
 // We should also check for input validity
-module keymgr_input_checks import keymgr_pkg::*;(
+module keymgr_input_checks import keymgr_pkg::*; #(
+  parameter bit KmacEnMasking = 1'b1
+) (
   input rom_ctrl_pkg::keymgr_data_t rom_digest_i,
   input [2**StageWidth-1:0][31:0] max_key_versions_i,
   input keymgr_stage_e stage_sel_i,
@@ -77,10 +79,11 @@ module keymgr_input_checks import keymgr_pkg::*;(
   logic unused_key_vld;
   assign unused_key_vld = key_i.valid;
 
-  logic [Shares-1:0][MaxWidth-1:0] key_padded;
-  logic [Shares-1:0] key_chk;
+  localparam int KeyShares = KmacEnMasking ? Shares : 1;
+  logic [KeyShares-1:0][MaxWidth-1:0] key_padded;
+  logic [KeyShares-1:0] key_chk;
 
-  for (genvar i = 0; i < Shares; i++) begin : gen_key_chk
+  for (genvar i = 0; i < KeyShares; i++) begin : gen_key_chk
     prim_msb_extend #(
       .InWidth(KeyWidth),
       .OutWidth(MaxWidth)
diff --git a/hw/ip/kmac/data/kmac.hjson b/hw/ip/kmac/data/kmac.hjson
index 21f005a5f84a1..06976fc1f60ea 100644
--- a/hw/ip/kmac/data/kmac.hjson
+++ b/hw/ip/kmac/data/kmac.hjson
@@ -108,6 +108,11 @@
       struct:  "logic",
       width:   "1"
     }
+    { struct:  "logic"
+      type:    "uni"
+      name:    "en_masking"
+      act:     "req"
+    }
   ]
   regwidth: "32"
   registers: [
diff --git a/hw/ip/kmac/rtl/kmac.sv b/hw/ip/kmac/rtl/kmac.sv
index ecf1dccb7745f..145dd2655783b 100644
--- a/hw/ip/kmac/rtl/kmac.sv
+++ b/hw/ip/kmac/rtl/kmac.sv
@@ -53,6 +53,9 @@ module kmac
   output logic intr_fifo_empty_o,
   output logic intr_kmac_err_o,
 
+  // parameter consistency check with keymgr
+  output logic en_masking_o,
+
   // Idle signal
   output logic idle_o
 );
@@ -1014,6 +1017,8 @@ module kmac
     );
   end
 
+  assign en_masking_o = EnMasking;
+
   ////////////////
   // Assertions //
   ////////////////
@@ -1025,6 +1030,7 @@ module kmac
   `ASSERT_KNOWN(TlODValidKnown_A, tl_o.d_valid)
   `ASSERT_KNOWN(TlOAReadyKnown_A, tl_o.a_ready)
   `ASSERT_KNOWN(AlertKnownO_A, alert_tx_o)
+  `ASSERT_KNOWN(EnMaskingKnown_A, en_masking_o)
 
   // Parameter as desired
   `ASSERT_INIT(SecretKeyDivideBy32_A, (kmac_pkg::MaxKeyLen % 32) == 0)
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index 1ac72292ddee5..985a8391df9f8 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -4418,6 +4418,20 @@
           top_signame: clkmgr_aon_idle
           index: 2
         }
+        {
+          name: en_masking
+          struct: logic
+          type: uni
+          act: req
+          width: 1
+          inst_name: kmac
+          default: ""
+          package: ""
+          end_idx: -1
+          top_type: broadcast
+          top_signame: kmac_en_masking
+          index: -1
+        }
         {
           name: tl
           struct: tl
@@ -4461,6 +4475,14 @@
       memory: {}
       param_list:
       [
+        {
+          name: KmacEnMasking
+          desc: Flag indicating with kmac masking is enabled
+          type: bit
+          default: "1"
+          expose: "true"
+          name_top: KeymgrKmacEnMasking
+        }
         {
           name: RndCnstLfsrSeed
           desc: Compile-time random bits for initial LFSR seed
@@ -4724,6 +4746,18 @@
           top_signame: rom_ctrl_keymgr_data
           index: -1
         }
+        {
+          name: kmac_en_masking
+          struct: logic
+          type: uni
+          act: rcv
+          width: 1
+          inst_name: keymgr
+          default: ""
+          package: ""
+          top_signame: kmac_en_masking
+          index: -1
+        }
         {
           name: tl
           struct: tl
@@ -6530,6 +6564,10 @@
         lc_ctrl.kmac_data
         rom_ctrl.kmac_data
       ]
+      kmac.en_masking:
+      [
+        keymgr.kmac_en_masking
+      ]
       clkmgr_aon.idle:
       [
         aes.idle
@@ -15539,6 +15577,20 @@
         top_signame: clkmgr_aon_idle
         index: 2
       }
+      {
+        name: en_masking
+        struct: logic
+        type: uni
+        act: req
+        width: 1
+        inst_name: kmac
+        default: ""
+        package: ""
+        end_idx: -1
+        top_type: broadcast
+        top_signame: kmac_en_masking
+        index: -1
+      }
       {
         name: tl
         struct: tl
@@ -15682,6 +15734,18 @@
         top_signame: rom_ctrl_keymgr_data
         index: -1
       }
+      {
+        name: kmac_en_masking
+        struct: logic
+        type: uni
+        act: rcv
+        width: 1
+        inst_name: keymgr
+        default: ""
+        package: ""
+        top_signame: kmac_en_masking
+        index: -1
+      }
       {
         name: tl
         struct: tl
@@ -18363,6 +18427,17 @@
         suffix: rsp
         default: ""
       }
+      {
+        package: ""
+        struct: logic
+        signame: kmac_en_masking
+        width: 1
+        type: uni
+        end_idx: -1
+        act: req
+        suffix: ""
+        default: "'0"
+      }
       {
         package: ""
         struct: logic
diff --git a/hw/top_earlgrey/data/top_earlgrey.hjson b/hw/top_earlgrey/data/top_earlgrey.hjson
index 1682a506261ec..54e11b5351ac6 100644
--- a/hw/top_earlgrey/data/top_earlgrey.hjson
+++ b/hw/top_earlgrey/data/top_earlgrey.hjson
@@ -810,6 +810,7 @@
       'kmac.app'                : ['keymgr.kmac_data',    // Keymgr needs to be at index 0
                                    'lc_ctrl.kmac_data',   // LC needs to be at index 1
                                    'rom_ctrl.kmac_data'], // ROM needs to be at index 2
+      'kmac.en_masking'         : ['keymgr.kmac_en_masking']
 
       // The idle connection is automatically connected through topgen.
       // The user does not need to explicitly declare anything other than
diff --git a/hw/top_earlgrey/rtl/autogen/chip_earlgrey_cw310.sv b/hw/top_earlgrey/rtl/autogen/chip_earlgrey_cw310.sv
index 6fb96dccde066..d39d4a024f4e4 100644
--- a/hw/top_earlgrey/rtl/autogen/chip_earlgrey_cw310.sv
+++ b/hw/top_earlgrey/rtl/autogen/chip_earlgrey_cw310.sv
@@ -752,6 +752,7 @@ module chip_earlgrey_cw310 #(
     .SecAesAllowForcingMasks(1'b1),
     .SecAesSkipPRNGReseeding(1'b1),
     .KmacEnMasking(0),
+    .KeymgrKmacEnMasking(0),
     .CsrngSBoxImpl(aes_pkg::SBoxImplLut),
     .OtbnRegFile(otbn_pkg::RegFileFPGA),
     .OtpCtrlMemInitFile(OtpCtrlMemInitFile),
diff --git a/hw/top_earlgrey/rtl/autogen/chip_earlgrey_nexysvideo.sv b/hw/top_earlgrey/rtl/autogen/chip_earlgrey_nexysvideo.sv
index c5e834cb96e9c..d7fdac33fa707 100644
--- a/hw/top_earlgrey/rtl/autogen/chip_earlgrey_nexysvideo.sv
+++ b/hw/top_earlgrey/rtl/autogen/chip_earlgrey_nexysvideo.sv
@@ -731,6 +731,7 @@ module chip_earlgrey_nexysvideo #(
     .AesMasking(1'b0),
     .AesSBoxImpl(aes_pkg::SBoxImplLut),
     .KmacEnMasking(1'b0),
+    .KeymgrKmacEnMasking(0),
     .SecAesStartTriggerDelay(0),
     .SecAesAllowForcingMasks(1'b0),
     .SecAesSkipPRNGReseeding(1'b0),
diff --git a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
index da0b027c79b1c..c42f95fd29c81 100644
--- a/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
+++ b/hw/top_earlgrey/rtl/autogen/top_earlgrey.sv
@@ -58,6 +58,7 @@ module top_earlgrey #(
   parameter bit KmacEnMasking = 1,
   parameter int KmacReuseShare = 0,
   // parameters for keymgr
+  parameter bit KeymgrKmacEnMasking = 1,
   // parameters for csrng
   parameter aes_pkg::sbox_impl_e CsrngSBoxImpl = aes_pkg::SBoxImplCanright,
   // parameters for entropy_src
@@ -557,6 +558,7 @@ module top_earlgrey #(
   keymgr_pkg::hw_key_req_t       keymgr_kmac_key;
   kmac_pkg::app_req_t [2:0] kmac_app_req;
   kmac_pkg::app_rsp_t [2:0] kmac_app_rsp;
+  logic       kmac_en_masking;
   logic [4:0] clkmgr_aon_idle;
   jtag_pkg::jtag_req_t       pinmux_aon_lc_jtag_req;
   jtag_pkg::jtag_rsp_t       pinmux_aon_lc_jtag_rsp;
@@ -2098,6 +2100,7 @@ module top_earlgrey #(
       .entropy_o(edn0_edn_req[3]),
       .entropy_i(edn0_edn_rsp[3]),
       .idle_o(clkmgr_aon_idle[2]),
+      .en_masking_o(kmac_en_masking),
       .tl_i(kmac_tl_req),
       .tl_o(kmac_tl_rsp),
 
@@ -2110,6 +2113,7 @@ module top_earlgrey #(
 
   keymgr #(
     .AlertAsyncOn(alert_handler_reg_pkg::AsyncOn[53:52]),
+    .KmacEnMasking(KeymgrKmacEnMasking),
     .RndCnstLfsrSeed(RndCnstKeymgrLfsrSeed),
     .RndCnstLfsrPerm(RndCnstKeymgrLfsrPerm),
     .RndCnstRandPerm(RndCnstKeymgrRandPerm),
@@ -2146,6 +2150,7 @@ module top_earlgrey #(
       .lc_keymgr_en_i(lc_ctrl_lc_keymgr_en),
       .lc_keymgr_div_i(lc_ctrl_lc_keymgr_div),
       .rom_digest_i(rom_ctrl_keymgr_data),
+      .kmac_en_masking_i(kmac_en_masking),
       .tl_i(keymgr_tl_req),
       .tl_o(keymgr_tl_rsp),
 
diff --git a/util/topgen/templates/chiplevel.sv.tpl b/util/topgen/templates/chiplevel.sv.tpl
index 1b2b66941e75f..93e67ba8b9743 100644
--- a/util/topgen/templates/chiplevel.sv.tpl
+++ b/util/topgen/templates/chiplevel.sv.tpl
@@ -1071,6 +1071,7 @@ module chip_${top["name"]}_${target["name"]} (
     .SecAesAllowForcingMasks(1'b1),
     .SecAesSkipPRNGReseeding(1'b1),
     .KmacEnMasking(0),
+    .KeymgrKmacEnMasking(0),
     .CsrngSBoxImpl(aes_pkg::SBoxImplLut),
     .OtbnRegFile(otbn_pkg::RegFileFPGA),
     .OtpCtrlMemInitFile(OtpCtrlMemInitFile),
@@ -1088,6 +1089,7 @@ module chip_${top["name"]}_${target["name"]} (
     .AesMasking(1'b0),
     .AesSBoxImpl(aes_pkg::SBoxImplLut),
     .KmacEnMasking(1'b0),
+    .KeymgrKmacEnMasking(0),
     .SecAesStartTriggerDelay(0),
     .SecAesAllowForcingMasks(1'b0),
     .SecAesSkipPRNGReseeding(1'b0),

PATCH_EOF
