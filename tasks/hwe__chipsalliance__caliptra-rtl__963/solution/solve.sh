#!/bin/bash
set -euo pipefail
cd /home/caliptra-rtl
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/.github/workflow_metadata/pr_hash b/.github/workflow_metadata/pr_hash
index c7e5f02cb..35d5b08b2 100644
--- a/.github/workflow_metadata/pr_hash
+++ b/.github/workflow_metadata/pr_hash
@@ -1,1 +1,1 @@
-c55b3e792054dbadd3e245484b9a6fc5da3558f0c79c355500a3e8af818815a4433a3bd95af0991ba3794278de32d799
\ No newline at end of file
+2686e689605904fc83b2b55dfdf7c217731fa83075e1d81018dbded3f07744fdf543201dada30a9b362814407158ba7d
\ No newline at end of file
diff --git a/.github/workflow_metadata/pr_timestamp b/.github/workflow_metadata/pr_timestamp
index 170ef25ac..23919d084 100644
--- a/.github/workflow_metadata/pr_timestamp
+++ b/.github/workflow_metadata/pr_timestamp
@@ -1,1 +1,1 @@
-1756265679
\ No newline at end of file
+1756328761
\ No newline at end of file
diff --git a/src/aes/rtl/aes_clp_wrapper.sv b/src/aes/rtl/aes_clp_wrapper.sv
index 1b52c9689..d1738841c 100644
--- a/src/aes/rtl/aes_clp_wrapper.sv
+++ b/src/aes/rtl/aes_clp_wrapper.sv
@@ -22,6 +22,9 @@
 // 
 //======================================================================
 
+`include "caliptra_reg_field_defines.svh"
+`include "kv_macros.svh"
+
 module aes_clp_wrapper
   import aes_pkg::*;
   import kv_defines_pkg::*;
@@ -143,7 +146,7 @@ keymgr_pkg::hw_key_req_t keymgr_key;
 assign error_intr = '0; // Unused
 assign notif_intr = '0;  // Unused 
 
-assign busy_o = caliptra_prim_mubi_pkg::mubi4_test_false_loose(aes_idle);
+assign busy_o = caliptra_prim_mubi_pkg::mubi4_test_false_loose(aes_idle) & ~kv_key_ready & ~kv_write_ready;
 assign status_idle_o = caliptra_prim_mubi_pkg::mubi4_test_true_loose(aes_idle);
 
 
@@ -509,13 +512,19 @@ genvar g_dword;
 genvar g_byte;
 generate
   for (g_dword = 0; g_dword < keymgr_pkg::KeyWidth/32; g_dword++) begin
+    logic [$bits(kv_key_write_offset)-1:0] local_g_dword;
+    assign local_g_dword = 3'(g_dword);
     for (g_byte = 0; g_byte < 4; g_byte++) begin
       always_ff @(posedge clk or negedge reset_n) begin
         if (~reset_n) begin
           kv_key_reg[g_dword][g_byte] <= '0;
         end else if(debugUnlock_or_scan_mode_switch) begin
           kv_key_reg[g_dword][g_byte] <= '0;
-        end else if (kv_key_write_en && (kv_key_write_offset == g_dword)) begin
+        // zeroize the buffered KeyVault value when reading in a new key
+        // On the first beat, the least-sig dword is set, all other dwords set to 0
+        end else if (kv_key_write_en && |local_g_dword && (kv_key_write_offset <  local_g_dword)) begin
+          kv_key_reg[g_dword][g_byte] <= 0;
+        end else if (kv_key_write_en && (kv_key_write_offset == local_g_dword)) begin
           kv_key_reg[g_dword][g_byte] <= kv_key_write_data[3-g_byte];
         end
       end
diff --git a/src/ecc/coverage/ecc_top_cov_if.sv b/src/ecc/coverage/ecc_top_cov_if.sv
index 6bdc592cb..78d187eef 100644
--- a/src/ecc/coverage/ecc_top_cov_if.sv
+++ b/src/ecc/coverage/ecc_top_cov_if.sv
@@ -215,16 +215,24 @@ interface ecc_top_cov_if
             bins slot_23 = {1'b1, 23};
         }
 
