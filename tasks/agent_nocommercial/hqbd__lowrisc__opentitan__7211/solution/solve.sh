#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/lc_ctrl/doc/_index.md b/hw/ip/lc_ctrl/doc/_index.md
index 556755edfe27d..e3b6392c28b03 100644
--- a/hw/ip/lc_ctrl/doc/_index.md
+++ b/hw/ip/lc_ctrl/doc/_index.md
@@ -252,7 +252,7 @@ This signal is dependent on the personalization state of the device and will onl
 #### ISO_PART_SW_RD_EN and ISO_PART_SW_WR_EN
 
 These signals control whether the isolated flash partition holding additional manufacturing details can be accessed.
-The isolated partition is both read and writable during the DEV / PROD / PROD_END / RMA states.
+The isolated partition is both read and writable during the PROD / PROD_END / RMA states.
 In all other states it is inaccessible, except during the TEST_UNLOCKED* states where the partition is write-only.
 This construction allows to write a value to that partitition and keep it secret before advancing into any of the production states.
 
diff --git a/hw/ip/lc_ctrl/doc/lc_ctrl_access_signals_table.md b/hw/ip/lc_ctrl/doc/lc_ctrl_access_signals_table.md
index 9fad30489dc89..3f83fbe75731b 100644
--- a/hw/ip/lc_ctrl/doc/lc_ctrl_access_signals_table.md
+++ b/hw/ip/lc_ctrl/doc/lc_ctrl_access_signals_table.md
@@ -24,7 +24,7 @@
   </tr>
   <tr>
     <td style="text-align:left">DEV</td>
-    <td>Y*</td><td>Y</td><td>Y*</td><td>Y</td><td>Y</td>
+    <td>Y*</td><td>Y</td><td>Y*</td><td colspan="1" style="background:#dadce0"></td><td>Y</td>
   </tr>
   <tr>
     <td style="text-align:left">PROD</td>
diff --git a/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv b/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
index e395041cc91aa..59ca23898f769 100644
--- a/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
+++ b/hw/ip/lc_ctrl/rtl/lc_ctrl_signal_decode.sv
@@ -127,17 +127,17 @@ module lc_ctrl_signal_decode
               if (lc_id_state_i == LcIdPersonalized) begin
                 lc_seed_hw_rd_en = On;
               end
-
             end
             ///////////////////////////////////////////////////////////////////
-            // Same functions as PROD, but with additional debug functionality.
+            // Similar functions as PROD, with the following differences:
+            // - hardware debug functionality (CPU TAP) is enabled,
+            // - access to the isolated flash partition is disabled.
             LcStDev: begin
               lc_hw_debug_en         = On;
               lc_cpu_en              = On;
               lc_keymgr_en           = On;
               lc_owner_seed_sw_rw_en = On;
               lc_iso_part_sw_wr_en   = On;
-              lc_iso_part_sw_rd_en   = On;
               lc_keymgr_div_d        = RndCnstLcKeymgrDivTestDevRma;
               // Only allow provisioning if the device has not yet been personalized.
               if (lc_id_state_i == LcIdBlank) begin

PATCH_EOF
