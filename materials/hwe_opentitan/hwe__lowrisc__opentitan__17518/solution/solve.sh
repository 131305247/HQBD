#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/kmac/data/kmac.hjson b/hw/ip/kmac/data/kmac.hjson
index 89acde9f8c822..f85d54b09c054 100644
--- a/hw/ip/kmac/data/kmac.hjson
+++ b/hw/ip/kmac/data/kmac.hjson
@@ -688,6 +688,8 @@
           after it sends request to EDN module. If the timer expires, the
           entropy module moves to an error state and notifies to the system.
 
+          If there is a pending EDN request during wait timer update, then this update is delayed until the EDN request is complete.
+
           If 0, the entropy module waits the EDN response always. If EDN does
           not respond in this configuration, the software shall reset the IP.
           '''
diff --git a/hw/ip/kmac/doc/theory_of_operation.md b/hw/ip/kmac/doc/theory_of_operation.md
index 8f418334bd3d7..137acaa26b5b0 100644
--- a/hw/ip/kmac/doc/theory_of_operation.md
+++ b/hw/ip/kmac/doc/theory_of_operation.md
@@ -358,8 +358,9 @@ The request is dropped by the KMAC_APP module.
 The lower 3 bits of [`ERR_CODE`](data/kmac.hjson#err_code) contains the received command from the SW.
 #### WaitTimerExpired (0x04)
 
-The SW may set the EDN wait timer to exit from EDN request state if the response from EDN takes long.
-If the timer expires, the module cancels the transaction and report the `WaitTimerExpired` error.
+The timer values set by SW is internally used only when pending EDN request is completed.
+Therefore, dynamically changing wait timer cannot be used as a way to poke the timer out of a stalling EDN request.
+If a non-zero timer expires, the module cancels the transaction and reports the `WaitTimerExpired` error.
 
 When this error happens, the state machine in KMAC_ENTROPY module moves to Wait state.
 In that state, it keeps using the pre-generated entropy and asserting the entropy valid signal.
diff --git a/hw/ip/kmac/rtl/kmac_entropy.sv b/hw/ip/kmac/rtl/kmac_entropy.sv
index c5c307a180c5f..9db331713ebeb 100644
--- a/hw/ip/kmac/rtl/kmac_entropy.sv
+++ b/hw/ip/kmac/rtl/kmac_entropy.sv
@@ -230,6 +230,26 @@ module kmac_entropy
   // Datapath //
   //////////////
 
+  // For latching (`wait_timer_limit_i` != 0) during last `timer_update`
+  // See #16716
+  logic non_zero_wait_timer_limit;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      non_zero_wait_timer_limit <= '0;
+    end else if (timer_update) begin
+      non_zero_wait_timer_limit <= |wait_timer_limit_i;
+    end
+  end
+
+  logic [TimerPrescalerW-1:0] wait_timer_prescaler_d;
+  always_ff @(posedge clk_i or negedge rst_ni) begin
+    if (!rst_ni) begin
+      wait_timer_prescaler_d <= '0;
+    end else if (timer_update) begin
+      wait_timer_prescaler_d <= wait_timer_prescaler_i;
+    end
+  end
+
   // Timers ===================================================================
   always_ff @(posedge clk_i or negedge rst_ni) begin
     if (!rst_ni) begin
@@ -262,7 +282,7 @@ module kmac_entropy
     end else if (timer_update) begin
       prescaler_cnt <= wait_timer_prescaler_i;
     end else if (timer_enable && prescaler_cnt == '0) begin
-      prescaler_cnt <= wait_timer_prescaler_i;
+      prescaler_cnt <= wait_timer_prescaler_d;
     end else if (timer_enable) begin
       prescaler_cnt <= prescaler_cnt - 1'b 1;
     end
@@ -622,7 +642,7 @@ module kmac_entropy
         // Wait timer
         timer_enable = 1'b 1;
 
-        if (timer_expired && |wait_timer_limit_i) begin
+        if (timer_expired && non_zero_wait_timer_limit) begin
           // If timer count is non-zero and expired;
           st_d = StRandErrWaitExpired;
 

PATCH_EOF