-        kv_write_entry_cp: coverpoint {kv_write_ctrl_reg.write_en, kv_write_metrics.kv_write_entry} 
-        iff (~ready) {
+        kv_write_entry_kg_cp: coverpoint {kv_write_ctrl_reg.write_en, kv_write_metrics.kv_write_entry} 
+        iff (keygen_process) {
+            bins fw = {1'b0, [0:$]};
+            bins lower_slots = {1'b1, [0:15]};
+            bins upper_slots = {1'b1, [16:22]};
+            bins slot_23 = {1'b1, 23};
+        }
+
+        kv_write_entry_ecdh_cp: coverpoint {kv_write_ctrl_reg.write_en, kv_write_metrics.kv_write_entry} 
+        iff (sharedkey_process) {
             bins fw = {1'b0, [0:$]};
             bins lower_slots = {1'b1, [0:15]};
             bins upper_slots = {1'b1, [16:22]};
             bins slot_23 = {1'b1, 23};
         }
 
-        ocp_lock_X_kv_read_entry0: cross ocp_lock_in_progress_cp, kv_write_entry_cp, kv_read_entry_0_cp;
-        ocp_lock_X_kv_read_entry1: cross ocp_lock_in_progress_cp, kv_write_entry_cp, kv_read_entry_1_cp;
+        ocp_lock_X_kv_read_entry0: cross ocp_lock_in_progress_cp, kv_write_entry_kg_cp, kv_read_entry_0_cp;
+        ocp_lock_X_kv_read_entry1: cross ocp_lock_in_progress_cp, kv_write_entry_ecdh_cp, kv_read_entry_1_cp;
     endgroup  
 
     ecc_top_cov_grp ecc_top_cov_grp1 = new();
diff --git a/src/hmac/coverage/hmac_ctrl_cov_if.sv b/src/hmac/coverage/hmac_ctrl_cov_if.sv
index 2be2d62f2..1c7fa4360 100644
--- a/src/hmac/coverage/hmac_ctrl_cov_if.sv
+++ b/src/hmac/coverage/hmac_ctrl_cov_if.sv
@@ -100,7 +100,7 @@ interface hmac_ctrl_cov_if
         }
 
         kv_write_entry_cp: coverpoint {kv_write_ctrl_reg.write_en, kv_write_metrics.kv_write_entry}
-        iff (~ready) {
+        iff (init | next) {
             bins fw = {1'b0, [0:$]};
             bins lower_slots = {1'b1, [0:15]};
             bins upper_slots = {1'b1, [16:22]};
diff --git a/src/integration/asserts/caliptra_top_sva.sv b/src/integration/asserts/caliptra_top_sva.sv
index fbff128f2..b4d5cc279 100644
--- a/src/integration/asserts/caliptra_top_sva.sv
+++ b/src/integration/asserts/caliptra_top_sva.sv
@@ -54,6 +54,9 @@
 `define WDT_PATH            `SOC_IFC_TOP_PATH.i_wdt
 `define ABR_RAMS_PATH       `SERVICES_PATH.abr_mem_top_inst
 `define ABR_TOP_PATH        `CPTRA_TOP_PATH.abr_inst
+// the name 'aes_inst' is used for the top 2 layers of AES core hierarchy :/
+`define AES_CLP_PATH        `CPTRA_TOP_PATH.aes_inst
+`define AES_PATH            `AES_CLP_PATH.aes_inst
 
 `define SVA_RDC_CLK `CPTRA_TOP_PATH.rdc_clk_cg
 `define CPTRA_FW_UPD_RST_WINDOW `SOC_IFC_TOP_PATH.i_soc_ifc_boot_fsm.fw_update_rst_window
@@ -72,6 +75,7 @@ module caliptra_top_sva
   import doe_defines_pkg::*;
   import kv_defines_pkg::*;
   import axi_dma_reg_pkg::*;
+  import keymgr_pkg::*;
   ();
 
   //TODO: pass these parameters from their architecture into here
@@ -267,7 +271,7 @@ module caliptra_top_sva
       //mldsa seed read
       kv_mldsa_seed_r_flow:   assert property (
                                             @(posedge `SVA_RDC_CLK)
-                                            $rose(`ABR_PATH.kv_mldsa_seed_done) && (dword < (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_CTRL[`ABR_PATH.kv_read[0].read_entry].last_dword.value + 1)) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`ABR_PATH.kv_read[0].read_entry == 23)) ? (`ABR_PATH.mldsa_seed_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ABR_PATH.kv_read[0].read_entry][dword].data.value == `ABR_PATH.mldsa_seed_reg[(MLDSA_SEED_NUM_DWORDS-1) - dword])
+                                            $rose(`ABR_PATH.kv_mldsa_seed_done) && (`ABR_PATH.kv_mldsa_seed_error == 0) && (dword < (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_CTRL[`ABR_PATH.kv_read[0].read_entry].last_dword.value + 1)) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`ABR_PATH.kv_read[0].read_entry == 23)) ? (`ABR_PATH.mldsa_seed_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ABR_PATH.kv_read[0].read_entry][dword].data.value == `ABR_PATH.mldsa_seed_reg[(MLDSA_SEED_NUM_DWORDS-1) - dword])
                                             )
                                 else $display("SVA ERROR: MLDSA seed mismatch!, 0x%04x, 0x%04x", `KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ABR_PATH.kv_read[0].read_entry][dword].data.value, `ABR_PATH.mldsa_seed_reg[(MLDSA_SEED_NUM_DWORDS-1) - dword]);
       end
@@ -277,7 +281,7 @@ module caliptra_top_sva
       //If ocp_lock_in_progress = 0, block is read from any slot
       kv_hmac_block_r_flow:     assert property (
                                             @(posedge `SVA_RDC_CLK)
-                                            $rose(`HMAC_PATH.kv_block_done) && (dword < (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_CTRL[`HMAC_PATH.kv_read[1].read_entry].last_dword.value + 1)) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`HMAC_PATH.kv_read[1].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`HMAC_PATH.block_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`HMAC_PATH.kv_read[1].read_entry][dword].data.value == `HMAC_PATH.block_reg[dword])
+                                            $rose(`HMAC_PATH.kv_block_done) && (`HMAC_PATH.kv_block_error == 0) && (dword < (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_CTRL[`HMAC_PATH.kv_read[1].read_entry].last_dword.value + 1)) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`HMAC_PATH.kv_read[1].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`HMAC_PATH.block_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`HMAC_PATH.kv_read[1].read_entry][dword].data.value == `HMAC_PATH.block_reg[dword])
                                             )
                                 else $display("SVA ERROR: HMAC384 block mismatch!, 0x%04x, 0x%04x", `KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`HMAC_PATH.kv_read[1].read_entry][dword].data.value, `HMAC_PATH.block_reg[dword]);
 
@@ -287,7 +291,7 @@ module caliptra_top_sva
       if (dword < HMAC_KEY_NUM_DWORDS) begin
         kv_hmac_key_r_flow:       assert property (
                                               @(posedge `SVA_RDC_CLK)
-                                              $fell(`HMAC_PATH.kv_key_write_en) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`HMAC_PATH.kv_read[0].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`HMAC_PATH.key_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`HMAC_PATH.kv_read[0].read_entry][dword].data.value == `HMAC_PATH.key_reg[dword])
+                                              $rose(`HMAC_PATH.kv_key_done) && (`HMAC_PATH.kv_key_error == 0) && (dword < (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_CTRL[`HMAC_PATH.kv_read[0].read_entry].last_dword.value + 1))|->  (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`HMAC_PATH.kv_read[0].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`HMAC_PATH.key_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`HMAC_PATH.kv_read[0].read_entry][dword].data.value == `HMAC_PATH.key_reg[dword])
                                               )
                                   else $display("SVA ERROR: HMAC384 key mismatch!, 0x%04x, 0x%04x", `KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`HMAC_PATH.kv_read[0].read_entry][dword].data.value, `HMAC_PATH.key_reg[dword]);
       end
@@ -357,12 +361,12 @@ module caliptra_top_sva
         //ecc privkey read
         kv_ecc_privkey_r_flow:    assert property (
                                               @(posedge `SVA_RDC_CLK)
-                                              $fell(`ECC_PATH.kv_privkey_write_en) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`ECC_PATH.kv_read[0].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`ECC_PATH.privkey_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ECC_PATH.kv_read[0].read_entry][dword].data.value == `ECC_PATH.privkey_reg[(`ECC_PATH.REG_NUM_DWORDS-1) - dword])
+                                              $fell(`ECC_PATH.kv_privkey_write_en) && (`ECC_PATH.kv_privkey_error == 0) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`ECC_PATH.kv_read[0].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`ECC_PATH.privkey_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ECC_PATH.kv_read[0].read_entry][dword].data.value == `ECC_PATH.privkey_reg[(`ECC_PATH.REG_NUM_DWORDS-1) - dword])
                                               )
                                   else $display("SVA ERROR: ECC privkey read mismatch!, 0x%04x, 0x%04x", `KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ECC_PATH.kv_read[0].read_entry][dword].data.value, `ECC_PATH.privkey_reg[(`ECC_PATH.REG_NUM_DWORDS-1) - dword]);
         kv_ecc_seed_r_flow:       assert property (
                                               @(posedge `SVA_RDC_CLK)
-                                              $fell(`ECC_PATH.kv_seed_write_en) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`ECC_PATH.kv_read[1].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`ECC_PATH.seed_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ECC_PATH.kv_read[1].read_entry][dword].data.value == `ECC_PATH.seed_reg[(`ECC_PATH.REG_NUM_DWORDS-1) - dword])
+                                              $fell(`ECC_PATH.kv_seed_write_en) && (`ECC_PATH.kv_seed_error == 0) |-> (`SOC_IFC_TOP_PATH.ss_ocp_lock_in_progress & (`ECC_PATH.kv_read[1].read_entry == OCP_LOCK_KEY_RELEASE_KV_SLOT)) ? (`ECC_PATH.seed_reg[dword] == '0) : (`KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ECC_PATH.kv_read[1].read_entry][dword].data.value == `ECC_PATH.seed_reg[(`ECC_PATH.REG_NUM_DWORDS-1) - dword])
                                               )
                                   else $display("SVA ERROR: ECC seed mismatch!, 0x%04x, 0x%04x", `KEYVAULT_PATH.kv_reg1.hwif_out.KEY_ENTRY[`ECC_PATH.kv_read[1].read_entry][dword].data.value, `ECC_PATH.seed_reg[(`ECC_PATH.REG_NUM_DWORDS-1) - dword]);
         //ecc privkey write
