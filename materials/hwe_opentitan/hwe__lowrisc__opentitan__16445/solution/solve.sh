#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/aes/pre_syn/syn_yosys.sh b/hw/ip/aes/pre_syn/syn_yosys.sh
index 2a2e445c695eb..48e8e26f3ad4e 100755
--- a/hw/ip/aes/pre_syn/syn_yosys.sh
+++ b/hw/ip/aes/pre_syn/syn_yosys.sh
@@ -151,7 +151,7 @@ for file in "$LR_SYNTH_SRC_DIR"/rtl/*.sv; do
     # Remove the StateEnumT parameter from prim_sparse_fsm_flop instances. Yosys doesn't seem to
     # support this.
     sed -i '/\.StateEnumT(logic \[.*/d' $LR_SYNTH_OUT_DIR/generated/${module}.v
-    sed -i '/\.StateEnumT_StateWidth(.*/d' $LR_SYNTH_OUT_DIR/generated/${module}.v
+    sed -i '/\.StateEnumT_aes_pkg.*(.*/d' $LR_SYNTH_OUT_DIR/generated/${module}.v
 done
 
 #-------------------------------------------------------------------------
diff --git a/hw/ip/aes/rtl/aes_cipher_control.sv b/hw/ip/aes/rtl/aes_cipher_control.sv
index ee5589d6a97ae..4d083896d12ff 100644
--- a/hw/ip/aes/rtl/aes_cipher_control.sv
+++ b/hw/ip/aes/rtl/aes_cipher_control.sv
@@ -323,7 +323,9 @@ module aes_cipher_control import aes_pkg::*;
       key_dec_sel_o   = key_dec_sel_e'({key_dec_sel_o}     | {mr_key_dec_sel[i]});
       key_words_sel_o = key_words_sel_e'({key_words_sel_o} | {mr_key_words_sel[i]});
       round_key_sel_o = round_key_sel_e'({round_key_sel_o} | {mr_round_key_sel[i]});
+    end
 
+    for (int i = 0; i < Sp2VWidth; i++) begin
       if (state_sel_o     != mr_state_sel[i]     ||
           add_rk_sel_o    != mr_add_rk_sel[i]    ||
           key_full_sel_o  != mr_key_full_sel[i]  ||
@@ -345,7 +347,9 @@ module aes_cipher_control import aes_pkg::*;
     rnd_ctr_err = 1'b0;
     for (int i = 0; i < Sp2VWidth; i++) begin
       rnd_ctr |= mr_rnd_ctr[i];
+    end
 
+    for (int i = 0; i < Sp2VWidth; i++) begin
       if (rnd_ctr != mr_rnd_ctr[i]) begin
         rnd_ctr_err = 1'b1;
       end
diff --git a/hw/ip/aes/rtl/aes_control.sv b/hw/ip/aes/rtl/aes_control.sv
index f91879c3f31fb..8924b2c0ba819 100644
--- a/hw/ip/aes/rtl/aes_control.sv
+++ b/hw/ip/aes/rtl/aes_control.sv
@@ -487,7 +487,9 @@ module aes_control
       add_state_out_sel_o = add_so_sel_e'({add_state_out_sel_o} | {mr_add_state_out_sel[i]});
       key_init_sel_o      = key_init_sel_e'({key_init_sel_o}    | {mr_key_init_sel[i]});
       iv_sel_o            = iv_sel_e'({iv_sel_o}                | {mr_iv_sel[i]});
+    end
 
+    for (int i = 0; i < Sp2VWidth; i++) begin
       if (data_in_prev_sel_o  != mr_data_in_prev_sel[i]  ||
           state_in_sel_o      != mr_state_in_sel[i]      ||
           add_state_in_sel_o  != mr_add_state_in_sel[i]  ||
diff --git a/hw/ip/aes/rtl/aes_ctr.sv b/hw/ip/aes/rtl/aes_ctr.sv
index bfcc78549ca73..b350adc987487 100644
--- a/hw/ip/aes/rtl/aes_ctr.sv
+++ b/hw/ip/aes/rtl/aes_ctr.sv
@@ -159,7 +159,9 @@ module aes_ctr import aes_pkg::*;
     for (int i = 0; i < Sp2VWidth; i++) begin
       ctr_slice_idx |= mr_ctr_slice_idx[i];
       ctr_o_slice   |= mr_ctr_o_slice[i];
+    end
 
+    for (int i = 0; i < Sp2VWidth; i++) begin
       if (ctr_slice_idx != mr_ctr_slice_idx[i] ||
           ctr_o_slice   != mr_ctr_o_slice[i]) begin
         mr_err = 1'b1;

PATCH_EOF
