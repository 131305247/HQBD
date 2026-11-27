#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index 9b0130e87..e63eac936 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-6e6558d646b5dc24fb796e483c332a606897007d7b9811ce6c6c22e4aae0ff960da63fb30ac96254380f4ee446929680
\ No newline at end of file
+d8c0b374c715cee1fb1e5c1b183ae32e6c258908bcc18ed4269fd09a6a4229a5ca32b9be75c50695ca2ea5e11feebfd5
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 18cb7a961..fee4f94fd 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1738876577
\ No newline at end of file
+1738973094
\ No newline at end of file
diff --git a/src/aes/rtl/aes_control_fsm.sv b/src/aes/rtl/aes_control_fsm.sv
index 4b9ad8df0..b3a8247a1 100644
--- a/src/aes/rtl/aes_control_fsm.sv
+++ b/src/aes/rtl/aes_control_fsm.sv
@@ -186,8 +186,8 @@ module aes_control_fsm
   logic                     input_ready_we;
 
   logic                     gcm_init, gcm_restore, gcm_aad, gcm_txt, gcm_save, gcm_tag;
-  logic                     start_common_gcm, start_gcm;
-  logic                     start_gcm_init, start_gcm_hash_subkey, start_gcm_s;
+  logic                     start_common_gcm, start_ghash;
+  logic                     start_gcm_init, start_gcm_hsk, start_gcm_s;
   logic                     start_gcm_restore, start_gcm_aad, start_gcm_txt, start_gcm_save;
   logic                     start_gcm_tag;
   logic                     doing_gcm_hsk, doing_gcm_s, doing_gcm_txt;
@@ -230,41 +230,6 @@ module aes_control_fsm
   assign start_ofb = (mode_i == AES_OFB) & iv_ready;
   assign start_ctr = (mode_i == AES_CTR) & iv_ready & ctr_ready_i;
 
-  // For the initial GCM phase, we need key and IV but then encrypt two blocks. The input data
-  // is not required.
-  assign gcm_init = (mode_i == AES_GCM) & (gcm_phase_i == GCM_INIT);
-  assign start_common_gcm      = key_init_ready & (sideload_i ? key_sideload_valid_i : 1'b1);
-  assign start_gcm_hash_subkey = gcm_init & ~hash_subkey_ready_q & iv_ready & ctr_ready_i;
-  assign start_gcm_s           = gcm_init & ~s_ready_q           & iv_ready & ctr_ready_i;
-  assign start_gcm_init        = (start_gcm_hash_subkey | start_gcm_s) & start_common_gcm;
-
-  // For the restore phase of GCM, we need key, IV and input data.
-  assign gcm_restore = (mode_i == AES_GCM) & (gcm_phase_i == GCM_RESTORE);
-  assign start_gcm_restore = gcm_restore & iv_ready & ctr_ready_i & data_in_new & start_common_gcm;
-
-  // For the AAD and ciphertext/plaintext phases of GCM, we need key, IV and input data. But for
-  // the AAD phase, only the input data is really used and marked as used.
-  assign gcm_aad = (mode_i == AES_GCM) & (gcm_phase_i == GCM_AAD);
-  assign gcm_txt = (mode_i == AES_GCM) & (gcm_phase_i == GCM_TEXT);
-  assign start_gcm_aad = gcm_aad & iv_ready & ctr_ready_i & data_in_new;
-  assign start_gcm_txt = gcm_txt & iv_ready & ctr_ready_i & data_in_new;
-  assign start_gcm     = start_gcm_aad | start_gcm_txt;
-
-  // For the save phase of GCM, we need no inputs.
-  assign gcm_save = (mode_i == AES_GCM) & (gcm_phase_i == GCM_SAVE);
-  assign start_gcm_save = gcm_save & hash_subkey_ready_q & s_ready_q;
-
-  // For the tag phase of GCM, we just need the input data.
-  assign gcm_tag = (mode_i == AES_GCM) & (gcm_phase_i == GCM_TAG);
-  assign start_gcm_tag = gcm_tag & data_in_new;
-
-  // The GHASH block is idle whenever it's ready to receive inputs and where not about to start
-  // a GCM related operation.
-  assign ghash_idle = ghash_in_ready_i & ~(start_gcm_init | start_gcm | start_gcm_tag);
-
-  // In GCM, the counter performs inc32() instead of inc128(), i.e., the counter wraps at 32 bits.
-  assign ctr_inc32_o = (mode_i == AES_GCM);
-
   // If set to start manually, we just wait for the trigger. Otherwise, check common as well as
   // mode-specific start conditions.
   assign start = cfg_valid & no_alert &
@@ -275,12 +240,11 @@ module aes_control_fsm
             start_cbc |
             start_cfb |
             start_ofb |
-            start_ctr |
-            start_gcm) & start_common) |
-            start_gcm_init    |
-            start_gcm_restore |
-            start_gcm_save    |
-            start_gcm_tag);
+            start_ctr) & start_common) |
+          // Only the initial as well as the ciphertext/plaintext phases of GCM require operating
+          // the AES cipher core. Common start conditions are already factored into these signals.
+           (start_gcm_init |
+            start_gcm_txt));
 
   // If not set to overwrite data, we wait for any previous output data to be read. data_out_read
   // synchronously clears output_valid_q, unless new output data is written in the exact same
