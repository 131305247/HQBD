#!/bin/bash
set -euo pipefail
cd /home/opentitan
git apply --whitespace=nowarn <<'PATCH_EOF'
diff --git a/hw/ip/kmac/rtl/keccak_round.sv b/hw/ip/kmac/rtl/keccak_round.sv
index 6dc26d375dbf1..371d2a2d76124 100644
--- a/hw/ip/kmac/rtl/keccak_round.sv
+++ b/hw/ip/kmac/rtl/keccak_round.sv
@@ -161,9 +161,8 @@ module keccak_round
       StPhase2Cycle1 = 6'b000011,
 
       // Chi Stage 2 and Iota for first lane halves. Chi Stage 1 for second
-      // lane halves. We don't need fresh randomness at this point as we can use
-      // intermediate results from StPhase1 for remasking. Unconditionally move
-      // to Phase2Cycle3.
+      // lane halves. We only move forward if the fresh randomness required for
+      // remasking is available. Otherwise, keep computing Phase2Cycle1.
       StPhase2Cycle2 = 6'b011000,
 
       // Chi Stage 2 and Iota for second lane halves.
@@ -284,16 +283,26 @@ module keccak_round
         // Chi Stage 1 for second lane halves.
         // Chi Stage 2 and Iota for first lane halves.
         phase_sel = MuBi4True;
-        cycle =  2'h 2;
 
-        // Trigger randomness update for next round.
-        keccak_rand_consumed = 1'b 1;
+        // Only update state and move on if the required randomness is
+        // available. This way the DOM multipliers inside keccak_2share will be
+        // presented the second lane halves at the same time as the new
+        // randomness. Otherwise, stale entropy is paired with fresh data or
+        // vice versa. This could lead to undesired SCA leakage.
+        if (rand_valid_i) begin
+          cycle =  2'h 2;
 
-        // Update first lane halves.
-        update_storage = 1'b 1;
+          // Trigger randomness update for next round.
+          keccak_rand_consumed = 1'b 1;
 
-        // Unconditionally move to next phase/cycle.
-        keccak_st_d = StPhase2Cycle3;
+          // Update first lane halves.
+          update_storage = 1'b 1;
+
+          keccak_st_d = StPhase2Cycle3;
+        end else begin
+          cycle =  2'h 1;
+          keccak_st_d = StPhase2Cycle2;
+        end
       end
 
       StPhase2Cycle3: begin
diff --git a/hw/ip/kmac/rtl/kmac_entropy.sv b/hw/ip/kmac/rtl/kmac_entropy.sv
index 3188c4dd7dbe6..6a60ae9761de8 100644
--- a/hw/ip/kmac/rtl/kmac_entropy.sv
+++ b/hw/ip/kmac/rtl/kmac_entropy.sv
@@ -534,8 +534,8 @@ module kmac_entropy
       StRandReady: begin
         timer_enable = 1'b 1; // If limit is zero, timer won't work
 
-        if ( (fast_process_i && in_keyblock_i && rand_consumed_i)
-          || (!fast_process_i && rand_consumed_i)) begin
+        if (rand_consumed_i &&
+            ((fast_process_i && in_keyblock_i) || !fast_process_i)) begin
           // If fast_process is set, don't clear the rand valid, even
           // consumed. So, the logic does not expand the entropy again.
           // If fast_process is not set, then every rand_consume signal
@@ -584,11 +584,14 @@ module kmac_entropy
           if (lfsr_seed_done) begin
             st_d = StRandGenerate;
 
-            rand_valid_clear = 1'b 1;
+            if ((fast_process_i && in_keyblock_i) || !fast_process_i) begin
+              rand_valid_clear = 1'b 1;
+            end
           end else begin
             st_d = StRandEdn;
           end
-        end else if (rand_consumed_i) begin
+        end else if (rand_consumed_i &&
+            ((fast_process_i && in_keyblock_i) || !fast_process_i)) begin
           // Somehow, while waiting the EDN entropy, the KMAC or SHA3 logic
           // consumed the remained entropy. This can happen when the previous
           // SHA3/ KMAC op completed and this Entropy FSM has moved to this

PATCH_EOF