@@ -423,6 +427,56 @@ module caliptra_top_sva
   endgenerate
 
 
+  ////////////////////////
+  // AES 
+
+  `ifndef VERILATOR
+  // Helper function to compare new key with old key
+  function automatic logic dw_all_different_or_all_same (input logic [(keymgr_pkg::KeyWidth/32)-1:0][3:0][7:0] op0,
+                                                         input logic [(keymgr_pkg::KeyWidth/32)-1:0][3:0][7:0] op1);
+      logic same_flag = 1'b0;
+      logic diff_flag = 1'b0;
+      foreach (op0[dw])
+          if (op0[dw] == op1[dw]) begin
+              same_flag = 1'b1;
+//              $display("[%t] [%m] SAME op0[%d]=0x%x op1[%d]=0x%x", $time, dw, op0[dw], dw, op1[dw]);
+          end
+      foreach (op0[dw])
+          if (op0[dw] != op1[dw]) begin
+              diff_flag = 1'b1;
+//              $display("[%t] [%m] DIFF op0[%d]=0x%x op1[%d]=0x%x", $time, dw, op0[dw], dw, op1[dw]);
+          end
+      return same_flag ^ diff_flag;
+  endfunction
+
+  // Enforce that every time AES reads new key from KV it either matches the old key in entirety or
+  // differs from old key in entirety
+  property aes_new_key_fully_overwrites_old_key;
+      logic [(keymgr_pkg::KeyWidth/32)-1:0][3:0][7:0] keymgr_key_prev;
+      @(posedge `SVA_RDC_CLK) disable iff (~`SVA_RST)
+      ($past(`AES_CLP_PATH.keymgr_key.valid) && !`AES_CLP_PATH.keymgr_key.valid, keymgr_key_prev = $past(`AES_CLP_PATH.keymgr_key.key[0])) ##0
+      (!`AES_CLP_PATH.keymgr_key.valid)[*0:$] ##1
+      `AES_CLP_PATH.keymgr_key.valid
+      |->
+      (dw_all_different_or_all_same(keymgr_key_prev, `AES_CLP_PATH.keymgr_key.key[0]) == 1);
+  endproperty
+  AES_KV_rd_full_key: assert property (aes_new_key_fully_overwrites_old_key)
+                      else $display("SVA ERROR: AES core partially read new key into keyvault and kept partial old key!");
+
+  // AES core contains a local reg that buffers the key when reading from KeyVault.
+  // Enforce that this reg is cleared to 0 when reading in a new key.
+  AES_KV_rd_reg_clr:  assert property (
+                                      @(posedge `SVA_RDC_CLK)
+                                      (`AES_CLP_PATH.aes_key_kv_read.write_en && `AES_CLP_PATH.aes_key_kv_read.write_offset == 0)
+                                      |=>
+                                      // dword 0 is written with new value
+                                      // Check that dwords 1:MAX are cleared to 0
+                                      (~|`AES_CLP_PATH.kv_key_reg[(keymgr_pkg::KeyWidth/32)-1:1])
+                                      )
+                      else $display("SVA ERROR: AES local reg stage for KeyVault not cleared");
+  `endif
+
+
 `ifdef CALIPTRA_MODE_SUBSYSTEM
 
   // Helper function to check if any key data from KEY_ENTRY[23] exists in DMA FIFO
diff --git a/src/keyvault/rtl/kv_read_client.sv b/src/keyvault/rtl/kv_read_client.sv
index 2828a22bd..5e9f81a0f 100644
--- a/src/keyvault/rtl/kv_read_client.sv
+++ b/src/keyvault/rtl/kv_read_client.sv
@@ -110,7 +110,11 @@ always_ff @(posedge clk or negedge rst_b) begin
         error_code <= KV_SUCCESS;
     end
     else begin
-        error_code <= validated_read_en & ~read_allow ? KV_READ_FAIL :
+        // On first beat of kv read, latch any error conditions.
+        // On subsequent beats of kv read, preserve any error that was previously
+        // flagged or decode new error conditions
+        error_code <= validated_read_en && |write_offset && (error_code != KV_SUCCESS) ? error_code :
+                      validated_read_en & ~read_allow ? KV_READ_FAIL :
                       validated_read_en & kv_resp.error ? KV_READ_FAIL : 
                       validated_read_en & ~kv_resp.error ? KV_SUCCESS : error_code;
     end
diff --git a/src/keyvault/rtl/kv_write_client.sv b/src/keyvault/rtl/kv_write_client.sv
index bdcc5941a..13377c1d7 100644
--- a/src/keyvault/rtl/kv_write_client.sv
+++ b/src/keyvault/rtl/kv_write_client.sv
@@ -112,7 +112,11 @@ always_ff @(posedge clk or negedge rst_b) begin
         error_code <= KV_SUCCESS;
     end
     else begin
-        error_code <= dest_data_avail & write_ctrl_reg.write_en & !write_allow ? KV_WRITE_FAIL :
+        // On first beat of kv write, latch any error conditions.
+        // On subsequent beats of kv write, preserve any error that was previously
+        // flagged or decode new error conditions
+        error_code <= dest_write_en && |dest_write_offset && (error_code != KV_SUCCESS) ? error_code : 
+                      dest_data_avail & write_ctrl_reg.write_en & !write_allow ? KV_WRITE_FAIL :
                       dest_write_en & kv_resp.error ? KV_WRITE_FAIL : 
                       dest_write_en & ~kv_resp.error ? KV_SUCCESS : error_code;
     end
diff --git a/src/sha3/rtl/kmac_app.sv b/src/sha3/rtl/kmac_app.sv
index 144b77939..43e36711c 100644
--- a/src/sha3/rtl/kmac_app.sv
+++ b/src/sha3/rtl/kmac_app.sv
@@ -624,6 +624,11 @@ module kmac_app
       (st_d == StIdle)                                                      ? 1'b0 : // clear
       err_during_sw_q;                                                               // hold
 
+`ifdef CALIPTRA
+      // In Caliptra st_d can never leave StIdle, so this flop is stuck in reset state.
+      // Remoing it to avoid lint errors.
+  assign err_during_sw_q = '0;
+`else
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
       err_during_sw_q <= 1'b0;
@@ -631,6 +636,7 @@ module kmac_app
       err_during_sw_q <= err_during_sw_d;
     end
   end
+  `endif
 
   //////////////
   // Datapath //
diff --git a/src/soc_ifc/rtl/soc_ifc_fuse_reg.rdl b/src/soc_ifc/rtl/soc_ifc_fuse_reg.rdl
index 41e178e18..50e3dad84 100644
--- a/src/soc_ifc/rtl/soc_ifc_fuse_reg.rdl
+++ b/src/soc_ifc/rtl/soc_ifc_fuse_reg.rdl
@@ -142,7 +142,7 @@ reg {
 reg {
     name = "OCP LOCK HEK";
     desc = "Obfuscated HEK (Hard Epoch Key) seed. Tied to device ownership transfers in OCP LOCK.
-            [br]Caliptra Access: -
-            [br]SOC Access:      WL-S";
+            [br]Caliptra Access: RO
+            [br]SOC Access:      RWL-S";
     Fuse seed[32]=0;
 } fuse_hek_seed[8] @0x3C0;

PATCH_EOF
