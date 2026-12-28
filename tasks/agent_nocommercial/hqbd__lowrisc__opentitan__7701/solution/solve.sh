#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/aon_timer/rtl/aon_timer.sv b/hw/ip/aon_timer/rtl/aon_timer.sv
index 38647c327c4ec..4667da5bb6dca 100644
--- a/hw/ip/aon_timer/rtl/aon_timer.sv
+++ b/hw/ip/aon_timer/rtl/aon_timer.sv
@@ -165,18 +165,12 @@ module aon_timer import aon_timer_reg_pkg::*;
   assign hw2reg.wkup_cause.de = aon_wkup_intr_set | aon_wdog_intr_set;
   assign hw2reg.wkup_cause.d  = 1'b1;
 
-  // wakeup output is flopped in case of clock domain crossing
-  always_ff @(posedge clk_aon_i or negedge rst_aon_ni) begin
-    if (!rst_aon_ni) begin
-      aon_timer_wkup_req_o <= '0;
-    end else begin
-      aon_timer_wkup_req_o <= reg2hw.wkup_cause.q & aon_sleep_mode;
-    end
-  end
+  // cause register resides in AON domain.
+  assign aon_timer_wkup_req_o = reg2hw.wkup_cause.q;
 
   // The wakeup signal is not latched in the pwrmgr so must be held until acked by software
-  `ASSERT(WkupStable_A, aon_timer_wkup_req_o && aon_sleep_mode |=>
-          aon_timer_wkup_req_o || $fell(reg2hw.wkup_cause.q), clk_aon_i, !rst_aon_ni)
+  `ASSERT(WkupStable_A, aon_timer_wkup_req_o |=> aon_timer_wkup_req_o ||
+      $fell(reg2hw.wkup_cause.q) && !aon_sleep_mode, clk_aon_i, !rst_aon_ni)
 
   ////////////////////////
   // Interrupt Handling //
diff --git a/hw/ip/pinmux/rtl/pinmux.sv b/hw/ip/pinmux/rtl/pinmux.sv
index aa228d21e8316..b2f74923eaa28 100644
--- a/hw/ip/pinmux/rtl/pinmux.sv
+++ b/hw/ip/pinmux/rtl/pinmux.sv
@@ -478,4 +478,8 @@ module pinmux
   // running on slow AON clock
   `ASSERT_KNOWN(AonWkupReqKnownO_A, aon_wkup_req_o, clk_aon_i, !rst_aon_ni)
 
+  // The wakeup signal is not latched in the pwrmgr so must be held until acked by software
+  `ASSERT(PinmuxWkupStable_A, aon_wkup_req_o |=> aon_wkup_req_o ||
+      $fell(|reg2hw.wkup_cause) && !sleep_en_i, clk_aon_i, !rst_aon_ni)
+
 endmodule : pinmux
diff --git a/hw/ip/usbdev/rtl/usbdev_aon_wake.sv b/hw/ip/usbdev/rtl/usbdev_aon_wake.sv
index d8725ca00f921..65c5fbdde1d58 100644
--- a/hw/ip/usbdev/rtl/usbdev_aon_wake.sv
+++ b/hw/ip/usbdev/rtl/usbdev_aon_wake.sv
@@ -167,4 +167,8 @@ module usbdev_aon_wake import usbdev_pkg::*;(
 
   assign state_debug_o = astate_q;
 
+  // The wakeup signal is not latched in the pwrmgr so must be held until acked by software
+  `ASSERT(UsbWkupStable_A, wake_req_alw_o |=> wake_req_alw_o ||
+      $past(wake_ack) && !low_power_alw_i, clk_aon_i, !rst_aon_ni)
+
 endmodule

PATCH_EOF
