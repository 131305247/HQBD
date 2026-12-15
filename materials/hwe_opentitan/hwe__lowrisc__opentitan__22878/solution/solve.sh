#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/keymgr/dv/env/keymgr_scoreboard.sv b/hw/ip/keymgr/dv/env/keymgr_scoreboard.sv
index eab1d3cc2c411..03b0ff95b2e41 100644
--- a/hw/ip/keymgr/dv/env/keymgr_scoreboard.sv
+++ b/hw/ip/keymgr/dv/env/keymgr_scoreboard.sv
@@ -13,24 +13,24 @@ class keymgr_scoreboard extends cip_base_scoreboard #(
 
   typedef struct packed {
     bit [keymgr_reg_pkg::NumSwBindingReg-1:0][TL_DW-1:0] SoftwareBinding;
-    bit [keymgr_pkg::KeyWidth-1:0]         HardwareRevisionSecret;
     bit [keymgr_pkg::DevIdWidth-1:0]       DeviceIdentifier;
     bit [keymgr_pkg::HealthStateWidth-1:0] HealthMeasurement;
     bit [keymgr_pkg::KeyWidth-1:0]         RomDigest;
-    bit [keymgr_pkg::KeyWidth-1:0]         DiversificationKey;
+    bit [keymgr_pkg::KeyWidth-1:0]         HardwareRevisionSecret;
   } adv_creator_data_t;
 
   typedef struct packed {
     // some portions are unused, which are 0s
     bit [keymgr_pkg::AdvDataWidth-keymgr_pkg::KeyWidth-keymgr_pkg::SwBindingWidth-1:0] unused;
     bit [keymgr_reg_pkg::NumSwBindingReg-1:0][TL_DW-1:0] SoftwareBinding;
-    bit [keymgr_pkg::KeyWidth-1:0] OwnerRootSecret;
+    bit [keymgr_pkg::KeyWidth-1:0]                       CreatorSeed;
   } adv_owner_int_data_t;
 
   typedef struct packed {
     // some portions are unused, which are 0s
-    bit [keymgr_pkg::AdvDataWidth-keymgr_pkg::SwBindingWidth-1:0]  unused;
+    bit [keymgr_pkg::AdvDataWidth-keymgr_pkg::KeyWidth-keymgr_pkg::SwBindingWidth-1:0]  unused;
     bit [keymgr_reg_pkg::NumSwBindingReg-1:0][TL_DW-1:0] SoftwareBinding;
+    bit [keymgr_pkg::KeyWidth-1:0]                       OwnerSeed;
   } adv_owner_data_t;
 
   typedef struct packed {
@@ -819,7 +819,7 @@ class keymgr_scoreboard extends cip_base_scoreboard #(
       if (cfg.en_cov) cov.invalid_hw_input_cg.sample(OtpRootKeyValidLow);
       `uvm_info(`gfn, "otp_key valid is low", UVM_LOW)
     end
