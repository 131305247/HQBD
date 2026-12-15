#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/dv/sv/mem_bkdr_util/mem_bkdr_util__rom.sv b/hw/dv/sv/mem_bkdr_util/mem_bkdr_util__rom.sv
index 3f1f3d91c8e5c..541bdd20cb1cd 100644
--- a/hw/dv/sv/mem_bkdr_util/mem_bkdr_util__rom.sv
+++ b/hw/dv/sv/mem_bkdr_util/mem_bkdr_util__rom.sv
@@ -100,7 +100,7 @@ virtual function void rom_encrypt_write32_integ(logic [bus_params_pkg::BUS_AW-1:
     // Calculate the scrambled data
     wdata_arr = {<<{integ_data}};
     wdata_arr = sram_scrambler_pkg::encrypt_sram_data(
-        wdata_arr, 39, 0, rom_addr, addr_width, key_arr, nonce_arr
+        wdata_arr, 39, 39, rom_addr, addr_width, key_arr, nonce_arr
     );
     scrambled_data = {<<{wdata_arr}};
   end
diff --git a/hw/ip/rom_ctrl/data/rom_ctrl.hjson b/hw/ip/rom_ctrl/data/rom_ctrl.hjson
index 63105738c644b..32ea51e0e1b13 100644
--- a/hw/ip/rom_ctrl/data/rom_ctrl.hjson
+++ b/hw/ip/rom_ctrl/data/rom_ctrl.hjson
@@ -161,6 +161,7 @@
           name: "ROM"
           items: "8192" // 32 KiB
           swaccess: "ro",
+          data-intg-passthru: "true",
           desc: '''ROM data'''
         }
       }
diff --git a/hw/ip/rom_ctrl/dv/env/seq_lib/rom_ctrl_base_vseq.sv b/hw/ip/rom_ctrl/dv/env/seq_lib/rom_ctrl_base_vseq.sv
index b1c2cd71907eb..54064df44b594 100644
--- a/hw/ip/rom_ctrl/dv/env/seq_lib/rom_ctrl_base_vseq.sv
+++ b/hw/ip/rom_ctrl/dv/env/seq_lib/rom_ctrl_base_vseq.sv
@@ -35,8 +35,21 @@ class rom_ctrl_base_vseq extends cip_base_vseq #(
 
   // Task to build a random rom in memory
   virtual task rom_ctrl_mem_init();
-    // randomize the memory contents
-    cfg.mem_bkdr_util_h.randomize_mem();
+    bit [31:0] rnd_data;
+
+    // Randomize the memory contents.
+    //
+    // We can't just use the mem_bkdr_util randomize_mem function because that doesn't obey the
+    // scrambling key. This wouldn't be a problem (the memory is supposed to be random!), except
+    // that we also need to pick ECC values that match.
+    for (int i = 0; i < rom_ctrl_reg_pkg::ROM_CTRL_ROM_SIZE / 4; i++) begin
+      `DV_CHECK_STD_RANDOMIZE_FATAL(rnd_data)
+      cfg.mem_bkdr_util_h.rom_encrypt_write32_integ(i * 4,
+                                                    rnd_data,
+                                                    RND_CNST_SCR_KEY,
+                                                    RND_CNST_SCR_NONCE,
+                                                    1'b1);
+    end
   endtask
 
   // Task to perform `num_ops` fully randomized memory transactions.
diff --git a/hw/ip/rom_ctrl/rtl/rom_ctrl_rom_reg_top.sv b/hw/ip/rom_ctrl/rtl/rom_ctrl_rom_reg_top.sv
index 3f72a85ea762f..f51da23548a46 100644
--- a/hw/ip/rom_ctrl/rtl/rom_ctrl_rom_reg_top.sv
+++ b/hw/ip/rom_ctrl/rtl/rom_ctrl_rom_reg_top.sv
@@ -37,7 +37,7 @@ module rom_ctrl_rom_reg_top (
   tlul_pkg::tl_d2h_t tl_o_pre;
   tlul_rsp_intg_gen #(
     .EnableRspIntgGen(1),
-    .EnableDataIntgGen(1)
+    .EnableDataIntgGen(0)
   ) u_rsp_intg_gen (
     .tl_i(tl_o_pre),
     .tl_o(tl_o)
diff --git a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
index c2ee9359ee0c1..d32f93557a11e 100644
--- a/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
+++ b/hw/top_earlgrey/data/autogen/top_earlgrey.gen.hjson
@@ -6354,6 +6354,7 @@
           exec: True
           byte_write: False
           size: 0x8000
+          data_intg_passthru: True
         }
       }
       param_decl:
diff --git a/hw/top_earlgrey/data/top_earlgrey.hjson b/hw/top_earlgrey/data/top_earlgrey.hjson
index 656b4f4c0998d..4556dbab18ee6 100644
--- a/hw/top_earlgrey/data/top_earlgrey.hjson
+++ b/hw/top_earlgrey/data/top_earlgrey.hjson
@@ -657,11 +657,12 @@
       base_addrs: {rom: "0x00008000", regs: "0x411e0000"}
       memory: {
         rom: {
-          label:      "rom",
-          swaccess:   "ro",
-          exec:       "True",
-          byte_write: "False",
-          size:       "0x8000"
+          label:              "rom",
+          swaccess:           "ro",
+          exec:               "True",
+          byte_write:         "False",
+          size:               "0x8000"
+          data_intg_passthru: "True"
         }
       },
       param_decl: {
diff --git a/util/topgen/validate.py b/util/topgen/validate.py
index 9702a5e22a9ff..9bc7607af3510 100644
--- a/util/topgen/validate.py
+++ b/util/topgen/validate.py
@@ -216,6 +216,10 @@
     'size': ['d', 'memory region size in bytes for the linker script, '
                   'xbar and RTL parameterisations'],
     'config': ['d', 'Extra configuration for a particular memory'],
+    'data_intg_passthru': [
+        'pb',
+        'Integrity bits are passed through directly from the memory'
+    ]
 }
 
 memory_added = {

PATCH_EOF