@@ -291,6 +255,72 @@ module aes_control_fsm
           // Make sure previous output data has been read.
           (~output_valid_q | data_out_read));
 
+  //////////////////////////
+  // GCM Start Conditions //
+  //////////////////////////
+  // Note that only the initial as well as the ciphertext/plaintext phases of GCM require operating
+  // the AES cipher core. The start conditions for these phases are factored into the regular start
+  // signal above. In contrast, the restore, AAD, save and tag phases use the GHASH block only. The
+  // corresponding start conditions are handled separately by the FSM and we need to explicilty
+  // factor in manual operation below.
+
+  assign gcm_init    = (mode_i == AES_GCM) & (gcm_phase_i == GCM_INIT);
+  assign gcm_restore = (mode_i == AES_GCM) & (gcm_phase_i == GCM_RESTORE);
+  assign gcm_aad     = (mode_i == AES_GCM) & (gcm_phase_i == GCM_AAD);
+  assign gcm_txt     = (mode_i == AES_GCM) & (gcm_phase_i == GCM_TEXT);
+  assign gcm_save    = (mode_i == AES_GCM) & (gcm_phase_i == GCM_SAVE);
+  assign gcm_tag     = (mode_i == AES_GCM) & (gcm_phase_i == GCM_TAG);
+
+  // The common start conditions for GCM don't include the input data.
+  assign start_common_gcm = key_init_ready &
+      // If key sideload is enabled, we only start if the key is valid.
+      (sideload_i ? key_sideload_valid_i : 1'b1);
+
+  // For the initial GCM phase, we need key and IV but then encrypt two blocks. The input data
+  // is not required. Requires operating the AES cipher core and thus factors into the regular
+  // start signal.
+  assign start_gcm_hsk  = gcm_init & ~hash_subkey_ready_q & iv_ready & ctr_ready_i;
+  assign start_gcm_s    = gcm_init & ~s_ready_q           & iv_ready & ctr_ready_i;
+  assign start_gcm_init = (start_gcm_hsk | start_gcm_s) & start_common_gcm;
+
+  // For the restore phase of GCM, we need key, IV and input data. If set to start manually, we
+  // just wait for the trigger.
+  assign start_gcm_restore = gcm_restore & cfg_valid & no_alert &
+      // Manual operation has priority.
+      (manual_operation_i ? start_i : iv_ready & ctr_ready_i & data_in_new & start_common_gcm);
+
+  // For the AAD and ciphertext/plaintext phases of GCM, we need key, IV and input data. But for
+  // the AAD phase, only the input data is really used and marked as used. The start condition for
+  // the AAD phase is handled separately by the FSM and we need to factor in the manual operation
+  // mode here.
+  assign start_gcm_aad = gcm_aad & cfg_valid & no_alert &
+      // Manual operation has priority.
+      (manual_operation_i ? start_i : iv_ready & ctr_ready_i & start_common);
+  // The ciphertext/plaintext phase requires operating AES cipher core and thus factors into the
+  // regular start signal.
+  assign start_gcm_txt = gcm_txt & iv_ready & ctr_ready_i & start_common;
+
+  // For the save phase of GCM, we need no inputs. But the hash subkey and S must not yet have been
+  // cleared (happens upon saving the GHASH state).
+  assign start_gcm_save = gcm_save & cfg_valid & no_alert &
+      // Manual operation has priority.
+      (manual_operation_i ? start_i : hash_subkey_ready_q & s_ready_q);
+
+  // For the tag phase of GCM, we also need the input data.
+  assign start_gcm_tag = gcm_tag & cfg_valid & no_alert &
+      // Manual operation has priority.
+      (manual_operation_i ? start_i : hash_subkey_ready_q & s_ready_q & data_in_new);
+
+  // The restore, AAD, save and tag phases use the GHASH block only.
+  assign start_ghash = start_gcm_restore | start_gcm_aad | start_gcm_save | start_gcm_tag;
+
+  // The GHASH block is idle whenever it's ready to receive inputs and we're not about to start
+  // a GCM related operation.
+  assign ghash_idle = ghash_in_ready_i & ~start_ghash;
+
+  // In GCM, the counter performs inc32() instead of inc128(), i.e., the counter wraps at 32 bits.
+  assign ctr_inc32_o = (mode_i == AES_GCM);
+
   // Helper signals for FSM
   assign crypt = cipher_crypt_o | cipher_crypt_i;
 
@@ -417,10 +447,12 @@ module aes_control_fsm
           // is enabled, software writes to the initial key registers are ignored.
           key_init_we_o = sideload_i ? {NumSharesKey * NumRegsKey{key_sideload}} : key_init_qe_i;
           iv_we_o       = iv_qe;
+        end
 
-          // Updates to the main and GCM control registers are only allowed if the core is not
-          // about to start and there isn't a storage error. A storage error is unrecoverable and
-          // requires a reset.
+        if (!start_core && !start_ghash) begin
+          // Updates to the main and GCM control registers are only allowed if the cipher core and
+          // the GHASH block are not about to start and there isn't a storage error. A storage
+          // error is unrecoverable and requires a reset.
           ctrl_we_o      = !ctrl_err_storage_i ? ctrl_qe_i     : 1'b0;
           ctrl_gcm_we_o  = !ctrl_err_storage_i ? ctrl_gcm_qe_i : 1'b0;
 
diff --git a/src/aes/rtl/aes_rev_info b/src/aes/rtl/aes_rev_info
index 6c07c38b2..7d0f1e2cd 100644
--- a/src/aes/rtl/aes_rev_info
+++ b/src/aes/rtl/aes_rev_info
@@ -1,12 +1,13 @@
-commit e9437d6dc68b9884e2a76571d70edf17ba8ed72d
-Author: Andrea Caforio <andrea.caforio@lowrisc.org>
-Date:   Fri Dec 13 13:39:43 2024 +0100
+commit 2721e79285b143ba2f8b91e913c44d9b42779448
+Author: Pirmin Vogel <vogelpi@lowrisc.org>
+Date:   Thu Jan 9 17:26:40 2025 +0100
 
-    [aes, pre-dv] Remove test vector redundancies
+    [aes/rtl] Correct manual operation mode for GCM
     
-    Firstly, this commit removes some redundant instructions in the test
-    vector sequences, e.g., unnecessary writes to the `CTRL_GCM` register.
-    Secondly, some redundant polls for the `IDLE` bit in the `STATUS`
-    register are replaced with polls for the `INPUT_READY` bit.
+    This commit cleans up the generation of GCM specific start signals
+    and properly handles manual operation mode for GCM. Previously, some
+    GCM phases (especially the ones not using the AES cipher core) would
+    start automatically despite the module being configured in manual
+    operation mode.
     
-    Signed-off-by: Andrea Caforio <andrea.caforio@lowrisc.org>
+    Signed-off-by: Pirmin Vogel <vogelpi@lowrisc.org>
diff --git a/src/soc_ifc/rtl/soc_ifc_arb.sv b/src/soc_ifc/rtl/soc_ifc_arb.sv
index f6971810d..ba29410b4 100644
--- a/src/soc_ifc/rtl/soc_ifc_arb.sv
+++ b/src/soc_ifc/rtl/soc_ifc_arb.sv
@@ -22,6 +22,7 @@ module soc_ifc_arb
 
     input logic [4:0][AXI_USER_WIDTH-1:0] valid_mbox_users,
     input logic valid_fuse_user,
+    input logic valid_sha_user,
     //UC inf
     input  logic uc_req_dv,
     output logic uc_req_hold,
@@ -148,7 +149,7 @@ always_comb soc_reg_req = (soc_req_dv & (soc_req_data.addr inside {[SOC_IFC_REG_
 
 //Requests to SHA
 always_comb uc_sha_req = (uc_req_dv & (uc_req_data.addr inside {[SHA_REG_START_ADDR:SHA_REG_END_ADDR]}));
-always_comb soc_sha_req = (soc_req_dv & (soc_req_data.addr inside {[SHA_REG_START_ADDR:SHA_REG_END_ADDR]}));
+always_comb soc_sha_req = (soc_req_dv & (soc_req_data.addr inside {[SHA_REG_START_ADDR:SHA_REG_END_ADDR]})) & valid_sha_user;
 
 // Requests to DMA
 always_comb uc_dma_req = (uc_req_dv & (uc_req_data.addr inside {[DMA_REG_START_ADDR:DMA_REG_END_ADDR]}));
diff --git a/src/soc_ifc/rtl/soc_ifc_top.sv b/src/soc_ifc/rtl/soc_ifc_top.sv
index 1154d8e76..ad508634a 100644
--- a/src/soc_ifc/rtl/soc_ifc_top.sv
+++ b/src/soc_ifc/rtl/soc_ifc_top.sv
@@ -286,6 +286,7 @@ logic wdt_error_t2_intr_serviced;
 
 logic valid_trng_user;
 logic valid_fuse_user;
+logic valid_sha_user;
 
 boot_fsm_state_e boot_fsm_ps;
 
@@ -413,6 +414,7 @@ soc_ifc_arb #(
     .rst_b(cptra_noncore_rst_b),
     .valid_mbox_users(valid_mbox_users),
     .valid_fuse_user(valid_fuse_user),
+    .valid_sha_user(valid_sha_user),
     //UC inf
     .uc_req_dv(uc_req_dv), 
     .uc_req_hold(uc_req_hold), 
@@ -923,6 +925,9 @@ generate
                                      (soc_req.user == soc_ifc_reg_hwif_out.CPTRA_FUSE_VALID_AXI_USER.AXI_USER.value[AXI_USER_WIDTH-1:0]));
     end
 endgenerate
+
+always_comb valid_sha_user = soc_req_dv & (soc_req.user == soc_ifc_reg_hwif_out.SS_CALIPTRA_DMA_AXI_USER.user.value);
+
 // Generate a pulse to set the interrupt bit
 always_ff @(posedge soc_ifc_clk_cg or negedge cptra_noncore_rst_b) begin
     if (~cptra_noncore_rst_b) begin

PATCH_EOF