-    // for advance to OwnerRootSecret, both KDF use same otp_key
+    // The first advance calls use the same otp_key
     current_internal_key[Sealing] = otp_key;
     current_internal_key[Attestation] = otp_key;
     cfg.keymgr_vif.store_internal_key(current_internal_key[Sealing], current_state,
@@ -1046,20 +1046,18 @@ class keymgr_scoreboard extends cip_base_scoreboard #(
     if (exp_match) `DV_CHECK_EQ(byte_data_q.size, keymgr_pkg::AdvDataWidth / 8)
     act = {<<8{byte_data_q}};
 
-    exp.DiversificationKey = cfg.keymgr_vif.flash.seeds[flash_ctrl_pkg::CreatorSeedIdx];
-    exp.RomDigest          = cfg.keymgr_vif.rom_digest.data;
-    exp.HealthMeasurement  = cfg.keymgr_vif.keymgr_div;
-    exp.DeviceIdentifier   = cfg.keymgr_vif.otp_device_id;
     exp.HardwareRevisionSecret = keymgr_pkg::RndCnstRevisionSeedDefault;
+    exp.RomDigest              = cfg.keymgr_vif.rom_digest.data;
+    exp.HealthMeasurement      = cfg.keymgr_vif.keymgr_div;
+    exp.DeviceIdentifier       = cfg.keymgr_vif.otp_device_id;
 
     get_sw_binding_mirrored_value(cdi_type, exp.SoftwareBinding);
 
     // The order of the string creation must match the design
-    `CREATE_CMP_STR(DiversificationKey)
+    `CREATE_CMP_STR(HardwareRevisionSecret)
     `CREATE_CMP_STR(RomDigest)
     `CREATE_CMP_STR(HealthMeasurement)
     `CREATE_CMP_STR(DeviceIdentifier)
-    `CREATE_CMP_STR(HardwareRevisionSecret)
     `CREATE_CMP_STR(SoftwareBinding)
 
     if (exp_match) begin
@@ -1079,11 +1077,12 @@ class keymgr_scoreboard extends cip_base_scoreboard #(
 
     act = {<<8{byte_data_q}};
 
-    exp.OwnerRootSecret = cfg.keymgr_vif.flash.seeds[flash_ctrl_pkg::OwnerSeedIdx];
+    exp.CreatorSeed = cfg.keymgr_vif.flash.seeds[flash_ctrl_pkg::CreatorSeedIdx];
     get_sw_binding_mirrored_value(cdi_type, exp.SoftwareBinding);
+    exp.unused = '0;
 
+    `CREATE_CMP_STR(CreatorSeed)
     `CREATE_CMP_STR(unused)
-    `CREATE_CMP_STR(OwnerRootSecret)
     for (int i = 0; i < keymgr_reg_pkg::NumSwBindingReg; i++) begin
       `CREATE_CMP_STR(SoftwareBinding[i])
     end
@@ -1105,8 +1104,11 @@ class keymgr_scoreboard extends cip_base_scoreboard #(
 
     act = {<<8{byte_data_q}};
 
+    exp.OwnerSeed = cfg.keymgr_vif.flash.seeds[flash_ctrl_pkg::OwnerSeedIdx];
     get_sw_binding_mirrored_value(cdi_type, exp.SoftwareBinding);
+    exp.unused    = '0;
 
+    `CREATE_CMP_STR(OwnerSeed)
     `CREATE_CMP_STR(unused)
     for (int i=0; i < keymgr_reg_pkg::NumSwBindingReg; i++) begin
       `CREATE_CMP_STR(SoftwareBinding[i])
diff --git a/hw/ip/keymgr/rtl/keymgr.sv b/hw/ip/keymgr/rtl/keymgr.sv
index 3478e1e9477dd..5528c2b33acb4 100644
--- a/hw/ip/keymgr/rtl/keymgr.sv
+++ b/hw/ip/keymgr/rtl/keymgr.sv
@@ -429,17 +429,15 @@ module keymgr
   //   end
   // end
   // assign adv_matrix[Creator] = AdvDataWidth'({sw_binding,
-  //                                             revision_seed,
   //                                             otp_device_id_i,
   //                                             lc_keymgr_div_i,
   //                                             rom_digests,
-  //                                             creator_seed});
+  //                                             revision_seed});
   assign adv_matrix[Creator] = AdvDataWidth'({sw_binding,
-                                              revision_seed,
                                               otp_device_id_i,
                                               lc_keymgr_div_i,
                                               rom_digest_i.data,
-                                              creator_seed});
+                                              revision_seed});
 
   assign adv_dvalid[Creator] = creator_seed_vld &
                                devid_vld &
@@ -458,11 +456,11 @@ module keymgr
                                  otp_key_i.owner_seed_valid};
     assign owner_seed = flash_i.seeds[flash_ctrl_pkg::OwnerSeedIdx];
   end
-  assign adv_matrix[OwnerInt] = AdvDataWidth'({sw_binding,owner_seed});
+  assign adv_matrix[OwnerInt] = AdvDataWidth'({sw_binding, creator_seed});
   assign adv_dvalid[OwnerInt] = owner_seed_vld;
 
   // Advance to owner_key
-  assign adv_matrix[Owner] = AdvDataWidth'(sw_binding);
+  assign adv_matrix[Owner] = AdvDataWidth'({sw_binding, owner_seed});
   assign adv_dvalid[Owner] = 1'b1;
 
   // Generate Identity operation input construction
diff --git a/hw/ip/keymgr/rtl/keymgr_pkg.sv b/hw/ip/keymgr/rtl/keymgr_pkg.sv
index dbc00cd58bb36..8b49534ee85ea 100644
--- a/hw/ip/keymgr/rtl/keymgr_pkg.sv
+++ b/hw/ip/keymgr/rtl/keymgr_pkg.sv
@@ -74,7 +74,7 @@ package keymgr_pkg;
 
   // Width calculations
   // These are the largest calculations in use across all stages
-  parameter int AdvDataWidth = SwBindingWidth + 3*KeyWidth + DevIdWidth + HealthStateWidth;
+  parameter int AdvDataWidth = SwBindingWidth + 2*KeyWidth + DevIdWidth + HealthStateWidth;
   parameter int IdDataWidth = KeyWidth;
   // key version + salt + key ID + constant
   parameter int GenDataWidth = 32 + SaltWidth + KeyWidth*2;
diff --git a/hw/top_earlgrey/dv/env/seq_lib/chip_sw_keymgr_key_derivation_vseq.sv b/hw/top_earlgrey/dv/env/seq_lib/chip_sw_keymgr_key_derivation_vseq.sv
index f35faa9ee8b75..f9b76af5e0a10 100644
--- a/hw/top_earlgrey/dv/env/seq_lib/chip_sw_keymgr_key_derivation_vseq.sv
+++ b/hw/top_earlgrey/dv/env/seq_lib/chip_sw_keymgr_key_derivation_vseq.sv
@@ -30,18 +30,17 @@ class chip_sw_keymgr_key_derivation_vseq extends chip_sw_base_vseq;
 
   typedef struct packed {
     bit [keymgr_reg_pkg::NumSwBindingReg-1:0][TL_DW-1:0] SoftwareBinding;
-    bit [keymgr_pkg::KeyWidth-1:0]         HardwareRevisionSecret;
-    bit [keymgr_pkg::DevIdWidth-1:0]       DeviceIdentifier;
-    bit [keymgr_pkg::HealthStateWidth-1:0] HealthMeasurement;
-    bit [keymgr_pkg::KeyWidth-1:0]         RomDigest;
-    bit [keymgr_pkg::KeyWidth-1:0]         DiversificationKey;
+    bit [keymgr_pkg::DevIdWidth-1:0]                     DeviceIdentifier;
+    bit [keymgr_pkg::HealthStateWidth-1:0]               HealthMeasurement;
+    bit [keymgr_pkg::KeyWidth-1:0]                       RomDigest;
+    bit [keymgr_pkg::KeyWidth-1:0]                       HardwareRevisionSecret;
   } adv_creator_data_t;
 
   typedef struct packed {
     // some portions are unused, which are 0s
     bit [keymgr_pkg::AdvDataWidth-keymgr_pkg::KeyWidth-keymgr_pkg::SwBindingWidth-1:0] unused;
     bit [keymgr_reg_pkg::NumSwBindingReg-1:0][TL_DW-1:0] SoftwareBinding;
-    bit [keymgr_pkg::KeyWidth-1:0] OwnerRootSecret;
+    bit [keymgr_pkg::KeyWidth-1:0]                       CreatorSeed;
   } adv_owner_int_data_t;
 
   typedef struct packed {
@@ -217,11 +216,9 @@ class chip_sw_keymgr_key_derivation_vseq extends chip_sw_base_vseq;
   // HardwareRevisionSecret: backdoor read CSRs at ral.lc_ctrl.device_id
   // HealthMeasurement: HW random constant - RndCnstLcCtrlLcKeymgrDivTestDevRma
   // RomDigest:  backdoor read CSRs at ral.rom_ctrl_regs.digest
-  // DiversificationKey: program fixed value to flash in the C test
   virtual task get_creator_data(output bit [keymgr_pkg::AdvDataWidth-1:0] creator_data_out);
     adv_creator_data_t creator_data;
     creator_data.SoftwareBinding = CreatorSwBinding;
-    creator_data.HardwareRevisionSecret = top_earlgrey_rnd_cnst_pkg::RndCnstKeymgrRevisionSeed;
 
     for (int i = 0; i < keymgr_pkg::DevIdWidth / TL_DW; i++) begin
       bit [TL_DW-1:0] rdata = csr_peek(ral.lc_ctrl.device_id[i]);
@@ -246,14 +243,16 @@ class chip_sw_keymgr_key_derivation_vseq extends chip_sw_base_vseq;
     `uvm_info(`gfn, $sformatf("RomDigest 0x%0h", creator_data.RomDigest),
               UVM_LOW)
 
-    creator_data.DiversificationKey = CreatorFlashSeeds;
+    creator_data.HardwareRevisionSecret = top_earlgrey_rnd_cnst_pkg::RndCnstKeymgrRevisionSeed;
     creator_data_out = keymgr_pkg::AdvDataWidth'(creator_data);
   endtask
 
+  // Here is how the OwnerIntermediateKey data are found
+  // CreatorSeed: program fixed value to flash in the C test
   virtual function bit [keymgr_pkg::AdvDataWidth-1:0] get_owner_int_data();
     adv_owner_int_data_t owner_int_data;
     owner_int_data.SoftwareBinding = OwnerIntSwBinding;
-    owner_int_data.OwnerRootSecret = OwnerFlashSeeds;
+    owner_int_data.CreatorSeed     = CreatorFlashSeeds;
 
     return keymgr_pkg::AdvDataWidth'(owner_int_data);
   endfunction

PATCH_EOF
