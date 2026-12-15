#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/rstmgr/data/rstmgr.sv.tpl b/hw/ip/rstmgr/data/rstmgr.sv.tpl
index b7f1c5434a23c..ec95a5378d428 100644
--- a/hw/ip/rstmgr/data/rstmgr.sv.tpl
+++ b/hw/ip/rstmgr/data/rstmgr.sv.tpl
@@ -370,6 +370,10 @@ module rstmgr
   logic dump_capture;
   assign dump_capture =  rst_hw_req | rst_ndm | rst_low_power;
 
+  // halt dump capture once we hit particular conditions
+  logic dump_capture_halt;
+  assign dump_capture_halt = rst_hw_req;
+
   rstmgr_crash_info #(
     .CrashDumpWidth($bits(alert_pkg::alert_crashdump_t))
   ) u_alert_info (
@@ -397,9 +401,9 @@ module rstmgr
   // once dump is captured, no more information is captured until
   // re-eanbled by software.
   assign hw2reg.alert_info_ctrl.en.d  = 1'b0;
-  assign hw2reg.alert_info_ctrl.en.de = dump_capture;
+  assign hw2reg.alert_info_ctrl.en.de = dump_capture_halt;
   assign hw2reg.cpu_info_ctrl.en.d  = 1'b0;
-  assign hw2reg.cpu_info_ctrl.en.de = dump_capture;
+  assign hw2reg.cpu_info_ctrl.en.de = dump_capture_halt;
 
   ////////////////////////////////////////////////////
   // Exported resets                                //
diff --git a/hw/ip/rstmgr/dv/env/seq_lib/rstmgr_smoke_vseq.sv b/hw/ip/rstmgr/dv/env/seq_lib/rstmgr_smoke_vseq.sv
index 4b7e2e4132e34..c7c7a1dabfbc9 100644
--- a/hw/ip/rstmgr/dv/env/seq_lib/rstmgr_smoke_vseq.sv
+++ b/hw/ip/rstmgr/dv/env/seq_lib/rstmgr_smoke_vseq.sv
@@ -36,7 +36,7 @@ class rstmgr_smoke_vseq extends rstmgr_base_vseq;
     send_reset(pwrmgr_pkg::LowPwrEntry, rstreqs);
     csr_rd_check(.ptr(ral.reset_info), .compare_value(32'h2),
                  .err_msg("Expected reset info to indicate low power"));
-    check_alert_and_cpu_info_after_reset(alert_dump, cpu_dump, 1'b0);
+    check_alert_and_cpu_info_after_reset(alert_dump, cpu_dump, 1'b1);
 
     // Clear reset_info register.
     csr_wr(.ptr(ral.reset_info), .value('1));
@@ -64,7 +64,7 @@ class rstmgr_smoke_vseq extends rstmgr_base_vseq;
     send_ndm_reset();
     csr_rd_check(.ptr(ral.reset_info), .compare_value(32'h4),
                  .err_msg("Expected reset_info to indicate ndm reset"));
-    check_alert_and_cpu_info_after_reset(alert_dump, cpu_dump, 1'b0);
+    check_alert_and_cpu_info_after_reset(alert_dump, cpu_dump, 1'b1);
 
     // Clear reset_info register.
     csr_wr(.ptr(ral.reset_info), .value('1));
diff --git a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
index bc6ae867a1721..36d39139ea5b9 100644
--- a/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
+++ b/hw/top_earlgrey/ip/rstmgr/rtl/autogen/rstmgr.sv
@@ -1004,6 +1004,10 @@ module rstmgr
   logic dump_capture;
   assign dump_capture =  rst_hw_req | rst_ndm | rst_low_power;
 
+  // halt dump capture once we hit particular conditions
+  logic dump_capture_halt;
+  assign dump_capture_halt = rst_hw_req;
+
   rstmgr_crash_info #(
     .CrashDumpWidth($bits(alert_pkg::alert_crashdump_t))
   ) u_alert_info (
@@ -1031,9 +1035,9 @@ module rstmgr
   // once dump is captured, no more information is captured until
   // re-eanbled by software.
   assign hw2reg.alert_info_ctrl.en.d  = 1'b0;
-  assign hw2reg.alert_info_ctrl.en.de = dump_capture;
+  assign hw2reg.alert_info_ctrl.en.de = dump_capture_halt;
   assign hw2reg.cpu_info_ctrl.en.d  = 1'b0;
-  assign hw2reg.cpu_info_ctrl.en.de = dump_capture;
+  assign hw2reg.cpu_info_ctrl.en.de = dump_capture_halt;
 
   ////////////////////////////////////////////////////
   // Exported resets                                //

PATCH_EOF
